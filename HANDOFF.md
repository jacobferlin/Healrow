# Healrow session handoff

Updated: 2026-12-02. Read AGENTS.md for collaboration rules and README.md for setup/design.

## Current planning checkpoint

Session began on clean main aligned with origin/main at f28bf72
(maximum-health event refresh). Working directly on main.
User selected shared button count and spell assignments across every row, spells
first with macros deferred, and per-character persistence across reloads.
User selected 1–5 buttons and always-available drop-to-replace editing outside combat.
User selected `/healrow buttons N`, three empty slots initially, and clearing removed
assignments when reducing the count. Added tests/ButtonSettings_spec.lua: defaults()
must return { count = 3, spells = {} }. Demonstrated red in Fedora: 13 successes,
one error because src/ButtonSettings.lua did not exist. User approved the test.
Implemented src/ButtonSettings.lua with defaults() returning a fresh defaults table.
All 14 tests and module syntax validation pass in Fedora. No refactoring needed.
User approved the green implementation; committed as 509c170 (not pushed). Module is not loaded by
the TOC or connected to UI/persistence yet. Empty slots are
represented by absent entries in spells; count independently controls visible slots.
No implementation is authorized past the required test/review checkpoints. Verify Forever's spell
cursor APIs before implementing drag/drop; macro APIs can wait until macros are scoped.
User approved testing count increase. Added an uncommitted test: setCount(settings, 5)
changes count from three to five in place, preserving fixture spell IDs in slots one
and three, with slots two/four/five empty. Red verified in Fedora: 14 successes,
one error because setCount did not exist. User approved the red test. Implemented
setCount as settings.count = count, leaving assignments untouched. All 15 tests and
module syntax validation pass in Fedora; no refactoring needed. User discussed pure
versus mutable settings and explicitly chose to retain the original in-place update.
Count-increase slice committed as 794d2bb (not pushed). UI changes will need explicit application
at the WoW boundary; mutating settings alone does not update buttons.
User approved adding the shrinking test. Uncommitted test now reduces five slots to
three, expecting assignments in four/five removed and assignments in one/three
preserved (slot two is empty). Demonstrated red in Fedora: 15 successes, one failure;
count changes correctly but removed assignments remain. User approved the red test.
Implemented a numeric loop from count + 1 through the previous count, removing each
assignment with nil before updating count. All 16 tests and module syntax validation
pass in Fedora; no refactoring needed. User approved the green implementation and
requested commit and continuation; shrinking slice committed as 33c5ad1, not pushed.
User agreed to reject invalid counts without modifying settings rather than clamp.
Added an uncommitted zero-count test: settings and assignments remain unchanged,
and setCount returns false. Demonstrated red in Fedora: 16 successes, one failure;
previous implementation set count to zero and erased assignments. User approved
the red test. Implemented an early count < 1 guard returning false before mutation.
All 17 tests and module syntax validation pass in Fedora; no refactoring needed.
User approved the green implementation; committing the minimum-count guard.
Next proposed test for agreement: count six returns false without changing settings.
No UI/TOC/persistence changes.
Above-five, fractional/non-numeric inputs and success-result behavior remain to be
covered, one reviewed behavior at a time. Main is three commits ahead of origin/main.
No TOC, UI, or persistence changes yet.
Party/combat verification and world/roster health refresh remain open alternatives.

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
Design references were committed on `main` as `1631c2d`; not pushed. The working
tree was clean immediately after that commit. Tests were not rerun for the
documentation/image changes. This handoff update follows that commit.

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
All rows share a draggable panel; health bars now serve as the drag area, with
the permanent header removed (latest change unverified in-game). Drag starts are
guarded outside combat. Position is not saved across reloads.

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
spell editor, saved position, live health bars, or group-only visibility setting exists.
Solo visibility is intentional for development. Raid behavior is not supported or verified.
The old PartyUnits count module and its two tests remain but startup no longer uses it;
consider removing them in a small reviewed cleanup rather than forcing them into the design.

## Next session

Coding is paused at the user's request to study Forever's native UI style.
The user supplied three screenshots from their client (gameplay, character/bags,
and game menu) and reports party frames look like five regular player frames.
Style references: thin aged bronze bevels, dark inset surfaces, brown title strips,
gold labels, and square framed spell icons. The user agreed to a static mockup
with current-health bars and an illustrative incoming-heal state. Prediction API
behavior in Forever remains unverified; spell previews are a separate concern.
The user liked the first mockup's palette and requested five buttons per row and
lighter framing for continuous use in group content. Agreed second concept:
names inside health bars, five buttons per row, no outer box or permanent header,
thin bronze rims, percentage omitted at full health, incoming healing illustrative.
The user approved saving the compact mockup as the visual reference. It is stored
at [docs/design/healrow-compact-concept.png](docs/design/healrow-compact-concept.png)
and linked from README.md. This is an AI-generated concept, not implemented UI;
spell artwork and incoming healing are illustrative.
All three original user screenshots are preserved unchanged under
`docs/design/screenshots/`. [docs/design/README.md](docs/design/README.md) indexes
them and records the art-style summary, selected direction, and open decisions.
The first visual slice is implemented: Startup.lua creates a
45x45 Holy Light icon using C_Spell.GetSpellTexture(action.spell). Normal atlas
UI-HUD-ActionBar-IconFrame (texture ID 7948326) was confirmed by the user on
Forever's ActionButton1. The rim and pressed/hover atlases use 46x45 dimensions.
The icon mask uses its native atlas size with a centered anchor; sizing the mask
to the button clipped too much artwork. No bundled images or new modules needed.
Secure casting attributes and dragging are unchanged. Custom action-bar scale is
not accounted for. The user confirmed the normal icon fill and border now match
native buttons in a comparison screenshot, and confirmed dragging and self-casting
with another target selected still work. Hover/press appearance is unconfirmed.
This slice is committed as `01ad051` on main; not pushed.

