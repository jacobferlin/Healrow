# Healrow

Visible healing spell buttons beside each party member.

For session continuity, read [AGENTS.md](AGENTS.md) and [HANDOFF.md](HANDOFF.md).

The prototype displays your full character name and the saved number of spell slots.
Startup slot counts and empty-slot behavior were verified in Forever.
Each name sits inside a health bar with a custom bronze border shared with the
square spell buttons. Appearance was approved in Forever. The latest integration
reads current health when a row is created or shown and now listens to
`UNIT_HEALTH` and `UNIT_MAXHEALTH` filtered by its fixed unit token. Continuous
health changes were verified in-game; maximum-health handling produces no client
errors, but its range update remains visually unconfirmed. Incoming healing is not
implemented. The user confirmed no client errors
and working casting/dragging after integration. Partial-health fill accuracy remains
unverified; the injured-reload check was skipped at the user's request.
Forever may return health as a secret number. Startup forwards health and maximum
directly to a native StatusBar, which computes the fill inside WoW; addon Lua must
not divide or compare those values. Standalone tests cannot reproduce that runtime.
The bar and button now share a 43-pixel outer height; the button remains square.
Both use [the custom frame asset](media/BronzeFrame.tga), an uncompressed 256x256
32-bit TGA with a transparent center. The bar preserves corners and stretches only
straight edges. The generated source is preserved in
[the design references](docs/design/README.md). WoW loads the image by its addon
texture path; it is not listed as executable code in the TOC.
Assigned spell icons come from `C_Spell.GetSpellTexture(spellId)` and are not tinted.
Empty slots use a dark fill and have no spell action; spell editing is not implemented.
The custom frames, hover/pressed feedback, self-casting with another target selected,
and dragging were confirmed in-game by the user.
The permanent drag header has now been removed. Drag a health-bar area to move
the shared panel outside combat; spell buttons retain their casting role.
The user confirmed this interaction change works in-game. Entering combat during
an active drag remains unverified.
Both drag start and stop are now guarded against combat lockdown; the user
confirmed a combat drag attempt no longer produces a blocked-action warning.
Self-casting with another target selected has been verified in Forever.
Fixed party rows with secure unit watches and event-driven name updates are
implemented. Solo display and self-casting have been verified; party roster changes
and combat visibility still need in-game verification.

## Domain language

These terms describe Healrow's behavior; they do not prescribe classes or modules.

| Term | Meaning |
| --- | --- |
| **Party** | The group whose members Healrow displays for healing. |
| **Party member** | A member whose health is displayed and who can receive a spell through Healrow. |
| **Spell** | An ability the player can assign to a slot and cast. |
| **Slot** | An ordered position in the player's configuration, with an optional assigned spell. |
| **Button** | A clickable control for a slot with an assigned spell, displayed for a particular party member. Clicking it casts that spell on that member. Empty slots have no button. |

The same slot configuration is shared across party members. For example, five slots
may contain three spells and two empty positions. Each displayed member then has
three buttons, at the positions of the assigned slots. Slots describe configuration;
buttons represent assigned spells in the UI.
Reducing the slot count removes trailing slots and their assignments. Increasing
it adds empty slots.

Terms such as **frame** and **unit token** describe WoW implementation details.
A visual row groups a member's name, health, and buttons; it is not an additional
gameplay entity. Existing code names may predate this vocabulary.

The current implementation still creates clickable WoW button frames for empty
slots, with no casting action. This differs from the agreed model above; aligning
the implementation is pending. The appearance of empty slots is not defined here.

## Visual design reference

See the [art-style notes and original game screenshots](docs/design/README.md)
for the visual references and their limits.

The [compact concept](docs/design/healrow-compact-concept.png) is the user-approved
visual reference, saved on 2026-11-28. It is an AI-generated mockup, not an in-game
screenshot of implemented Healrow behavior.

![Compact Healrow design concept](docs/design/healrow-compact-concept.png)

The direction uses green health bars with names inside, thin bronze borders,
five spell buttons per row, and no enclosing window or permanent title bar.
Health percentages are omitted at full health. Spell icons are illustrative;
incoming healing is a visual proposal whose Forever behavior remains unverified.
Live health bars and configurable startup slots are implemented and verified in Forever.

## Development

### Character settings

