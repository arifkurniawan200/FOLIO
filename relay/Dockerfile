FROM golang:1.24-alpine AS builder
WORKDIR /src
COPY go.mod ./
COPY main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /folio-relay .

FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=builder /folio-relay /usr/local/bin/folio-relay
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/folio-relay"]
