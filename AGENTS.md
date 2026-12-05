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
Proceed at the user's learning pace. Discuss the responsibility, terminology, and
proposed interface before introducing an abstraction or its tests. Approval of one
slice is not approval to rush through the next design decision.

## Domain language

Use Eric Evans' *Domain-Driven Design* as a guide to developing a shared language
with the user. Reference: https://www.domainlanguage.com/ddd/reference/
Agree on concrete gameplay concepts and examples before proposing
module names, interfaces, or tests. Reflect the agreed language consistently in
conversation, code, tests, and documentation; revise it together as understanding grows.
Use the [domain language in README.md](README.md#domain-language) as the source of
agreed definitions. Keep definitions there rather than duplicating them here.
Discuss changes to the vocabulary with the user and update README.md when agreed.
These concepts do not prescribe classes, modules, or storage representations.
Distinguish gameplay concepts from presentation choices and WoW implementation
terms such as frame and unit token. Explain technical terms when they become needed.
Do not treat existing names such as PartyRow or SpellSlots as established domain
concepts. Do not invent extra concepts merely to justify a decomposition.
Explore behavior with plain-language examples first. A noun does not require a
class, module, repository, or other DDD pattern; use only patterns that solve a
concrete problem here. Keep this guidance compatible with ordinary Lua functions
and tables. Pause design work when the shared language is unclear.

## Architecture

Use John Ousterhout's *A Philosophy of Software Design* as a design guide.
The following are project-specific applications of its ideas, not quotations.
Reference: https://web.stanford.edu/~ouster/cgi-bin/book.php

Optimize for reducing the knowledge needed to understand and change the system.
Prefer deep modules: a small, clear interface should hide substantial implementation
details. A short function or small file is not automatically a good abstraction.
Hide design decisions, representation, and lifecycle rules behind their owner;
avoid interfaces that require callers to coordinate those details themselves.
Keep closely related knowledge together and give each important decision one owner.
Use precise names that reveal meaning; distinguish a slot index from a button object.
Before a structural change, compare at least two plausible designs, including
keeping the code together. Explain what complexity each hides or exposes.
Invest in coherent interfaces before implementing tiny slices. TDD verifies a
chosen design; do not let convenient mocks or the next test dictate module boundaries.
Use comments to explain contracts, intent, invariants, and non-obvious constraints.
Reconsider an interface when it needs a long explanation of how to use it safely.

Use lightweight ports and adapters where they reduce complexity; they are a tool,
not a requirement to split every operation into a separate module or callback.
Keep decisions and data transformations pure and independent of WoW globals.
Keep WoW API calls and UI mutations in cohesive boundary modules. Startup should
connect them, but reducing Startup's line count is not a goal in itself.
Use function arguments or small tables as ports; avoid interface classes, adapter
hierarchies, and dependency injection containers unless a concrete need emerges.
Prefer ordinary functions and module tables over class-based designs.
Keep `src/` flat until the code warrants more structure. Extract modules for clear
responsibilities, not merely to introduce layers or wrap existing calls.
Test meaningful behavior; verify assembled UI and protected actions in-game rather
than adding tests that only mirror trivial wiring or visual implementation details.
Prefer tests of observable contracts over internal call sequences and allocation
strategies unless those details are themselves an important requirement. Remove
obsolete paths and their tests when a reviewed design makes them unnecessary.

## Documentation

Document functions concisely: purpose, non-obvious inputs and return values,
side effects, injected WoW dependencies, and combat restrictions where relevant.
Explain WoW-specific assumptions and design decisions near the code or in README.md.
Prefer useful contracts and rationale over comments that repeat each statement.
Keep documentation clear about implemented behavior versus planned or unverified behavior.
