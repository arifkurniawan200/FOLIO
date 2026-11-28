package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"log"
	"math"
	"net/http"
	"os"
	"strings"
	"sync"
	"time"
)

type Quote struct {
	Ticker         string    `json:"ticker"`
	CurrentPrice   float64   `json:"current_price"`
	PrevClosePrice float64   `json:"prev_close_price"`
	Currency       string    `json:"currency"`
	UpdatedAt      time.Time `json:"updated_at"`
}

type AnonymousRule struct {
	ID            string     `json:"id"`
	Ticker        string     `json:"ticker"`
	Type          string     `json:"type"` // price_above | price_below | take_profit | stop_loss | trailing_stop | pct_change
	TargetValue   float64    `json:"target_value"`
	ReferencePeak float64    `json:"reference_peak,omitempty"`
	CooldownUntil *time.Time `json:"cooldown_until,omitempty"`
}

type SyncRequest struct {
	DeviceToken string          `json:"device_token"`
	Rules       []AnonymousRule `json:"rules"`
}

type PushSender interface {
	Send(ctx context.Context, deviceToken, title, body string) error
}

type LogPushSender struct{}

func (l *LogPushSender) Send(_ context.Context, deviceToken, title, body string) error {
	log.Printf("[PUSH-DRYRUN] token=%s title=%q body=%q", maskToken(deviceToken), title, body)
	return nil
}

type FCMLegacySender struct {
	ServerKey string
	Client    *http.Client
}

func (f *FCMLegacySender) Send(ctx context.Context, deviceToken, title, body string) error {
	payload := map[string]any{
		"to":       deviceToken,
		"priority": "high",
		"notification": map[string]string{
			"title": title,
			"body":  body,
		},
	}
	raw, _ := json.Marshal(payload)
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, "https://fcm.googleapis.com/fcm/send", bytes.NewReader(raw))
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "key="+f.ServerKey)
	req.Header.Set("Content-Type", "application/json")

	resp, err := f.Client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 300 {
		return fmt.Errorf("fcm status %d", resp.StatusCode)
	}
	return nil
}

type RelayServer struct {
	mu          sync.RWMutex
	rulesByDev  map[string][]AnonymousRule
	quoteCache  map[string]Quote
	fxUsdIdr    float64
	fxUpdatedAt time.Time
	httpClient  *http.Client
	pushSender  PushSender
}

func NewRelayServer(pushSender PushSender) *RelayServer {
	if pushSender == nil {
		pushSender = &LogPushSender{}
	}
	return &RelayServer{
		rulesByDev: make(map[string][]AnonymousRule),
		quoteCache: make(map[string]Quote),
		fxUsdIdr:   16150.0,
		httpClient: &http.Client{Timeout: 6 * time.Second},
		pushSender: pushSender,
	}
}

func (s *RelayServer) Routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /health", s.handleHealth)
	mux.HandleFunc("GET /v1/quotes", s.handleQuotes)
	mux.HandleFunc("GET /v1/fx/usdidr", s.handleFxUsdIdr)
	mux.HandleFunc("POST /v1/alerts/sync", s.handleSyncAlerts)
	mux.HandleFunc("DELETE /v1/alerts/{deviceToken}/{ruleId}", s.handleDeleteAlert)
	return mux
}

func (s *RelayServer) handleHealth(w http.ResponseWriter, _ *http.Request) {
	writeJSON(w, http.StatusOK, map[string]any{
		"status": "ok",
		"time":   time.Now().UTC().Format(time.RFC3339),
	})
}

func (s *RelayServer) handleFxUsdIdr(w http.ResponseWriter, r *http.Request) {
	s.mu.RLock()
	cached := s.fxUsdIdr
	fresh := time.Since(s.fxUpdatedAt) < 5*time.Minute
	s.mu.RUnlock()

	if !fresh {
		if rate, err := s.fetchUsdIdr(r.Context()); err == nil && rate > 0 {
			s.mu.Lock()
			s.fxUsdIdr = rate
			s.fxUpdatedAt = time.Now()
			cached = rate
			s.mu.Unlock()
		}
	}

	writeJSON(w, http.StatusOK, map[string]any{
		"pair": "USDIDR",
		"rate": cached,
	})
}

