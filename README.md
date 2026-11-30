# Supply Chain Pulse API (scorecard-be)

Read-only Express API for Supply Chain Pulse, answering from BigQuery
(`data-light-house-prod.EDW`). Every `/api` route needs the authenticator's JWT;
`/health` and `/api/health` are open.

## Run

```bash
npm install
npm run dev     # http://localhost:3005/api (nodemon)
npm start       # same, without reload (Docker)
```

## Environment (`.env`)

| Variable | What it is |
|---|---|
| `PORT` | default 3005 |
| `JWT_ACCESS_SECRET` | the authenticator's signing secret |
| `CORS_ORIGIN` | allowed origins, comma-separated |
| `GCP_PROJECT_ID`, `BIGQUERY_LOCATION`, `GCP_SERVICE_ACCOUNT_BASE64` (or `GOOGLE_APPLICATION_CREDENTIALS`) | BigQuery access |
| `BQ_ENV_FILE` | optional: read the BigQuery keys from another `.env` instead |
| `BQ_DATASET` | optional, default `<project>.EDW` |
| `CACHE_TTL_SECONDS`, `BQ_MAX_BYTES_BILLED`, `TIMEZONE` | optional tuning |

## Layout

```
server.js       app, routes, start
routes/         sales, inventory, operations (WIP, RMPM, dispatch, RD status), filters
lib/            BigQuery client (read-only, cached), env, SQL helpers, table map
middleware/     JWT check
```

## Deployment (sandbox)

Every push to `sandbox` runs [`.github/workflows/deploy-sandbox.yml`](.github/workflows/deploy-sandbox.yml):
CI (install and syntax check), then an image pushed to `ghcr.io/ibl-group/scorecard-be`,
then a restart of `searle-scorecard-be` in `~/iblops-scorecard/be` on the sandbox server
(`127.0.0.1:3005`, behind the host nginx). The run passes only when the container is
healthy, which means BigQuery answered too, and `https://dev-scorecard.onethunder.iblgrp.com/api/health`
returns 200. It can also be started from the Actions tab.

Settings: every `.env.sandbox` line is its own GitHub entry, with credentials as repository
secrets and everything else as variables. `bash deploy/set-github-env.sh` loads them from
a local `.env.sandbox`. Each deploy rewrites `.env.sandbox` on the server from them, so to
change a setting, edit it in GitHub and rerun the workflow. Roll back with the commands in
[`deploy/docker-compose.sandbox.yml`](deploy/docker-compose.sandbox.yml).
