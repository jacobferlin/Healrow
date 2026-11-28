# Healrow collaboration

Use TDD, one behavior at a time. The user reviews each test before implementation.
After demonstrating a failing test, stop for review before implementing.
After implementation, review the passing test and any refactoring together.
Prefer trunk-based development: integrate small, frequent changes into `main`.
Work directly on `main`; do not create branches or pull requests unless the user asks.
Continue reviewing each test and implementation together in chat before proceeding.
Keep `main` green: demonstrate red tests locally and commit passing changes.
Target Forever first. Classic support is deferred.
Do not add features or publish releases without discussing them with the user.

## Learning while developing

The user is an experienced software developer who is new to Lua and WoW addon development.
Explain new Lua syntax and idioms, and WoW addon concepts and APIs, as they arise.
Connect explanations to the current test or change and familiar software concepts.
Explain what each new file does, how code is loaded and executed, and the limits of
what automated tests prove versus what requires in-game verification.
Distinguish standalone Lua tooling from WoW's embedded Lua runtime.
Keep explanations focused, and preserve the user's review of each test and implementation.
