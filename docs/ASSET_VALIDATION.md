# Returning customer portraits · v0.4.21-beta

Run `godot --headless --script res://tools/pack_neighbors.gd` after importing the character assets, then reimport. The tool copies ten 86-pixel-high crops into 112 × 88 cells, including transparent guards around the artwork. The 560 × 176 RGBA atlas requires 394,240 uncompressed pixel bytes. The source is each existing customer's front idle frame referenced by `cast.tres`. The journal requests this atlas only when a regular appears on the open page. It never has to load a walking sheet to display a portrait.

The first packing trial allowed 94 pixels for the widest portrait, cropping accessories at the sides. The final tool centers each full-width pose and rejects a source wider than 110 pixels. Visual review checked all ten portraits and the in-game rows. The UI suite checks distinct regions, filtering, deferred loading and release on close.

# Lossless runtime art · v0.4.14-beta

The original six staff, owner and assistant sheets and ten customer sheets are still present in Git. The Android and iOS presets exclude those source sheets. The existing SpriteFrames now address separate lossless PNGs under `assets/premium/packed/`. Each AtlasTexture retains a two-pixel transparent guard where available and restores the original canvas with its margin. The normalized pivot, source height, timing, animation names, pixel scale and filtering are unchanged.

Run `godot --script res://tools/pack_cast.gd` in a graphical editor build, then `godot --headless --import`. The tool reuses the recorded source rectangle on subsequent passes. It also generates a six-cell decoration atlas and seven walking strips from the original cosmetic rows. Only the active cosmetic strip needs to be resident.

`tests/memory.gd` reconstructed every unique pose on its original canvas. All 373 source frames matched at every visible RGBA pixel, including fractional alpha edges. All seven additional stride strips and all six decorative cells matched. Total character atlas area dropped from 9,175,040 to 4,901,887 texels (46.6%). The figure describes stored texture area. Android process memory was measured separately. [Device measurements and limitations](MEMORY_OPTIMIZATION.md)

# Interior reference pack v8 · v0.4.12-beta

Inspected the manifest, README, integration notes and 1,199 × 1,312 reference at source resolution. ZIP SHA-256 `5ee7acab881c8eedb4fae2ebeb6c8a666c171a80ae182c8719cea4a0bf08fe4a`. The manifest declares a concept reference pack. All twelve crops are rectangular, with baked pixels outside the intended fixture, stock or adjacent scene detail. Rejected all twelve for runtime use, including both gondolas, both checkouts, bakery, dairy, beverages, freezer, produce, pendant, receiving and floor. The full reference never appears in the playable scene.

## Production replacements

The first nine elements came from a newly generated grid of isolated art. The glazed bakery counter and open receiving rack were produced separately. The individual WebPs have alpha spanning 0–255, no baked captions and a maximum dimension of 300 px. Godot uses alpha-border repair, lossless texture import and no mipmap chain. The files total 315,474 bytes, or 2,995,536 bytes as bare RGBA8 pixels before driver overhead. These are different measures.

| WebP | Width × height | WebP | Width × height |
|---|---:|---|---:|
| bakery | 267 × 300 | vitrine | 300 × 224 |
| cooler | 269 × 300 | freezer | 300 × 232 |
| produce | 288 × 300 | electronics | 300 × 232 |
| gondola | 300 × 259 | endcap | 288 × 300 |
| checkout | 300 × 224 | receiving | 284 × 198 |
| pendant | 76 × 102 | | |

[Runtime art](../assets/premium/interior/) · [Stock and depth rules](INTERIOR_DESIGN_SYSTEM.md) · [In-game review](VISUAL_QA.md)

Review separate high-resolution wall-mounted runs, custom department fascia art, longer bakery baskets and independently layered glass if the owner wants a closer architectural match. Current refrigerated units share one shell, door highlights are painted, and low fixtures share the same ground interaction model. Extra decorative shelves with baked food would misrepresent the live stock.

# Management pack v7 · v0.4.11-beta

