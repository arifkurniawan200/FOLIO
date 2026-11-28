package main

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

type mockPushSender struct {
	sent int
	last string
}

func (m *mockPushSender) Send(_ context.Context, _, title, _ string) error {
	m.sent++
	m.last = title
	return nil
}

func TestSyncAndEvaluateStopLossCooldown(t *testing.T) {
	push := &mockPushSender{}
	srv := NewRelayServer(push)

	// Seed quote cache
	srv.mu.Lock()
	srv.quoteCache["TLKM.JK"] = Quote{
		Ticker:         "TLKM.JK",
		CurrentPrice:   2850,
		PrevClosePrice: 2950,
		Currency:       "IDR",
		UpdatedAt:      time.Now(),
	}
	srv.mu.Unlock()

	body, _ := json.Marshal(SyncRequest{
		DeviceToken: "anon-device-token-1234",
		Rules: []AnonymousRule{
			{
				ID:          "r-sl-1",
				Ticker:      "TLKM.JK",
				Type:        "stop_loss",
				TargetValue: 2900,
			},
		},
	})

	req := httptest.NewRequest(http.MethodPost, "/v1/alerts/sync", bytes.NewReader(body))
	rec := httptest.NewRecorder()
	srv.Routes().ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d", rec.Code)
	}

	now := time.Now()
	if count := srv.EvaluateAllRules(context.Background(), now); count != 1 {
		t.Fatalf("expected 1 triggered rule, got %d", count)
	}
	if push.sent != 1 {
		t.Fatalf("expected 1 push sent, got %d", push.sent)
	}

	// Evaluate again 5 minutes later -> cooldown should prevent spam
	if count := srv.EvaluateAllRules(context.Background(), now.Add(5*time.Minute)); count != 0 {
		t.Fatalf("expected 0 triggered rules during cooldown, got %d", count)
	}
}

func TestHealthEndpoint(t *testing.T) {
	srv := NewRelayServer(nil)
	req := httptest.NewRequest(http.MethodGet, "/health", nil)
	rec := httptest.NewRecorder()
	srv.Routes().ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d", rec.Code)
	}
}
