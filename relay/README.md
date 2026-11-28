# FOLIO Lightweight Market Proxy & Anonymous Alert Relay

Service Go ultra-ringan (zero external dependencies) untuk:
1. **Batch Market Quote & FX Cache** (`GET /v1/quotes?tickers=BBCA.JK,NVDA`, `GET /v1/fx/usdidr`) guna menghemat baterai & kuota HP.
2. **Anonymous SL/TP Push Watcher** (`POST /v1/alerts/sync`) yang hanya menerima `{ device_token, ticker, type, target_value }` tanpa data kepemilikan aset atau identitas user.

## Menjalankan Lokal & Test

```bash
go test -v ./...
PORT=8080 go run .
```

## Environment Variables
- `PORT`: Port HTTP server (default `8080`).
- `FCM_SERVER_KEY`: (Opsional) Server key FCM untuk mengirim push notification ke perangkat saat rule terpicu. Jika kosong, relay berjalan dalam mode dry-run log.
