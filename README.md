# lumynex_paas

This is the laptop lane for the IaaS stack. It runs one OpenBao, one PostgreSQL, and the Django login site. The login code stays in `lumynex_saas` and is mounted into the Django container. OpenBao uses a single Raft node, the same storage backend as the IaaS play, with no retry join.

The IaaS cluster is three OpenBao nodes, seven PostgreSQL nodes, and a load balancer. This lane keeps one of each process and skips Patroni, etcd, PgDog, and HAProxy.

## Start

Copy the example environment, then start the stack from this directory. PostgreSQL is published on port 5433 so it does not take the lab database port.

```bash
cp .env.example .env
docker compose up --build
```

OpenBao listens on `http://localhost:8200`. The login site listens on `http://localhost:8001/login/`. The init container writes `BAO_ADDR` and `BAO_TOKEN` into the `openbao-init` volume at `/openbao/init/openbao.env`. That file is the laptop stand-in for `~/.config/lumynex/openbao.env`.

OpenBao uses one unseal key. The IaaS play uses five shares and a threshold of three. `secret/` is a kv-v2 mount, which is the prefix the IaaS roles use.

## Organization schema

The organization tables live in `lumynex_daas` and are applied to this lane's `lumynex` database. DataGrip connects to `127.0.0.1` port `5433`, database `lumynex`, user `lumynex_app`. The password is `POSTGRES_PASSWORD` in this directory's `.env`.

PostgreSQL 18 here is the official image, one server. The IaaS guests run Percona PostgreSQL 18 under Patroni.