`/healrow buttons N` accepts whole numbers from 1–10 outside combat. Settings
default to three empty spell slots. Startup creates the saved number of slots on
every row. Accepted count commands now update visible slots immediately outside
combat, reusing existing buttons and hiding/clearing removed slots. Live resizing,
reload persistence, and invalid/combat rejection were verified in Forever. Invalid/combat commands do not
request layout changes.
`Healrow.toc` declares `HealrowCharacterSettings` as SavedVariablesPerCharacter.
Startup waits for Healrow's `ADDON_LOADED`, then uses ButtonSettings.load to retain
the restored table or create defaults. The command handler mutates that same table;
WoW handles storage on reload/logout. No explicit save function is needed.
Reload persistence was verified in Forever. Isolation between characters remains
unverified because the user currently has only one character.

To check persistence, set `/healrow buttons 4`, reload, then inspect
`/dump HealrowCharacterSettings.count` (expected 4). On a second character with no
prior saved settings, expect 3; set it to 5, then return to the first character
and confirm its count is still 4. Also check casting/dragging and Lua errors.

### Test tooling

Tests use Busted 2.2.0 with Lua 5.4 in the `fedora` container.
This does not establish compatibility with WoW's embedded Lua runtime.
Busted is development tooling and will not ship with the addon.

Install dependencies inside the Fedora container:

```sh
sudo dnf install lua lua-devel luarocks gcc make
sudo luarocks --lua-version=5.4 install busted 2.2.0-1
```

From the repository root on the host, run `./scripts/busted-host`.
Inside the container, run `busted`. The `.busted` file configures test discovery
under `tests/` and the module search path under `src/`.

### VS Code Testing panel

Install the recommended extension **Busted Test Explorer**
(`bubuabu.busted-test-explorer`). Open Healrow as the workspace folder.
The Testing panel discovers `tests/**/*_spec.lua` and runs tests using
`scripts/busted-host`, which forwards arguments into the `fedora` container.
Run individual tests with their play buttons and inspect failures in Test Results.
If needed, use **Developer: Reload Window** after installing the extension.
The existing **Test Healrow** task also uses the same launcher.

The first test checks that a spell action configuration preserves the supplied
spell ID and targets the player. Its spell ID is a fixture, not a verified
Forever Holy Light ID. The former hardcoded prototype used spell ID 647, confirmed on the
development paladin; startup now uses saved assignments. `Healrow.toc` targets Forever interface 16001.

## Continuous integration

GitHub Actions runs `busted` on pushes to `main` and pull requests targeting `main`.
The workflow in `.github/workflows/tests.yml` installs Lua 5.4 and Busted 2.2.0
on a fresh Ubuntu runner. Results appear in the repository's Actions tab.
These checks exercise standalone Lua logic, not in-game addon behavior.

## Automatic party rows: implementation awaiting in-game verification

Startup creates five rows outside combat, assigned permanently to `player` and
`party1` through `party4`. A token identifies a roster slot, not a particular
character; WoW may reassign its occupant when the roster changes.

A secure unit watch is registered on each row so WoW controls whether the whole row
and its child healing buttons are visible, including during combat. Each button
must target the same token as its row. Refresh name text separately on roster/name
events and when a row becomes visible, using `GetUnitName(unit, true)` for Forever's
full names. Configuration changes to protected buttons still require being out of combat.

```mermaid
flowchart TD
    A[Create row outside combat] --> B[Assign fixed unit token]
    B --> C[Configure healing buttons for that token]
    B --> D[Register secure unit watch]
    D --> E{Unit exists?}
    E -->|Yes| F[WoW shows row and children]
    E -->|No| G[WoW hides row and children]
    H[Roster/name event or row shown] --> I[Refresh name for the same token]
```

The startup integration uses `SecureUnitButtonTemplate` rows and refreshes labels on
`GROUP_ROSTER_UPDATE`, `UNIT_NAME_UPDATE`, `PLAYER_ENTERING_WORLD`, and `OnShow`.
It does not rebuild or retarget rows in response to roster changes. In-game
verification on Forever, especially in combat, remains pending. The earlier
`PartyUnits` count-based module is no longer used by startup.

Reference implementations: [oUF unit watching](https://github.com/oUF-wow/oUF/blob/master/ouf.lua),
[Cell secure party headers](https://github.com/enderneko/Cell/blob/master/RaidFrames/Groups/PartyFrame.lua),
and [oUF name updates](https://github.com/oUF-wow/oUF/blob/master/elements/tags.lua).
These illustrate secure visibility and separate display updates; Healrow does not
need to adopt either framework as a dependency.
