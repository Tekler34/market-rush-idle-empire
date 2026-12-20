# Shop lighting · v0.4.25-beta

The [cabinet lighting](../scripts/gameplay/cabinet_light.gd) uses original hand-positioned highlights in each cabinet's source coordinates. The [district](../scripts/gameplay/market_district.gd) creates a small luminance/alpha window mask mathematically. Lamps use the existing street gradient. The light pools, shadows and basket retain the original in-project textures and attribution. No external images, models or audio were added. [Screens and film](visual/light-0425/) are rendered game captures from the isolated QA scene.

# Department finishes · v0.4.24-beta

[Bay artwork](../assets/premium/interior/bays.png) is original project artwork baked by [bake_bays.gd](../tools/bake_bays.gd) with Godot 4.5.1. Rebuild with `godot --headless --script res://tools/bake_bays.gd` followed by `godot --headless --import`. Each of the ten cells holds a ground inset plus a sign or hardware. The cooler emblems depict a milk bottle, egg, droplet and citrus slice. Sign text uses the existing localized names and each crest reuses the corresponding catalog icon. No external artwork or fonts were added. The [review frames](visual/bays-0424/) are runtime captures.

# Hand basket and checkout · v0.4.23-beta

The red basket is the original pack's [basket_hand.png](../assets/premium/decorations/basket_hand.png). The lip is a polygon sampling the same texture above the merchandise. The [counter](../assets/premium/interior/checkout.webp), product carry and shelf artwork, crew sheets and 0.4.22 contact shadow retain their previous sources. New grip transforms, parcel paths and the short scanner beam are drawn in Godot. No external image, audio, model or font was added. The [captures](visual/parcels-0423/) come from Godot and the test emulator.

# Crew motion · v0.4.22-beta

The player, cashier, stocker, warehouse worker, manager and robot use regions of their existing owner-supplied front and profile art. The handheld scanner reuses the existing management illustration. The joint contours, eyelid curves and motion in [CrewMotion](../scripts/gameplay/crew_motion.gd) were authored for this game. The [contact shadow](../resources/characters/contact.tres) is a shared Godot gradient. This release adds no external character sheet, audio or font. The captures under `visual/motion-0422` come from the game on Windows and the Android emulator.

# Neighborhood portraits · v0.4.21-beta

The [portrait sheet](../assets/premium/hud/neighbors.png) contains the ten existing characters from the owner-supplied customer pack. [The packing tool](../tools/pack_neighbors.gd) copies the top of each packed front idle pose at original scale. It introduces no new character designs or external dependency. The storefront banner, guide, product icons and speech graphics reuse existing project assets.

# Neighborhood art · v0.4.18-beta

The built-in OpenAI ImageGen tool produced the original transparent vehicle and daylight sheets. The runtime files are [traffic.png](../assets/premium/district/traffic.png) and [daylight.png](../assets/premium/hud/daylight.png). The production [packing script](../tools/pack_street.gd) accepts the external vehicle source after `--`, or `-- --hud <sky-source>` in a graphical Godot session for the daylight page and zoom glyphs. Both sources are optional for building and playing the game.

The [west sidewalk](../assets/premium/district/walk_regular.png) and [cross-street](../assets/premium/district/walk_bargain.png) strips retain pixels from the existing regular and bargain customer packs. The [zoom glyphs](../assets/premium/hud/zoom.png) are Godot renders of the project's Nunito font under the [OFL](../assets/fonts/OFL.txt). The remaining lighting uses the district's existing shared falloff and original game materials.

<details>
<summary>Generation prompts and hashes</summary>

Vehicle source SHA-256 `429e6d4f1dd4c1673ba61e37dcc498db59a1545a6cf1eb357594a33dffad576d`

