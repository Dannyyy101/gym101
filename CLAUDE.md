# CLAUDE.md

## Hard rules

### 1. Implement only what was asked

- Implement **only** what the user explicitly requested or what the ticket specifies. Nothing more.
- Do not add extra features, refactorings, files, dependencies, configuration, tests, or "nice-to-have" improvements that were not requested.
- If you notice something important that might be missing (e.g. a bug, a missing edge case, a security concern, a missing dependency), **do not implement it**. Point it out to the user instead and let them decide.

### 2. Everything in English

- All code, identifiers, comments, documentation, commit messages, and responses must be in English.

## Project structure

- `ios/`: SwiftUI iOS app (Xcode project `Gym101.xcodeproj`). See `ios/README.md` for how to build and run it in a simulator from the command line.
