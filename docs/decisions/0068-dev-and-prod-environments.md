# 0068: Dev and prod environments

- **Date:** 2026-12-10
- **Status:** Accepted

## Context

Since [0034](0034-deploy-backend-via-infra.md), every backend change on `main` went to production without a manual step. Changes should be tried on a server before they reach production.

## Decision

- **Two environments in the same cluster.** Production stays as it is (`gym101`, `https://gym101-api.project101.tech`). Dev is a second release of the same chart: Argo CD Application, namespace and release `gym101-dev`, values `values/gym101-dev.yaml`, public at `https://dev-gym101-api.project101.tech`. The prefix is part of the first label because Cloudflare's free certificate only covers one subdomain level.
- **Own data.** Dev has its own Postgres and its own secret `gym101-dev-secrets`.
- **Same Zitadel project** as production and local development ([0022](0022-sign-in-with-google-via-zitadel.md)).
- **Pushes to `main` deploy dev** (`.github/workflows/backend-dev.yaml`), with the same path filter as before.
- **Release tags deploy production** (`.github/workflows/backend-prod.yaml`): pushing a tag `v*`, e.g. `v1.0.0`, builds the tagged commit and deploys it.
- **One shared build and deploy.** Both call the reusable workflow `.github/workflows/backend-image.yaml`, which only differs in the values file it writes.

This replaces the trigger of [0034](0034-deploy-backend-via-infra.md): `main` no longer goes to production.

## Consequences

- A backend change reaches production only with a release: `git tag v1.0.0 && git push origin v1.0.0`.
- Release builds of the iOS app still use production ([0036](0036-release-builds-use-the-production-api.md)), Debug builds the local backend. A Release app built from `main` can therefore be ahead of the production backend until the next release. The dev backend is used by the Dev build ([0069](0069-ios-dev-configuration.md)).
- A rollback is still a `git revert` of the deploy commit in infra.
- Dev needs a one-time setup: the secret `gym101-dev-secrets` and a route in the Cloudflare tunnel (`infra/argocd/README.md`).
