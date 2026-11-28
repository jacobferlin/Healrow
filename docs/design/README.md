# Forever visual reference

Saved 2026-11-28. These references guide Healrow's appearance; they do not
establish implemented behavior or exact texture, font, and API availability.

## Actual game screenshots

Original PNG attachments supplied by the user, copied without modification:

- [Gameplay](screenshots/forever-gameplay.png): player frame, action buttons,
  minimap, quest tracker, and their proportions against the game world.
- [Character and bags](screenshots/forever-character-and-bags.png): window
  borders, title strips, equipment slots, tabs, and close buttons.
- [Game menu](screenshots/forever-game-menu.png): panel construction and red
  command buttons.
- [Native player frame, 100%](screenshots/forever-player-frame-100.png) and
  [200%](screenshots/forever-player-frame-200.png): user-provided close-ups of
  the warm metallic rim, clipped corners, shared dividers, and shaded bars.

These show the user's installed client with its current configuration and addons,
not a controlled capture of an entirely unmodified interface. The user reports
that party frames look like five regular player frames; no party is pictured.

## Art style

The core impression is tactile fantasy craftsmanship: aged metal, dark textured
surfaces, inset controls, and highlights that make edges feel raised. Decoration
concentrates around borders while content stays compact and readable.

| Element | Observed treatment |
| --- | --- |
| Materials | Dark brown/charcoal surfaces, aged bronze and gold edging |
| Borders | Layered bevels, dark recessed edges, restrained highlights |
| Player frame | Circular gold portrait rim, dark name strip, tightly stacked status bars |
| Action buttons | Square painted icons in beveled metal rims with narrow gaps |
| Windows | Dark interiors, brown textured title strips, reinforced corners, small red close buttons |
| Text | Gold headings and light labels; shadows help contrast against busy backgrounds |
| Color | Quiet framing, with saturated icons and semantic status colors drawing attention |
| Ornament | Sculpted accents around major structures, smaller functional controls within |

Large windows are temporary; Healrow remains visible during group combat. Borrow
their materials and edge treatment without adopting their heavy framing.

Blizzard's [Mainline PlayerFrame.xml](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_UnitFrame/Mainline/PlayerFrame.xml)
draws its main frame using one `UI-HUD-UnitFrame-Player-PortraitOn` atlas region;
the health fill and masks are separate regions. This does not establish that
Forever uses the same region, or that its rectangular rim is separately reusable.
The user confirmed that region in Forever and also the 133x51 PortraitOff variant.
An in-game preview showed a fixed internal divider in PortraitOff, unsuitable for
our single-bar layout. Native action-button slices were also explored, but their
inner recess was difficult to adapt to a wide health bar. The current implementation
uses purpose-made artwork instead.

## Selected Healrow direction

The first custom runtime rim is [media/BronzeFrame.tga](../../media/BronzeFrame.tga),
converted from [the generated transparent source](healrow-frame-source.png).
It is shared by a 43x43 spell button and 207x43 static health preview; the wide
bar uses eight slices, preserving corner proportions. The user reviewed the custom
frames in-game and approved their appearance, and confirmed hover/pressed feedback,
casting, and dragging still work with the custom frames.

[Matching custom frames proof](healrow-matching-frames-proof.png) records the
approved matching bronze material, clipped corners, and equal outer heights.
The square button keeps its original 1:1 aspect ratio. This generated board is a
visual reference; its icon, lettering, and scale are illustrative. The actual
addon obtains Holy Light's icon from WoW. Obsolete mismatched proofs were removed
by the user.

[Compact concept mockup](healrow-compact-concept.png) — the user liked its palette
and appearance and asked to preserve it as the visual reference.

- Five compact rows with five spell buttons per row as the layout reference.
- Green health fill, dark missing-health region, and thin bronze rims.
- Names inside health bars; percentages omitted at full health.
- No enclosing window, permanent title bar, portraits, or separate row containers.
- World visible between rows; preserve enough health-bar width for quick reading.
- A pale incoming-heal segment is visually distinct from current health.

The mockup is AI-generated, including its altered gameplay backdrop and spell
artwork. Use the original screenshots above for actual game details. Exact sizes,
fonts, textures, movement controls, and spell choices remain to be agreed and
verified in-game. Live health bars and five-button rows are not yet implemented;
incoming-heal support in Forever remains unverified. Previewing a spell before
casting is a separate, more complex behavior, not a commitment in this concept.
