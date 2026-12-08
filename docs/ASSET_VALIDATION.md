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
