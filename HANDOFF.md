# Healrow session handoff

Updated: 2026-12-05. Read AGENTS.md and README.md at session start.

## Current checkpoint

Working directly on main, twenty-three commits ahead of origin/main; no push requested.
Latest commit: `089a703` (Apply button count changes to rows immediately).
Live resizing is reviewed, committed, and verified in-game: growth/shrink/regrowth,
empty clicks, health/name display, dragging, invalid/combat rejection without
warnings, commands after combat, and count persistence after reload. All 32 tests
and Startup syntax validation passed. Assigned-spell reuse and party behavior
remain unverified; empty solo slots do not establish those behaviors.

User requested saving panel position because reload resets it to center.
Current uncommitted test in tests/PanelMovement_spec.lua extends stop(panel,
inCombatLockdown, settings). Outside combat, it must stop the drag, then read the
final GetPoint values and write settings.position = { point, relativePoint, x, y },
preserving existing count/spells. The fake GetPoint asserts movement stopped first.
The relative frame object is deliberately excluded from saved data. Integration
must establish/reuse the correct screen-relative anchor; scale/anchor correctness
requires in-game verification, not just this fake.
Red verified in Fedora: 32 successes, 1 failure, 0 errors; position is missing.
User chose simple per-character position saving and approved continuing with the
pending capture test. Edit Mode/layout profiles are deferred; no dependency added.
Implemented optional third settings argument to PanelMovement.stop: after stopping
outside combat, GetPoint(1) supplies anchor names/offsets for settings.position.
The relative frame return is ignored. Optionality preserves Startup until integration.
All 33 tests and PanelMovement syntax validation pass in Fedora. No refactoring
needed. User approved the implementation after confirming Startup already guards
drag start with InCombatLockdown. Committing the passing position-capture slice.
Combat position preservation and restoration on startup remain separate reviewed
steps. Startup still does not supply settings, so reload still resets position.

Deferred Edit Mode reference: https://github.com/p3lim-wow/LibEditMode/wiki
The library supports frame editing and layout callbacks, but addon-owned saved
positions and secure-frame verification would still be needed.

Reference for GetPoint's five return values: Blizzard EditModeManager source at
https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_EditMode/Shared/EditModeManager.lua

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
rejection, and existing casting/dragging in-game. Counts determine startup slots; immediate command layout updates await in-game verification. Reload persistence is verified; character isolation remains unverified.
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
