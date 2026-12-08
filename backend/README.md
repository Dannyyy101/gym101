# Gym101 Backend

Rust/Axum backend with Postgres. `compose.yaml` starts both for local development:

```sh
docker compose up -d --build
```

## Configuration

| Variable | Meaning |
|---|---|
| `DATABASE_URL` | Postgres connection |
| `PORT` | Port to listen on, default `8080` |
| `AUTH_ISSUER` | Zitadel instance that issues the access tokens: `https://auth.project101.tech` |
| `AUTH_AUDIENCE` | Resource id of the Zitadel project `gym101`; tokens must have it as audience |

There is no local Zitadel: the local backend checks tokens of the real instance (decision 0022).

## Access token for Bruno

Every endpoint except `/health` needs `Authorization: Bearer <token>`. The Bruno collection sends `{{token}}`. Put the token in a Bruno **global environment** (it is not part of the repository, so regenerating the collection keeps it).

Get a token for the service user `gym101-dev` (set up in `infra/argocd/README.md`, section "Zitadel: Login für gym101"). It is valid for 12 hours:

```sh
curl -s https://auth.project101.tech/oauth/v2/token \
  -u "$GYM101_DEV_CLIENT_ID:$GYM101_DEV_CLIENT_SECRET" \
  -d grant_type=client_credentials \
  --data-urlencode "scope=openid urn:zitadel:iam:org:project:id:$GYM101_PROJECT_ID:aud" \
  | jq -r .access_token
```
