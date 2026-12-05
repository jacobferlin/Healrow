# Healrow session handoff

Updated: 2026-12-05. Read AGENTS.md and README.md at session start.

## Current checkpoint

Working directly on main; no push requested.
Latest approved slice: request layout updates after accepted count commands.
Previous commit: `e0e4f52` (Render saved spell slots on startup).
Startup creates rows after saved settings load, with 43px buttons, 10px gap from
health bar, and 5px between buttons. Row/panel widths follow saved count. Empty
slots have dark fills and no spell action; assigned slots use real spell icons.
All 29 tests and Startup syntax validation passed. User verified saved slot count,
empty clicks without casting/errors, health/name display, health-bar dragging,
and changed count after reload. Startup integration is committed.

User authorized continuing to live count updates. Reviewed test in
tests/Commands_spec.lua passes applyLayout as a proposed fifth function argument
to Commands.handle. For an accepted "buttons 4" command, it expects true, the same
settings table passed to applyLayout, and a count of 4 captured at callback time.
Capturing the number verifies update ordering rather than observing later mutation.
Red verified in Fedora: 29 successes, 1 failure, 0 errors; callback is never called,
so appliedSettings remains nil. User approved the red test.
Implemented optional fifth argument applyLayout: retain setCount's result, call
applyLayout(settings) when accepted and a callback is supplied, then return the
result. Optionality preserves existing callers until Startup integration.
All 30 tests and Commands syntax validation pass in Fedora. No refactoring needed.
User approved the green implementation; committing this passing slice.
Next proposed test: an invalid count command must not call applyLayout. This should
already pass through the accepted guard; no red or production change is expected.
Rejected-command callback behavior and actual UI resizing remain separate slices.
Current commands still require reload to apply the layout.

Spell editing is not implemented. Former hardcoded Holy Light is only available
if assigned in saved settings. Assigned-spell casting in the new UI and party
behavior remain unverified; solo checks do not establish them.

Settings retention, first-use defaults, and persistence integration are reviewed
and committed (`55cdc19` for integration). User confirmed reload persistence works;
character isolation is unverified because they only have one character. Do not
request that check until one is available.

## Agreed settings scope

Shared count and spell assignments across every row, spells only (macros deferred),
per-character persistence, `/healrow buttons N`, three empty slots initially,
drop-to-replace editing outside combat, and clearing removed assignments when
shrinking. Allowed range: 1–10. User chose mutable settings; UI updates belong at
the WoW boundary. User declined an explicit acceptance-of-ten test; do not add it.
Keep whole-number rejection in its own if-statement with the remainder comment.

ButtonSettings defaults/count mutation and Commands parsing/combat guard are
implemented and reviewed. TOC loads both before Startup. Startup initializes
character settings on ADDON_LOADED, registers the slash command, and prints success, combat
rejection, or usage feedback. User verified valid/invalid commands, combat
rejection, and existing casting/dragging in-game. Counts now determine visible slots at startup; commands require reload. Reload persistence is verified; character isolation remains unverified.
Standalone Lua tests will not prove saving/reloading or
isolation between characters; those require in-game checks.

## Implemented UI and verified behavior

Forever first; Classic deferred. Interface 16001; observed build 1.60.1.71139.
Startup creates fixed player and party1–party4 rows using secure unit watches,
with a Holy Light button (spell 647) targeting each row's token. Solo display,
full names, casting on self with another target selected, and dragging work.
Party behavior and combat roster changes remain unverified.

Rows have 207x43 health bars and square 43x43 spell buttons on a shared draggable
panel. Custom bronze borders use media/BronzeFrame.tga; icons use the real spell
texture. Appearance, hover/press, and health-bar dragging were approved in-game.
Design references and original screenshots are under docs/design/ and indexed
there. The five-button concept and incoming healing are illustrative, not implemented.

Health uses native StatusBar setters through Health.updateBar. Forever returned
secret health numbers: never divide, compare, or calculate Lua widths from them.
Existing fraction/readFraction helpers are unused by Startup and unsafe for secret
values; cleanup is deferred. UNIT_HEALTH and UNIT_MAXHEALTH are registered with
unit filtering. Continuous updates work without errors; maximum-health range
updates and partial/zero fill accuracy remain unconfirmed. User skipped injured
reload verification; do not ask them to repeat it. World/roster health refresh
remains a possible later slice.

Drag start and stop are guarded against combat lockdown. User confirmed combat
drag attempts no longer produce blocked-action warnings. Entering combat during
an active drag remains unresolved. Position is not saved. No spell editing,
automatic ranks, class presets, raid support, or group-only visibility setting.
PartyUnits remains unused by Startup; cleanup is deferred.

## Workflow and tooling

Use one-behavior TDD with user review at red and green; commit passing reviewed
slices. Do not create branches or PRs. No release publishing is authorized.
Explain Lua idioms and WoW boundaries as they arise; prefer ordinary functions,
module tables, and injected functions over framework boilerplate.

Production modules register on the addon table via `local _, addon = ...`.
Tests use tests/support/loadModule.lua with WoW-style chunk arguments.
Busted 2.2.0/Lua 5.4 run inside Fedora, not WoW's embedded runtime.
The host launcher is ./scripts/busted-host. In this sandbox /usr/bin/distrobox
is absent; verified command (requires sandbox escalation for the host bus):

```sh
flatpak-spawn --host /usr/bin/distrobox enter --name fedora -- sh -c 'cd /var/home/jacob/Projects/Healrow && busted'
```

CI runs on pushes to main and PRs targeting main. Repository:
https://github.com/jacobferlin/Healrow (public). GitHub CLI is authenticated inside
Fedora; never print credentials. No license or publishing pipeline is configured.

## Local installation

Project host path: /home/jacob/Projects/Healrow (workspace resolves through /var/home).
Forever: /home/jacob/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_
Interface/AddOns/Healrow is symlinked to this project; edits appear after reload.
Installation is outside the writable sandbox; request access if edits there are needed.
