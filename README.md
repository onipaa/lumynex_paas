# lumynex_paas

Single-node Docker Compose lane.

## ClickHouse

One ClickHouse server for SaaS logs. The published client port is HTTP 8123.

This repository has no log schema. The server creates the empty `saas_logs` database.

```bash
cp .env.example .env
docker compose up -d
```

### DataGrip

Connect with the HTTP interface.

| Setting | Value |
| --- | --- |
| Host | 192.168.4.108 |
| Port | 8123 |
| User | `saas_logs` |
| Password | `change-me` |
| Database | `saas_logs` |

The host is the LAN address of the Mac that runs this lane. The user, password, and database are `CLICKHOUSE_USER`, `CLICKHOUSE_PASSWORD`, and `CLICKHOUSE_DB` in `.env.example`. `change-me` is the local placeholder.