func (s *RelayServer) handleQuotes(w http.ResponseWriter, r *http.Request) {
	raw := strings.TrimSpace(r.URL.Query().Get("tickers"))
	if raw == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "tickers query param required"})
		return
	}
	tickers := strings.Split(raw, ",")
	out := make([]Quote, 0, len(tickers))
	for _, t := range tickers {
		sym := strings.ToUpper(strings.TrimSpace(t))
		if sym == "" {
			continue
		}
		if q, ok := s.getOrFetchQuote(r.Context(), sym); ok {
			out = append(out, q)
		}
	}
	writeJSON(w, http.StatusOK, map[string]any{"quotes": out})
}

func (s *RelayServer) handleSyncAlerts(w http.ResponseWriter, r *http.Request) {
	var req SyncRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
		return
	}
	if strings.TrimSpace(req.DeviceToken) == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "device_token required"})
		return
	}

	s.mu.Lock()
	s.rulesByDev[req.DeviceToken] = req.Rules
	s.mu.Unlock()

	writeJSON(w, http.StatusOK, map[string]any{
		"synced": len(req.Rules),
	})
}

func (s *RelayServer) handleDeleteAlert(w http.ResponseWriter, r *http.Request) {
	token := r.PathValue("deviceToken")
	ruleID := r.PathValue("ruleId")

	s.mu.Lock()
	rules := s.rulesByDev[token]
	filtered := make([]AnonymousRule, 0, len(rules))
	for _, rl := range rules {
		if rl.ID != ruleID {
			filtered = append(filtered, rl)
		}
	}
	s.rulesByDev[token] = filtered
	s.mu.Unlock()

	writeJSON(w, http.StatusOK, map[string]any{"remaining": len(filtered)})
}

// EvaluateAllRules mengecek seluruh rule anonim terhadap quote terbaru dan mengirim push jika terpicu.
func (s *RelayServer) EvaluateAllRules(ctx context.Context, now time.Time) int {
	s.mu.Lock()
	defer s.mu.Unlock()

	triggeredCount := 0
	for token, rules := range s.rulesByDev {
		for i := range rules {
			rule := &rules[i]
			if rule.CooldownUntil != nil && now.Before(*rule.CooldownUntil) {
				continue
			}
			q, ok := s.quoteCache[strings.ToUpper(rule.Ticker)]
			if !ok {
				continue
			}
			if rule.Type == "trailing_stop" && q.CurrentPrice > rule.ReferencePeak {
				rule.ReferencePeak = q.CurrentPrice
			}
			if isRuleTriggered(*rule, q) {
				cd := now.Add(4 * time.Hour)
				rule.CooldownUntil = &cd
				triggeredCount++
				title, body := formatAlertMessage(*rule, q.CurrentPrice)
				_ = s.pushSender.Send(ctx, token, title, body)
			}
		}
		s.rulesByDev[token] = rules
	}
	return triggeredCount
}

func isRuleTriggered(rule AnonymousRule, q Quote) bool {
	switch rule.Type {
	case "price_above", "take_profit":
		return q.CurrentPrice >= rule.TargetValue
	case "price_below", "stop_loss":
		return q.CurrentPrice <= rule.TargetValue
	case "pct_change":
		if q.PrevClosePrice <= 0 {
			return false
		}
		pct := math.Abs((q.CurrentPrice-q.PrevClosePrice)/q.PrevClosePrice) * 100
		return pct >= rule.TargetValue
	case "trailing_stop":
		if rule.ReferencePeak <= 0 {
			return false
		}
		return q.CurrentPrice <= rule.ReferencePeak*(1-rule.TargetValue/100)
	default:
		return false
	}
}

func formatAlertMessage(rule AnonymousRule, price float64) (string, string) {
	switch rule.Type {
	case "stop_loss":
		return fmt.Sprintf("Stop-Loss %s Terpicu", rule.Ticker),
			fmt.Sprintf("%s turun ke %.2f (batas SL %.2f)", rule.Ticker, price, rule.TargetValue)
	case "take_profit":
		return fmt.Sprintf("Take-Profit %s Tercapai", rule.Ticker),
			fmt.Sprintf("%s menyentuh %.2f (target TP %.2f)", rule.Ticker, price, rule.TargetValue)
	default:
		return fmt.Sprintf("Alert Harga %s", rule.Ticker),
			fmt.Sprintf("%s berada di %.2f", rule.Ticker, price)
	}
}