Inspected the 941 × 1672 concept, README, integration guide and 17 manifest entries. PNG dimensions matched the manifest. Archive SHA-256 was `2e8e2abde544e71e06e34b56de677f0885794ce21916e57976005e997cdc6187`.

Four 234 × 141 staff portraits were trimmed to remove the baked rank and finished with rounded corners. The small team, training, management and assignment crops had sliced edges or pieces of the original tabs. The runtime uses a cleaned crew medallion and live tab labels. The close and coin artwork were masked. Seven base surfaces supplied the header, sheet, card, price, action and two tabs. Tint variants and rounded edging keep the same corner scale across screen sizes. Eight new equipment illustrations and a separate slider thumb complete the set of 27 runtime PNGs.

The portraits carry limited detail at larger scale. Higher-resolution transparent portrait masters and standalone category badges would support a closer match to the concept. Production art stays separate from interactive text and prices.

# Environment pack v6 · v0.4.10-beta

The supplied attachment SHA-256 was `7312efd49dd0d0c1ea50026a32c1c760f4e5f98b5bfcdd5f96cf97b11804006b`. Reviewed the manifest, README, integration guide, 1,247 × 1,261 concept at native resolution and all 12 PNG cutouts. All declared dimensions matched, ranging from 30 × 81 to 424 × 239. Each had opaque and transparent pixels. Alpha extrema alone did not establish a usable silhouette.

| Source | Decision following inspection |
| --- | --- |
| Sign, glass entry, left and right awnings | The crops include neighboring building and stock pixels. Perspective-rectified the sign and fabric. Built independent window bays and sliding leaves to show the real shop through the glass. |
| Flower box, tree, bollard, bench | Rejected the isolated crops with baked paving, other objects or perspective-specific silhouettes. Used the existing premium props in planted beds, along the footway and by the entrance. |
| Blue and yellow cars | Both package contours truncate parts of the vehicle. Recovered silhouettes from their original concept pixels, feathered the outlines and inspected on a contrasting matte. Only these two parked cars are used. |
| Parking and sidewalk references | Rejected the complete ground patches with baked markings or objects. Sampled clean material, normalized the asphalt tone, and created periodic asphalt and paver tiles. Parking markings and paths follow world coordinates. |
| Loading dock | Built a shutter from an isolated surface sample. The original citrus delivery van was generated specifically for this milestone and has a transparent background. Existing pallet and carton illustrations supply the load. |

The shared 512 × 675 atlas contains elevations, material samples, vehicles and signage. Region gutters limit bleeding. Three opaque ground textures repeat independently. `tools/import_environment_pack.py` reconstructs these from the source ZIP, using the checked-in delivery van atlas region or a supplied RGBA master. The reduced concept thumbnail appears only in the labeled review comparison under docs.

The source lacks continuous orthographic facade elevations, freestanding corner returns, clean animated door artwork, unoccluded vehicle turnarounds and a seamless landscaped verge. The current facade is an assembled interpretation. Original approval of the concept does not establish approval of these runtime materials.

# Customer pack v4 · v0.4.8-beta

## v5 UI pack

The supplied archive contained 44 manifest-listed PNGs. Pillow decoded all 44 as RGBA. All matched their declared dimensions and had both transparent pixels and a visible bounding box. Widths ranged from 80 to 640 pixels. The imported 41 images matched their source bytes. Three decorative files represented gems, energy and a campaign and were excluded.

Reviewed the four button families at normal, pressed and disabled states, the panel margins, progress textures and joystick layers. Inspected actual 1080-pixel captures at phone size. The source README describes the assets as vector approximations. Detailed custom-painted replacements for the simple menu glyphs would be needed for the richer treatment of the earlier illustration references. No separate newly approved v5 concept image was found in the ZIP or the supplied project attachments.

The supplied file was named `Market_Rush_Asset_Pack_v4.zip`. Its manifest identifies version 4.0. SHA-256 is `ac6e4c460364466b31bc3ce9ea88b8bd0701c3a834a874a5fe88bab4ab9e0bfa`. ZIP integrity, both Markdown documents and all 410 PNGs were checked. Each of the 400 individual frames is 256 × 256 RGBA with transparent exterior and opaque interior pixels. Each exactly matched its assigned cell in its 2048 × 1280 sheet. All silhouettes fit inside their cell boundaries.

