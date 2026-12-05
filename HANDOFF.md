# Healrow session handoff

Updated: 2026-12-05. Read AGENTS.md and README.md at session start.

## Current checkpoint

Working directly on main; no push requested. User is ending this chat and will
continue in another. Final documentation checkpoint records the agreed language
and design guidance; no implementation work should resume automatically.
Last code commit: `fc24d2a` (Extract reusable spell slot allocation).

## Agreed language and design direction

README.md's Domain language section is the source of definitions. AGENTS.md explains
how to use/evolve that language with the user, drawing on Evans' Domain-Driven
Design and Ousterhout's A Philosophy of Software Design. The user wants a slower
pace: concrete language and behavior before interfaces, modules, or tests.

Slot is an ordered configuration position with an optional assigned Spell. The
configuration is shared across party members. A Button exists only for an assigned
slot and casts its spell on a particular member. Five slots containing three spells
means three buttons per displayed member, at the assigned positions. Empty slots
have no button. Their visual appearance has not been decided.
Current UI still creates clickable WoW button frames for empty slots with no spell
action; README explicitly documents this mismatch. No runtime change was made.
PartyRow is an existing implementation name for a visual grouping, not an agreed
additional domain entity. Domain nouns do not imply classes/modules.

## Paused implementation and review

User asked to remove current changes during the design discussion. Removed only
the uncommitted SpellSlots visibility implementation/test, restoring both files to
HEAD. The committed allocation module and reuse test remain; no commits reverted.
SpellSlots is not in the TOC or connected to Startup. Last verification after that
removal: all 35 tests pass in Fedora. Subsequent changes were documentation only;
git diff whitespace validation passes. No new tests or refactoring pending review.

Design review identified possible improvements, not approved implementation:
- Existing SpellSlots exposes button storage and callbacks while hiding little;
  its allocation role should not be confused with domain Slot configuration.
- Startup has 233 lines combining wiring, presentation, geometry, and lifecycle;
  line count alone is not a reason to split it.
- Keeping the local row closure versus a cohesive PartyRow module was compared.
  Both can hide UI details. The user was confused by interface-first discussion;
  pause that proposal and build shared language first.
- Geometry formulas repeat. Ownership of layout knowledge deserves review.
- PartyUnits and Health.fraction/readFraction are obsolete runtime paths; removing
  them and their tests is a possible reviewed cleanup, not authorized work yet.
- Prefer observable behavior tests and deep interfaces over trivial wrappers,
  internal call-count tests, or many injected callbacks solely for testing.

## Next chat

Read AGENTS.md, README.md, and this snapshot; inspect Git status/log.
Resume the domain discussion at the user's pace. A useful next question is how an
empty slot should appear and be edited, since it has no button in the agreed model.
Do not assume the previous slot-visibility tests or PartyRow extraction are the
next step. Agree on behavior/design before code and preserve red/green reviews.
Position persistence remains the user's unfinished feature request; return to it
after the agreed design work rather than expanding into an open-ended rewrite.

PanelMovement.stop optionally captures position after stopping outside combat.
Capture and combat preservation are reviewed/committed. Startup already guards
start directly; no start extraction performed. User chose simple per-character
position saving, deferring Edit Mode and dependencies. Startup does not yet pass
settings or restore position, so reload still resets it. Screen-relative anchor
and UI-scale correctness need in-game verification. Mid-drag combat is unresolved.

Live resizing (`089a703`) is reviewed and verified in-game: growth/shrink/regrowth,
empty clicks, health/name display, dragging, invalid/combat rejection without
warnings, commands after combat, and count persistence. Assigned-spell reuse and
party behavior remain unverified; empty solo slots do not establish them.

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
rejection, and existing casting/dragging in-game. Counts determine startup slots; immediate command layout updates are verified in-game. Reload persistence is verified; character isolation remains unverified.
Standalone Lua tests will not prove saving/reloading or
isolation between characters; those require in-game checks.

## Implemented UI and verified behavior

Forever first; Classic deferred. Interface 16001; observed build 1.60.1.71139.
Startup creates fixed player and party1–party4 rows using secure unit watches,
with configurable spell buttons targeting each row's token. The former prototype
used Holy Light 647. Solo display,
full names, casting on self with another target selected, and dragging work.
Party behavior and combat roster changes remain unverified.

Rows have 207x43 health bars and square 43x43 spell buttons on a shared draggable
panel. Custom bronze borders use media/BronzeFrame.tga; icons use the real spell
texture. Appearance, hover/press, and health-bar dragging were approved in-game.
Design references and original screenshots are under docs/design/ and indexed
there. Configurable button counts are implemented; incoming healing remains illustrative.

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