Eight existing tests and luac syntax validation passed in Fedora via
flatpak-spawn --host (the sandbox lacks /usr/bin/distrobox directly). No tests
were added to mirror visual wiring. The user authorized appearance-only health bars, then approved custom bar and
button proofs after adapting native rims proved unsatisfactory. The button must
remain square and share the bar's exact outer height. Selected proof is
`docs/design/healrow-matching-frames-proof.png`; obsolete mismatched proofs were
removed by the user.

Current implementation in Startup.lua (user reviewed and requested commit):
- Static green bar 207x43, square Holy Light button 43x43, both centered on 45px rows.
- Shared custom rim `media/BronzeFrame.tga`: 256x256 uncompressed 32-bit TGA,
  transparent center; original generated PNG at docs/design/healrow-frame-source.png.
- Local drawHealthBorder uses eight slices with 16% corner cuts; native atlas
  cropping/tint experiments and all diagnostic previews are removed.
- Real spell icon still comes from C_Spell.GetSpellTexture(647), with the existing
  Blizzard icon mask scaled from 45px to43px. Icon art is not replaced by generated art.
- Normal custom rim, darker pressed rim, additive hover rim; protected action
  configuration, unit watches, and name events unchanged.
- No live health values/events, incoming healing, or five-button layout.

The user approved the custom frames' in-game appearance and removed obsolete
mismatched proofs. Documentation links now follow the remaining proof filename.
Eight Busted tests and luac validation pass in Fedora. TGA dimensions, alpha, and
transparent center verified during conversion. The PNG was decoded with system
libpng and area-resampled with alpha weighting to WoW's power-of-two texture size;
no runtime image dependency was added. The user also confirmed hover/press, self-casting with another target selected,
and dragging still work. Custom-frame slice committed as `7f25bd9`; not pushed.

Header-free drag slice committed as `2912c8c` on main, not pushed: permanent drag header and
28px row offset removed; panel height reduced to match its five 45px rows at48px
spacing. Each healthPreview now receives left-drag events and moves the shared
panel through startMoving/stopMoving callbacks. InCombatLockdown guards drag start;
spell buttons have no drag handlers. Eight tests and syntax validation pass.
User confirmed it still works and looks good after the agreed in-game checks.
Entering combat mid-drag remains unverified. User reviewed the demonstrated red
test in tests/Health_spec.lua: Health.fraction(320, 640) returns0.5 (half bar).
Implemented src/Health.lua as a pure module on the shared addon table; fraction
returns current / maximum. Nine tests and syntax validation pass. Contract assumes
positive maximum and current within0..maximum; zero/invalid values are not handled
yet. This slice is uncommitted and awaits user green/refactor review. No refactor
was needed. Module is not in the TOC or UI yet, so in-game behavior is unchanged.
Reviewed calculation committed as `e3d2bb2`, not pushed. Added the next uncommitted
test: Health.fraction(0, 0) should return0 (empty fill). Demonstrated red in Fedora:
nine successes, one failure; actual NaN versus expected0. User approved proceeding.
Implemented an explicit maximum ==0 guard returning0 before division. All ten
tests and syntax validation pass; no refactoring was needed. STOP for user green/
implementation review before the next behavior. The user approved the green
implementation; committing this zero-maximum slice. No TOC, WoW API, or UI change
has been made. Next proposed behavior: read current and maximum health through
injected functions for a supplied unit token, then use the reviewed fraction
calculation. Agree on its test before implementation; do not add speculative
clamping cases without a concrete need.
Zero-maximum behavior committed as `cf5a627`. Added the next uncommitted test:
Health.readFraction("party2", unitHealth, unitHealthMax) must use party2's150/600
health (0.25), not the player's640/640. Injected functions look up values by unit
in fixture tables. Demonstrated red: ten successes, one error because readFraction
does not exist. User approved the test. Implemented readFraction by passing the
unit token to both injected readers and delegating to Health.fraction. Eleven
tests and syntax validation pass; no refactoring needed. User approved the green
implementation; committing this slice. No WoW UI changes. Next proposed step:
load Health via the TOC and connect the bar to current health at startup/on-show,
with agreed in-game verification. Event-driven updates should be a separate slice.
Reader committed as `88e49c2`. User authorized initial UI integration; now
uncommitted: TOC loads Health before Startup, refreshHealth reads the row token
through UnitHealth/UnitHealthMax on creation and OnShow, sizes fill to201*fraction,
and hides it when empty. Fill height is38 with existing insets. Eleven tests and
syntax validation pass. No new test mirrors UI wiring. Next in-game check: reload
outside combat at full health, then reload while injured and verify proportional
fill/dark missing health, readable name, and working casting/dragging. It does not
yet follow damage/healing continuously. Fresh login/world transitions remain
unverified. STOP for in-game review before commit or event-driven updates.

