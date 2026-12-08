# 0034: Deploy the backend via the infra repository

- **Date:** 2026-12-08
- **Status:** Accepted

## Context

The backend has only run locally (`backend/compose.yaml`). The iOS app needs a public server. All apps of project101 (rezepte, hive, obsidian-web, labs-101) run in the same Kubernetes cluster, managed with Argo CD from the `infra` repository (`Dannyyy101/infra`, GitOps: what is in its `main` runs in the cluster).

## Decision

- **Same pattern as the other apps.** The infra repository gets a Helm chart `helm/gym101`, an Argo CD Application `argocd/apps/gym101.yaml` (namespace and release `gym101`, automated sync without prune) and the production values `values/gym101.yaml`. Setup steps are in `argocd/README.md` there.
- **Own Postgres.** The chart runs Postgres 18 (`postgres:18-alpine`, same major version as `backend/compose.yaml`) as a StatefulSet with a 2 Gi volume. The volume is mounted at `/var/lib/postgresql`, the image's data directory is below it.
- **Database password as `PGPASSWORD`.** The only secret is the database password in the Kubernetes Secret `gym101-secrets`, created once by hand (the infra repository is public). `DATABASE_URL` contains no password; sqlx takes it from `PGPASSWORD`, so the password needs no URL escaping.
- **Auth.** `AUTH_ISSUER` is `https://auth.project101.tech`, `AUTH_AUDIENCE` the resource id of the Zitadel project `gym101` (in the values, not a secret). Production and local development use the same Zitadel project ([0022](0022-sign-in-with-google-via-zitadel.md)).
- **Probes.** Readiness checks `GET /health` (database reachable), liveness only the TCP port ([0003](0003-backend-setup.md)).
- **Public URL:** `https://gym101-api.project101.tech`, a route in the Cloudflare tunnel to the service `gym101-backend` on port 8080. `gym101.project101.tech` stays free for a possible web frontend; Cloudflare's free certificate only covers one subdomain level, so `api.gym101.project101.tech` is not an option.
- **Image and deployment.** The workflow `.github/workflows/backend-image.yaml` runs on pushes to `main` that change what goes into the image (`backend/Cargo.*`, `src/`, `migrations/`, `Dockerfile`). It builds `backend/Dockerfile` and pushes `ghcr.io/dannyyy101/gym101-backend` with the commit SHA (and `latest`) as tag. A second job writes the SHA to `image.tag` in `values/gym101.yaml` of the infra repository and commits it (`deploy(gym101): <sha>`) with the deploy key in the secret `INFRA_DEPLOY_KEY`. Argo CD deploys exactly that build. A rollback is a `git revert` of that commit in infra.

## Consequences

- Every backend change on `main` goes to production without a manual step. Changes to the Bruno collection, `openapi.json`, docs or the iOS app don't build an image.
- Migrations run when the backend starts ([0006](0006-exercises-crud.md)): a deploy with a broken migration keeps the new pod from getting ready, the old one keeps serving.
- The repository secret `INFRA_DEPLOY_KEY` must exist, and the image on ghcr.io must be public (or the chart gets `imagePullSecrets`).
- The images are built for `linux/amd64` only, like the other apps of the cluster.
