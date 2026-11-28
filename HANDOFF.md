# Healrow session handoff

Updated: 2026-11-28. Read AGENTS.md for collaboration rules and README.md for setup/design.

## Goal and scope

Build a public WoW healing addon inspired by Healium: visible spell buttons beside
party members, without modifier-click memorization. Improve spell editing, appearance,
and automatic group visibility. Target dungeon healing for all healer classes eventually.
Forever comes first; Classic is deferred. Current test character is a paladin.
Repository: https://github.com/jacobferlin/Healrow (public).
Publishing to CurseForge or similar is a later goal; no publishing account/project or
release pipeline has been set up. A license has been suggested but not added.

## Current state

Latest gameplay commit: `ba0d928` (compact rows and shared drag handle), pushed to main.
Its GitHub Actions run passed: https://github.com/jacobferlin/Healrow/actions/runs/46161142524
This handoff and session-start guidance are a subsequent documentation change.
Always inspect current Git status and log rather than assuming this snapshot is current.

Eight Busted tests pass. VS Code Testing discovery and green results were confirmed
by the user. Host commands must run through the `fedora` container; `busted` works
inside it, and `./scripts/busted-host` works from the host at the repository root.
CI runs on pushes to main and PRs targeting main, not ordinary branch pushes.

Production modules register on WoW's shared addon table via `local _, addon = ...`.
Tests use loadfile with the same arguments, not require-based production exports.
`tests/support/loadModule.lua` provides isolated module loading for behavior tests.

Startup creates five fixed rows: player, party1, party2, party3, party4. Each uses
SecureUnitButtonTemplate with a unit watch, and has a child SecureActionButtonTemplate
healing button targeting the same token. Names refresh on roster/name/world events
and OnShow. WoW owns row visibility; there is no combat-deferred roster rebuild.
All rows share a draggable panel, with a separate handle and compact name column.
Dragging starts only outside combat. Position is not saved across reloads.

## Verified in Forever by the user

- Addon discovery/loading without Lua errors; /reload was enough to discover it.
- Only the player row appears solo; full name displays correctly.
- Holy Light casts on the player even with another target selected.
- Compact layout and handle dragging work; casting still works afterward.
- Interface number: 16001. Installed build observed: 1.60.1.71139.
- Holy Light spell ID on the development character: 647; currently hardcoded.
- UnitName("player") returns first name and surname separately.
- GetUnitName("player", true) returns the full display name.
- GetNumGroupMembers() returns 0 solo; grouped count was assumed, not measured.

## Pending verification and limitations

Party behavior has NOT been tested in-game. Verify names, join/leave visibility,
slot reassignment, and that each button heals its displayed unit without reloading.
Then verify roster changes in combat, no blocked-action errors, and label/target
consistency. Also check entering combat during an active drag; only the drag-start
guard has been implemented. Do not claim combat behavior is verified.

Only Holy Light 647 is configured. No automatic rank selection, class presets,
spell editor, saved position, health bars, or group-only visibility setting exists.
Solo visibility is intentional for development. Raid behavior is not supported or verified.
The old PartyUnits count module and its two tests remain but startup no longer uses it;
consider removing them in a small reviewed cleanup rather than forcing them into the design.

## Next session

First propose checking party behavior with the user when a party is available.
Agree on the acceptance scenario before edits; diagnose any observed failure before
adding features. If no party is available, choose another small step together
(e.g. obsolete module cleanup or position persistence); neither is pre-authorized here.

Continue one behavior at a time: review test, demonstrate red, pause, implement,
review green/refactor, and commit/push when requested. For simple UI composition,
use agreed in-game checks rather than tests that only mirror UI calls.
Explain Lua and addon concepts as they arise. Use functions and explicit dependencies,
not class hierarchies or boilerplate architectural folders. Work directly on main.

## Local installation

Project: /home/jacob/Projects/Healrow
Forever: /home/jacob/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_
Its Interface/AddOns/Healrow is a symlink to the project; edits are immediately available
to the game after reload. Installations are outside the default writable sandbox;
request the needed filesystem access for edits instead of moving the project.
GitHub CLI is installed and authenticated inside fedora. Git uses HTTPS and the
GitHub no-reply author address. Do not print or copy authentication tokens.