```text
Original game art, a single tightly art-directed vehicle sprite atlas on a genuinely transparent square canvas for a cheerful high-angle 2D supermarket mobile tycoon. Exactly FOUR isolated vehicles, arranged in a strict two by two grid with fully transparent space between quadrants, one complete car centered in each quadrant. All seen from above, as if a premium illustrated isometric toy town, almost orthographic camera. The roof and one side are clearly visible for each vehicle. Beautiful handcrafted cartoon illustration, saturated enamel, painted highlights, deliciously rounded edges, tidy dark cocoa contour, bright cream rims and two-tone windshields with pale sky-blue diagonal reflections, dark tyres; not photoreal. Light comes from upper left. Readable at 125 px. All vehicles similar scale.
TOP LEFT: A bright coral red retro compact hatchback with ivory roof, front three-quarter view. Its headlights and nose point towards the LOWER LEFT corner. The car's long axis makes a shallow 26 degree angle to horizontal, the car is wider than tall.
TOP RIGHT: A teal mini panel delivery van with a simple orange fruit graphic on the side, REAR three-quarter view, its FRONT points UP and RIGHT, its rear doors and red taillights are visible at LOWER LEFT. Shallow 26 degrees to horizontal.
BOTTOM LEFT: A buttery yellow compact city coupe, front three-quarter view looking down steeply at its roof. Headlights and nose point towards the LOWER RIGHT, steeper 55 degree angle to horizontal.
BOTTOM RIGHT: A sky blue tiny SUV, rear three quarter view, its front points UP and LEFT and visible rear is at LOWER RIGHT. Steeper 55 degree angle.
Only the four vehicle sprites, no background, no ground, no shadows beneath or beside them, no people, no text, no real branding, no labels, no borders, no effects, no scenery. Leave 6% clear margin inside each quadrant, never crop a bumper. Use a transparent alpha channel.
```

Daylight source SHA-256 `50619b1985381a449d1e824ac5bd120cae54d4ad6221a4a6a860e1ac1ef09453`

```text
A single transparent icon sprite atlas for an original premium 2D cartoon grocery store mobile game. Exactly four separate beautifully rendered small weather medallion illustrations, same scale and consistent amber outline, elegant chunky silhouettes and painterly shiny highlights. One illustration centered in each quadrant of a square 2 by 2 grid, with clear transparent space around and between. Top left: a golden morning sun peeking over an ivory fluffy cloud with pale blue lower shade. Top right: a bright golden full summer sun with eight chunky rounded triangular rays encircling its smooth bright yellow core, no clouds. Bottom left: red orange sunset sun over coral pink clouds with little golden radiating sparkles. Bottom right: one bright ivory yellow crescent moon with two small shining stars and a little lavender cloud. Saturated warm palette, premium casual tycoon game UI quality, rich edge highlights top left. No surrounding frame or circle, no eyes, no faces, no text, no watermark, no landscape, no shadows on ground, no background. Four isolated cutouts on true alpha. They must be easy to distinguish even at 40px.
```

</details>

# Shop reactions · v0.4.17-beta

OpenAI image generation produced the original six apple expressions, clock, receipt and glint for Market Rush. The transparent 1254 × 1254 external source has SHA-256 `caf373d739279d2b9ff3b68a6a6bdbb1bf8f2772690394f21526109ebb42bac1`. The runtime [216 × 216 atlas](../assets/premium/hud/reactions.png) contains nine 72 px cells. The optional original source can be passed after `--` to `tools/pack_live.gd`. The checked-in PNG works offline.

The district and character atlases repackage artwork already credited below. They preserve the source pixels and the same usage rights. No new music or external runtime dependency was added.

# Gameplay illustrations · v0.4.16-beta

OpenAI image generation produced an original transparent 1254 × 1254 sheet for the guide, reputation star, gear, shopping basket, queue, map, gift, guidance arrow and barcode scanner. The external source has SHA-256 `cc5c0d64784a1644422cdebb507b700e59ed36ad7cd4da4d37bd0747615b1f74`. The game uses the checked-in [nine-cell atlas](../assets/premium/hud/symbols.png). No external service is needed to play or export.