func (s *RelayServer) getOrFetchQuote(ctx context.Context, symbol string) (Quote, bool) {
	s.mu.RLock()
	q, ok := s.quoteCache[symbol]
	s.mu.RUnlock()
	if ok && time.Since(q.UpdatedAt) < 10*time.Second {
		return q, true
	}

	fetched, err := s.fetchYahooQuote(ctx, symbol)
	if err != nil {
		if ok {
			return q, true
		}
		return Quote{}, false
	}

	s.mu.Lock()
	s.quoteCache[symbol] = fetched
	s.mu.Unlock()
	return fetched, true
}

func (s *RelayServer) fetchYahooQuote(ctx context.Context, symbol string) (Quote, error) {
	url := fmt.Sprintf("https://query1.finance.yahoo.com/v8/finance/chart/%s?interval=1d&range=2d", symbol)
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return Quote{}, err
	}
	req.Header.Set("User-Agent", "FOLIO-Relay/1.0")
	resp, err := s.httpClient.Do(req)
	if err != nil {
		return Quote{}, err
	}
	defer resp.Body.Close()

	var payload struct {
		Chart struct {
			Result []struct {
				Meta struct {
					Currency           string  `json:"currency"`
					RegularMarketPrice float64 `json:"regularMarketPrice"`
					ChartPreviousClose float64 `json:"chartPreviousClose"`
				} `json:"meta"`
			} `json:"result"`
		} `json:"chart"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&payload); err != nil {
		return Quote{}, err
	}
	if len(payload.Chart.Result) == 0 {
		return Quote{}, fmt.Errorf("empty result for %s", symbol)
	}
	meta := payload.Chart.Result[0].Meta
	return Quote{
		Ticker:         symbol,
		CurrentPrice:   meta.RegularMarketPrice,
		PrevClosePrice: meta.ChartPreviousClose,
		Currency:       meta.Currency,
		UpdatedAt:      time.Now().UTC(),
	}, nil
}

func (s *RelayServer) fetchUsdIdr(ctx context.Context) (float64, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, "https://open.er-api.com/v6/latest/USD", nil)
	if err != nil {
		return 0, err
	}
	resp, err := s.httpClient.Do(req)
	if err != nil {
		return 0, err
	}
	defer resp.Body.Close()
	var res struct {
		Rates map[string]float64 `json:"rates"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&res); err != nil {
		return 0, err
	}
	return res.Rates["IDR"], nil
}

func writeJSON(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(data)
}

func maskToken(t string) string {
	if len(t) <= 8 {
		return "***"
	}
	return t[:4] + "..." + t[len(t)-4:]
}

func main() {
	var sender PushSender = &LogPushSender{}
	if fcmKey := os.Getenv("FCM_SERVER_KEY"); fcmKey != "" {
		sender = &FCMLegacySender{
			ServerKey: fcmKey,
			Client:    &http.Client{Timeout: 6 * time.Second},
		}
	}

	srv := NewRelayServer(sender)

	// Background watcher setiap 30 detik
	go func() {
		ticker := time.NewTicker(30 * time.Second)
		defer ticker.Stop()
		for range ticker.C {
			srv.mu.RLock()
			uniqueTickers := make(map[string]struct{})
			for _, list := range srv.rulesByDev {
				for _, r := range list {
					uniqueTickers[strings.ToUpper(r.Ticker)] = struct{}{}
				}
			}
			s := srv
			s.mu.RUnlock()

			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			for sym := range uniqueTickers {
				_, _ = s.getOrFetchQuote(ctx, sym)
			}
			s.EvaluateAllRules(ctx, time.Now())
			cancel()
		}
	}()

	addr := os.Getenv("PORT")
	if addr == "" {
		addr = "8080"
	}
	log.Printf("FOLIO lightweight relay listening on :%s", addr)
	log.Fatal(http.ListenAndServe(":"+addr, srv.Routes()))
}