The eight illustrated directions resolve for all ten existing actors. The importer maps `bargain_hunter → bargain`, `bulk_shopper → bulk` and `mischievous → mischief`; the remaining seven IDs match directly. The 80 static poses were compared side by side. Walking consists of four timed samples per heading produced by tilting and bobbing the illustrated pose. In all 80 cycles samples two and four are identical. They reference the same atlas cell twice to retain their timing. No missing images or unexpected within-heading duplicates were found.

Source shoe boundaries varied by up to several pixels between idle and walking. We aligned the lower opaque silhouette (alpha above 80) at row boundary 240 before filtering to half resolution. All 320 distinct runtime cells have a measured shoe boundary at 120. The 224 reference height and (0.50, 0.94) pivot remain the registration coordinates. The ten 1024 × 512 lossless WebP atlases total 3,708,602 encoded bytes, or 20 MiB of uncompressed RGBA texels before renderer overhead. Original scale is restored during playback. The customer renderer omits the staff renderer's extra vertical bob.

The package README identifies the art as original AI-generated work supplied by the owner. To reproduce the extraction and validation, run `python tools/import_customer_pack.py PATH_TO_V4_ZIP` with Pillow. This reads source files directly from the archive and writes only runtime atlases and Godot resources. [Importer](../tools/import_customer_pack.py) · [All eighty headings on the store floor](visual/customers-048/directions.jpg)

# Character pack v3.0 · v0.4.7-beta

The supplied ZIP contained 147 files. The manifest is named `asset_manifest.json`. Reading the ZIP CRCs, both Markdown files and the full manifest succeeded. All 108 listed 256 × 256 RGBA frames and 36 horizontal sheets decoded. Each frame contained fully opaque and fully transparent pixels. Each premultiplied RGBA frame matched its corresponding sheet region pixel for pixel. Every listed image was present. ZIP SHA-256 is `ffc62967f794abae4a57aee0daf7e0109b94ac6eb2f2239fde442634c5bd929d`.

| Source | Visual finding | Runtime use |
| --- | --- | --- |
| Front idle | Four similarly posed images per role. Small outline and facial differences are visible at high magnification. | Two front frames per character. |
| Walk left and back | Two samples per heading. Small pose differences limit the leg cycle. | Both samples, aligned in the original cells. |
| Walk right | Frame 00 shows the back at an angle. Frame 01 shows the right profile. Alternating them causes the actor to swivel. | Separate rear-right and right headings. Each has one sourced pose. |
| Front carry | Cartons embedded in the player and worker artwork, clipboard on the manager, inconsistent box or missing helmet fill on the robot. | Real inventory uses the existing per-unit product sprites. The manager can use the clipboard for work. |
| Front work | The player holds a tablet. Cashier and stocker contain fixtures. Warehouse samples contain a trolley and cropped parts. Some manager samples include equipment. Robot samples vary from a handheld tool to a counter. | Two player tablet frames, two manager clipboard frames and the first handheld robot pose. Other jobs use the clean actor with a short work gesture at the real fixture. |

There is no native forward walking cycle, complete diagonal set or separate fixture-free scanning and restocking sequence. The matching front idle, nearest illustrated heading and job movement supply the missing transitions. The renderer ties movement direction to the projected floor, aligns the original 256-pixel cells at (0.50, 0.94) with a reference height of 224, and aligns parcel depth with the visible direction. Runtime uses six atlases and 53 selected cells. A small alpha-edge filter removes speckles from source cutouts. The pack derives from a low-resolution sheet, so zooming in reveals soft edges.

To repeat validation and atlas generation, run `python tools/import_character_pack.py <path-to-v3.zip>` with Pillow installed. The generator checks every source frame before writing the runtime resources. No gameplay dependency on Python or the archive is required. [Importer](../tools/import_character_pack.py) · [Character tests](../tests/characters.gd)

