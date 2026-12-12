# 0071: UI tests for the iOS app

- **Date:** 2026-12-11
- **Status:** Accepted, CI job removed by [0077](0077-no-ui-tests-in-ci.md)

## Context

The iOS app had no tests ([issue #3](https://github.com/Dannyyy101/gym101/issues/3)). End-to-end UI tests have to sign in, and signing in with Google ([0022](0022-sign-in-with-google-via-zitadel.md)) can't be automated reliably.

## Decision

- **XCUITest** in the target `Gym101UITests`. No further dependency.
- **End to end:** the tests use the app in a simulator, a local backend with an empty database, and the production Zitadel.
- **Email and password sign-in for testing:** "Sign In with Email" starts the same sign-in without the Google scope, so Zitadel shows its own login page. The app never handles the password. The button exists in Debug and Dev builds only (compilation condition `EMAIL_SIGN_IN`), not in Release.
- **A dedicated Zitadel test user**, with its credentials in `UI_TEST_EMAIL` and `UI_TEST_PASSWORD` (repository secrets in CI), never in the repo.
- **A new simulator per run** (`ios/scripts/run-ui-tests.sh`), so no tokens or local data are left over. The app has no test-only reset.
- **The test answers the system's dialogs** like a user: it allows notifications and reading all Apple Health data, declines saving the password, and skips Zitadel's second-factor setup.
- **In CI** a job `iOS UI tests` on every pull request runs Postgres and the backend natively: the macOS runner has no nested virtualization, which Docker needs. Locally the backend runs in Docker. This adds to [0037](0037-ci-for-pull-requests.md); the job `iOS` still only builds.
- **Pull requests from forks skip the job**, because they get no secrets.

## Consequences

- The test user can sign in to production too, so it needs a strong password.
- The repository is public and so are its CI logs. `xcodebuild` prints typed text and cuts long text off, which GitHub's masking of secrets doesn't catch, so `run-ui-tests.sh` removes typed text from the output. For the same reason CI uploads no test result bundle.
- The tests depend on the production Zitadel and on the layout of its login page.
- Postgres and the backend settings are now defined twice, in `backend/compose.yaml` and in `ci.yaml`.
- "Sign in again" after an expired session still goes to Google, also for the test user.
- The first test covers signing in and picking a username. Further flows of issue #3 are still open; each needs its own way to start from a signed-in state.