`tools/hud_pack.gd` packs button strips and the eight occasional event sprites from existing project sources. Optionally provide the original sheet after `--` to rebuild the symbols. `tools/pack_cast.gd -- --accessories` rebuilds the six decor cells. These derived images retain the provenance of the originals. No reference screenshot is used as an interface texture.

# Menu illustrations and type · v0.4.15-beta

The staff break room, workshop, market and prize chest were generated for this project with OpenAI image generation in one 1,254 × 1,254 source sheet. `tools/counter_import.gd` packs the four strips with a text-safe fade and rounded alpha corners. The four independent 820 × 200 WebP files in `assets/premium/counter/` have alpha ranges 0–255 and total 651,648 bytes. The external source is optional for repacking. Gameplay and export use the committed strips. Portraits, equipment, products and dock illustrations retain their earlier provenance.

[Nunito](https://github.com/google/fonts/tree/main/ofl/nunito) is bundled unmodified as `assets/fonts/Nunito.ttf` under the [SIL Open Font License 1.1](../assets/fonts/OFL.txt). Copyright 2014 The Nunito Project Authors. SHA-256 `bb55a5ca5c2042335b3991af27c4d0705d0ef41cac6164ac737fd8f2a1e85207`. The runtime picks two weights. The font data and OFL text were verified in the APK.

# Promenade and navigation illustrations · v0.4.13-beta

The nine transparent WebP illustrations in `assets/premium/district/` were created for Market Rush with OpenAI image generation. A single 1,254 × 1,254 sheet supplied the shop, team, upgrade, mission and coin motifs and the bicycle, terrace, cherry tree and flower box. `tools/district_import.gd` accepts the external sheet through `MR_DISTRICT_SOURCE`. It removes the faint background matte, repairs edge colors and caps the longest edge at 192 or 248 pixels. The nine runtime files total 710,570 bytes. The sheet is unnecessary for building or playing.

Google Play listing art informed the readability review only. No images, logos, sounds or code from those games are included. The cash register, departmental displays, characters, products, facade and music retain their earlier provenance.

# Interior artwork · v0.4.12-beta

The owner supplied Market Rush v8 as a style reference. The ZIP, concept and its twelve unisolated crops remain outside the runtime and the repository. Eleven new transparent fixture and light assets in `assets/premium/interior/` were created for this game using OpenAI image generation, then cut, cleaned and sized for the projected game view. The empty cabinets have no brand names or embedded product lists. Merchandise, floors, barriers and the basket retain their previous project provenance. Do not redistribute the supplied reference pack. [Dimensions, coverage and gaps](ASSET_VALIDATION.md)

# Customer artwork · v0.4.8-beta

## Management pack v7 and equipment illustrations

The owner supplied the concept, four staff portraits, button and panel textures, and source icon artwork for integration. The production folder is `assets/premium/management/`. The team cleaned the crops and produced surface variants and a slider thumb. Eight original equipment illustrations were generated for this project and cleaned for transparency. Keep the owner-supplied provenance with the package and verify commercial rights before publication.

## Owner-supplied environment pack v6 and delivery truck

The owner supplied the concept and 12 prototype cutouts for Market Rush. The archive contains no separate license grant for redistribution as a standalone asset pack. The runtime uses selected remasked and rectified derivatives, original modular elevations and existing project props. The citrus truck was created for this project with OpenAI image generation. The brief specified a compact cream and green delivery vehicle, an original orange-fruit emblem, high-angle cartoon perspective and a transparent background. Its runtime master is preserved in the shared atlas. [Source validation and reproducible import](ASSET_VALIDATION.md)

## Owner-supplied UI pack v5

The interface component PNGs were supplied in Market_Rush_Asset_Pack_v5.0.zip for this project. The README describes original vector approximations. The project uses the supplied images under assets/premium/ui. No additional source-art license was included in the archive.

The owner supplied Market Rush Asset Pack v4.0. Its README identifies the ten original customer designs as AI-generated and the walk cycles as procedural. Runtime files are derived from the supplied frames. A separate commercial license statement was not included in the archive. [Manifest and derivative details](ASSET_VALIDATION.md)

# Character integration · v0.4.7-beta

The project owner supplied Market Rush Asset Pack v3.0 for character integration. Its manifest describes the artwork as extracted and normalized from an AI-generated sheet. Runtime atlases use selected source frames with alpha cleanup. The six roster entries retain the pack's original character designs. The archive includes no separate publisher license or third-party attribution. [Source checks and per-clip decisions](ASSET_VALIDATION.md)

# Five-department additions

The produce deck, freezer well and entrance lamp derive from the previously supplied environment pack. The soft light mask is generated artwork. The opening postcard image is a capture of the running game using those same sources. [File inventory and provenance](ASSET_VALIDATION.md)

# Additional supplied assets · v0.4.5-beta

The user supplied Market Rush Asset Pack v1.0 and the RGBA file named *Renkli Market Ürünleri Sprite Sheet.png* for project integration. The preview uses the supplied art, extracted product cutouts and documented derivatives. The bakery combines the empty rack and the original illustrated crest. The dairy cabinet reuses its own metal and lip textures. Window fronts, coping and the four rectified ground faces sample the supplied architecture.

The per-file record identifies the source component or crop, final dimensions and SHA-256. The source material did not include separate authorship or commercial licensing terms. Its provenance is recorded as user-supplied. The project’s older art and audio entries follow below. [Source manifest](premium_sources.json) · [Validation](ASSET_VALIDATION.md)

# Asset provenance

All new illustrations were commissioned for this project with the integrated OpenAI image generation tool. The ten supplied reference images informed the art direction. Reference pixels, characters, packaging, logos and lettering are absent from the runtime asset set. The game makes no image-generation requests during play.

| Artwork | Source and production |
| --- | --- |
| Storefront, mascot and lettering | Separate original painted illustrations. The storefront supplies the menu background. The transparent wordmark, compact mascot, monochrome lettering and horizontal lockup share the cap, leaf and scarf motif. |
| Five interiors | One dedicated opening room and four separately framed expansion rooms. Each plate was resized to the playable 680 × 740 footprint. Garden, Luxury and Neon have baked material colors and printed floor inlays. |
| Cast and animation | One 16-character sheet, one eight-outfit sheet and an eight-pose keeper sheet. Normalization preserves a common foot baseline. A connected background mask removed the pale matte from the action sheet. Four stride phases are baked for each of 28 silhouettes. |
| Product packaging | Eleven grocery categories and one basket. The same atlas regions are used for stock, carrying, the office and storytelling. |
| Fixtures and props | Twelve retail fixtures and twelve decorative objects were painted in two sheets. Stock overlays belong to the inventory system. Ornaments stay outside the walkable center. |
| Stamps and UI | Sixteen illustrated pins, one per achievement family. Metal edges, labels and progress bars distinguish the three tiers. The awning and preferences icon are editable SVGs made in this project. |
| Music and cues | The original 20-second, eight-bar score and short effects are synthesized from the notes, envelopes, percussion and fixed noise seed in `tools/compose_audio.py`. FFmpeg encodes mono Vorbis. There are no sampled recordings or downloaded music loops. |
| Promotional work | Feature graphic, icons, posters and logo variants use these same original illustrations. Gameplay captures come from Godot or the Android emulator. Marketing captions use the Windows system font while rasterizing. No font binary ships with the project. |

The WebP sheets and AtlasTexture region files in `assets/art` are the replaceable production masters. The room and gait scripts regenerate derived artwork from these checked-in assets. The atlas packer can ingest a replacement full-resolution transparent source sheet. Brand variants and store art live in `assets/brand` and `marketing`. The original single-product and character SVGs from earlier milestones remain in source history and the authoring tree.

Runtime uses installed system fonts and Godot's bundled fallback. Godot's own licenses continue to apply to the engine. The APK uses the local Android debug toolchain. Signing materials and third-party reference files are excluded from Git.
