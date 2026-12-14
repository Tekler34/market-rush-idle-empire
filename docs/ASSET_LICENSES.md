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
