# Healrow collaboration

At session start, read `HANDOFF.md` and `README.md`, then inspect Git status before editing.
At session end, update `HANDOFF.md` with verified progress, remaining uncertainties,
and the next proposed step. Keep it a current snapshot, not a growing session log.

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

## Architecture

Prefer lightweight hexagonal architecture (ports and adapters) without unnecessary boilerplate.
Keep decisions and data transformations pure and independent of WoW globals.
Keep WoW API calls and UI mutations at the boundary, connected by a small startup file.
Use function arguments or small tables as ports; avoid interface classes, adapter
hierarchies, and dependency injection containers unless a concrete need emerges.
Prefer ordinary functions and module tables over class-based designs.
Keep `src/` flat until the code warrants more structure. Extract modules for clear
responsibilities, not merely to introduce layers or wrap existing calls.
Test meaningful behavior; verify assembled UI and protected actions in-game rather
than adding tests that only mirror trivial wiring or visual implementation details.

## Documentation

Document functions concisely: purpose, non-obvious inputs and return values,
side effects, injected WoW dependencies, and combat restrictions where relevant.
Explain WoW-specific assumptions and design decisions near the code or in README.md.
Prefer useful contracts and rationale over comments that repeat each statement.
Keep documentation clear about implemented behavior versus planned or unverified behavior.