# Expanded department assets · v0.4.6-beta

The premium tree contains 124 decoded images totaling 3,529,113 encoded bytes. The 119 existing manifest records remain covered by the previous preview suite. The five additional runtime images were independently decoded and their native dimensions inspected. The four sprite additions have alpha values spanning 0 to 255. [Gallery of integrated assets](PREMIUM_ASSET_INTEGRATION.md)

| Additional asset | Size | Source and use |
| --- | ---: | --- |
| shelves/produce_empty.png | 227 × 188 | Supplied produce stand with an empty sloping deck assembled from the supplied wooden shelf. |
| refrigerators/freezer_empty.png | 166 × 168 | Supplied blue chest with its two wells lined from the empty metal surface of the dairy cabinet. |
| decorations/porch_light.png | 27 × 42 | Alpha-masked facade lamp, mounted at the entrance. |
| floors/penumbra.png | 96 × 96 | Soft reusable alpha mask for contact shadows and lighting. |
| cards/opening.webp | 442 × 481 | RGB crop of the running first wing for the opening half of the comparison postcard. |

[Department artwork script](../tools/department_art.py) reconstructs the two cabinets and entrance lamp. Fixture tests exercise each product's stock count from empty through full, including reservations, collection and restocking. Five-stage route tests cover the physical footprints used by staff and customers. Existing art, audio and localized gameplay data are shared across departments. The separately planned character pack was unavailable for this build. Its loader and animation fallbacks were exercised with a test SpriteFrames resource.

## First-store asset inventory



# Supplied artwork validation · v0.4.5-beta

| Input or output | Result |
| --- | --- |
| Environment v1.0 | Verified all 58 original PNG hashes against the supplied manifest before import. The environment is assembled with individual textures. |
| Product v2.0 | The supplied 1536 × 1024 RGBA sheet provided all eleven categories. Selected connected components in its alpha channel, retained antialiased contours, removed residual low-opacity background and added a three-pixel gutter. The English IDs follow the existing catalog, including `frozen`. |
| Catalog coverage | 11 individual facings, 11 carry sprites, 11 inventory icons, 11 cartons and 11 trays. All 55 resolved through the runtime catalog. |
| Derived fixtures | Produced an empty sign-topped bakery and an empty dairy cabinet from the original rack, crest and refrigerator metal. Their stock lives in separate sprites. Four opaque surface textures sample only the top face of the supplied floor tiles and repeat across adjacent cells. |
| Import and integrity | Godot loaded 119 textures at their recorded dimensions. Independent image decoding found 115 RGBA sprites with transparent exterior pixels and four opaque ground faces. All 119 SHA-256 values matched the file manifest. All 55 product sprites retained their transparent gutter. |
| Size | 3,165,762 encoded PNG bytes. The sum of width × height × four across all imports is 8,174,216 bytes before renderer overhead. The Android process measurement includes much more than these textures. |

The sources have different viewpoints for a loose product, its icon and its boxed delivery. Runtime sizing preserves their proportions. The dairy cabinet is mirrored to face the shopping aisle. Upright illustrated units occupy shelves with angled fronts. Earlier supplied product trays depict multiple pieces, so receiving uses those trays while a sellable shelf unit gets its own silhouette. Product source coordinates and hashes are recorded in the [file manifest](premium_sources.json).

A standalone v2 ZIP and publisher license were not supplied. The sheet provided usable artwork for every requested product role. The existing chibi cast, HUD components and audio remain part of the playable build. At maximum capacity individual products are small, especially on the narrow dairy shelves. The stock caption supplies an exact count. Review these details at phone size before extending this layout. [Full racks](visual/preview-045/1080/04-full.png)

To reproduce the source preparation, run `python tools/import_preview_art.py PATH_TO_V1_FOLDER PATH_TO_V2_PNG` from the repository with Pillow, NumPy and OpenCV. These are authoring dependencies. The Android game loads the imported textures offline.
