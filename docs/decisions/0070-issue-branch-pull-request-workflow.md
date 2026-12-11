# 0070: Issue, branch, and pull request for every feature

- Date: 2026-12-11
- Status: Accepted

## Context

Features have been developed without a tracked issue and committed straight to `main`.

## Decision

Every feature has a GitHub issue. Work always happens on a dedicated branch, and every branch gets a pull request that links the issue. This is rule 7 in `CLAUDE.md`.

## Consequences

- Each change can be traced from the issue through the pull request to the commits.
- Nothing is committed directly to `main`.
- Starting a feature requires creating its issue first if none exists.