BLOCKING CLIENT FINDING: Forever UnitHealth returned a secret number and the
current initial integration errors in Health.fraction during division. Ordinary
Lua tests cannot model the game's secret-value rules. Do not use fraction,
arithmetic, comparisons, or Lua width calculation on these health values.
Blizzard SimpleStatusBarAPIDocumentation marks SetMinMaxValues and SetValue as
AllowedWhenTainted; native UI passes UnitHealthMax/UnitHealth directly to them.
Proposed correction: a native StatusBar renders the value, with existing gradient,
custom border and name layered appropriately. No restriction bypass is intended.
Added failing regression test for Health.updateBar forwarding opaque table tokens
to a fake bar's range/value setters unchanged, with the correct party2 unit.
Eleven tests pass and one errors (updateBar missing). These tokens check forwarding,
not actual secret handling. STOP for user test review before implementation.
User approved the test. Implemented Health.updateBar to forward maximum/current
unchanged to SetMinMaxValues/SetValue. Startup now uses a fixed-size native StatusBar
with the existing gradient, with a child foreground frame for border/name layering.
No fraction, width arithmetic, or zero comparisons are applied to client health.
All twelve tests and syntax validation pass. User confirmed no client errors and
working casting/dragging. They explicitly chose to skip reloading while injured;
do not ask them to repeat that check. Partial-health fill accuracy remains
unverified. Correction remains uncommitted. Still reads only on
creation/show; health events remain out of scope. Existing fraction/readFraction
helpers remain for ordinary-number tests but are documented unsafe for secret
health and unused by startup; consider removing this obsolete path in reviewed
cleanup after native display is verified. Zero-range behavior requires client
verification rather than assuming the old arithmetic test establishes it.
Initial secret-safe display committed as `b2274aa`; not pushed. User authorized
health events, then agreed to drop the proposed shouldRefresh interface/test in
favor of WoW's native unit filtering. No shouldRefresh implementation exists.
Startup now registers UNIT_HEALTH via RegisterUnitEvent(event, unit) on each fixed
row; OnEvent refreshes health for that event and keeps existing name handling for
other events. Twelve tests and syntax validation pass; no redundant wiring test.
This slice is uncommitted. Next in-game check: reload once, then observe health
fall/recover during normal play without further reloads; verify casting/dragging
and no secret-value errors. Do not request an injured reload (user skipped it).
User confirmed continuous health updates without errors and working casting/
dragging. This health-event slice remains uncommitted. They reported an 'Interface
action failed because of an AddOn' chat warning when attempting a combat drag.
StartMoving is guarded, but OnDragStop unconditionally calls StopMovingOrSizing;
this is a likely source, not yet confirmed by a blocked-action trace.
Added tests/PanelMovement_spec.lua requiring no StopMovingOrSizing call while
InCombatLockdown is true. Red: twelve successes, one error (module missing).
User approved the regression test. Added src/PanelMovement.lua with stop(panel,
inCombatLockdown): calls StopMovingOrSizing only outside combat. TOC loads the
module before Startup; the drag-stop callback delegates to it. Thirteen tests and
syntax validation pass; no additional refactor. User confirmed combat drag attempts
no longer produce the warning. Guard fix and health-event updates committed as
`35e4ce4` on main; not pushed.
Normal dragging/casting after this guard change have not been separately reported.
Starting a drag outside
combat then entering combat is still unresolved; this guard does not solve it.
Latest uncommitted slice: Startup registers UNIT_MAXHEALTH through RegisterUnitEvent
for each fixed token; it shares the secret-safe refreshHealth path with UNIT_HEALTH.
Thirteen tests and syntax validation pass. No redundant wiring test added. Next
in-game result: user reports no errors but maximum-health changes are difficult
to distinguish visually, including on the native bar. Treat range updates as
unconfirmed, not failed: current/max may change together while the bar stays full.
Do not ask for injured reload. Additional verification can wait for ordinary play
or a separately agreed event diagnostic; no health-value inspection is needed.
User requested commit/push and a break with that limitation documented.
Session stops here. Next session: read this snapshot and current Git status/log;
propose health refresh on login/world entry and roster changes before edits.
Preserve one-behavior test review; do not resume implementation without discussion.
Initial world/roster health refresh remains a later slice.
Five-button layout is not implemented. Party/combat behavior
remains pending.

When coding resumes, propose checking party behavior with the user when a party is available.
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
