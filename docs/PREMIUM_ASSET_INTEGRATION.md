# Five connected departments · v0.4.6-beta

## v5 controls and full-screen game

The owner-supplied v5 art lives under assets/premium/ui. Godot Button, Panel and ProgressBar controls use the imported state textures. FloorStick samples separate base and knob textures. Game-world artwork and characters use the v1–v4 registries. Reported prices, event timers and rewards come from the live store. [Source inspection](ASSET_VALIDATION.md) · [Playable evidence](visual/ui-map-049/after/)

From Play or Continue, walk across each purchased boundary or tap the map, then the number of an open department. Drag to walk in the view direction and pinch the floor to adjust local zoom. The overview fits the whole property. Tapping a department visits it through the existing store navigation. Follow mode keeps individual shoppers and product units readable.

![Five stages in purchase order](visual/expansion-046/five-stages.jpg)

| Store after purchase | Department added | Gameplay capture, 1080 × 1920 |
| --- | --- | --- |
| Neighborhood Grocery | Bakery and dairy, first receiving station and staffed till | [Opening shop](visual/expansion-046/stage-1.png) |
| Mini Market | Farm stand with fruit and eggs | [Farm department](visual/expansion-046/stage-2.png) |
| Supermarket | Vegetables, bottled water and chocolate | [Grocery aisles](visual/expansion-046/stage-3.png) |
| Hypermarket | Juice and coffee, fourth checkout | [Beverage department](visual/expansion-046/stage-4.png) |
| Market Empire | Frozen food and electronics, fifth checkout | [Final department](visual/expansion-046/stage-5.png) |

[Stocked shelves](visual/expansion-046/stocked.png) · [Busy shop](visual/expansion-046/busy.png) · [Checkout concourse](visual/expansion-046/checkouts.png) · [Staff at work](visual/expansion-046/automation.png) · [Black Friday](visual/expansion-046/black-friday.png) · [Empire overview](visual/expansion-046/overview.png)

## Layout and inventory

ShopRules owns walkable coordinates, queue heads and queue spots. PremiumRoom projects those coordinates into a shared 2D basis for all five rooms. Ground anchors determine depth, station placement and sorting. The two final registers share a concourse with queues approaching from opposite directions. The opening shop has a delivery strip, paved entrance, working register and two sellable displays. Each purchased wing adds architecture, equipment, signs and checkout space. Product licenses still determine which stations can sell.

Each active fixture uses a bare cabinet and one facing per unit recorded by the ledger. Reserving holds the item on its shelf until collection. A transfer from a stocker or keeper adds a facing at the receiving end. Produce stands and freezer wells use empty derivatives of the supplied art. The carried stack, carton and HUD use the same product ID. The before-and-after postcard pairs an opening-store capture with the current shop viewport.

## Installing the next character pack

1. Import uniformly scaled, transparent directional frames. Create a Godot SpriteFrames resource with an `idle_front` or `idle` base. Name additional clips with the action and direction, e.g. `walk_left`, `carry_back`, `work_front` or `scan_right`. Expressive clips use their reaction name.
2. Create a MarketCharacterLook resource with the frames, the normalized foot pivot (default 0.5, 0.94) and the original frame height (default 224). Use the same ground contact across frames.
3. Add the look to the `packs` dictionary in [cast.tres](../resources/characters/cast.tres), using the existing roster key such as `people/cashier`, `people/vip` or `outfits/classic`. The roster covers the keeper, four employee roles, ten personalities, robot and eight outfits. The current illustrated cast serves entries without a replacement.
4. Run `tests/departments.gd` and inspect the new frames in both travel directions, at checkout, while carrying, and with reduced motion. Clip lookup tries the exact action/direction, action, broader work or walk family, then idle. Sharing, save IDs, navigation and collisions use the existing gameplay identities.

The gallery uses real rendered scenes with staged progression and stock. For a repeatable desktop capture set `MARKET_CAPTURE_DIR` to a writable folder and run the Godot editor binary with `--position 0,0 --script res://tools/department_capture.gd` on a display that supports the portrait window. Pass `-- --opening-art` to also export the opening postcard crop. [Validation and limitations](VISUAL_QA.md)

## Historical first-store approval



# First supermarket visual preview · v0.4.5-beta

The approval scene is the ordinary neighborhood shop reached through Play or Continue. The opening floor uses the supplied architecture, bakery, dairy, pallets, register, produce stand, freezer and entrance. A second wing can still open through the office. The physical opening between the two art styles makes it possible to review the transition before commissioning later floors.

## Inspect the build

Walk to the bread pallet, wait for four loaves, take them to the bakery and meet a shopper at the register. The small number on the rack is its ledger count. Reserving a loaf leaves it on display. Collection removes exactly one facing. The register transfers the ticket amount once. Pick up milk to compare the carton in the keeper's hands, the cabinet bottles, the boxed delivery and the HUD icon.

| Gameplay state | 720 × 1280 | 1080 × 1920 |
| --- | --- | --- |
| Opening | [Open](visual/preview-045/720/01-opening.png) | [Open](visual/preview-045/1080/01-opening.png) |
| Empty racks | [Open](visual/preview-045/720/02-empty.png) | [Open](visual/preview-045/1080/02-empty.png) |
| Partially stocked bakery | [Open](visual/preview-045/720/03-partial.png) | [Open](visual/preview-045/1080/03-partial.png) |
| Full displays | [Open](visual/preview-045/720/04-full.png) | [Open](visual/preview-045/1080/04-full.png) |
| Four loaves in transit | [Open](visual/preview-045/720/05-carry.png) | [Open](visual/preview-045/1080/05-carry.png) |
| Customer browsing | [Open](visual/preview-045/720/06-shopping.png) | [Open](visual/preview-045/1080/06-shopping.png) |
| Paid receipt | [Open](visual/preview-045/720/07-checkout.png) | [Open](visual/preview-045/1080/07-checkout.png) |
| East wing opened | [Open](visual/preview-045/720/08-expansion.png) | [Open](visual/preview-045/1080/08-expansion.png) |

The capture driver fixes the seed and places the keeper at interaction points in a disposable session. For the full-rack image it fills both displays through receiving and restock transactions. Expansion uses test funds and XP. The Android images record touch-controlled play and a separate staffed test store. [Opening comparison](visual/preview-045/01-opening-comparison.jpg) · [Full-rack comparison](visual/preview-045/04-full-comparison.jpg) · [Android checkout](visual/preview-045/android/checkout.png) · [Android staffed store](visual/preview-045/android/automation.png)

## Rendering and inventory

- `PremiumRoom` projects the existing navigation plane with two screen-space basis vectors. The camera eases its focus with the keeper and blends toward the established camera in the next wing. Reduced motion removes tracking lag. The joystick transforms screen directions back into world directions. Development keyboard controls use the established map axes.
- The physics bodies, path grid and interaction points use the original store coordinates. Each fixture keeps its ground footprint. Billboard art stands upright on that footprint, and its projected foot height determines occlusion. Floor surfaces repeat from the supplied tile tops. The wall front and coping share vertices with adjacent segments.
- `StockDisplay` creates individual product slots when shelf capacity changes. Bread uses the empty rack and a crest cropped from the supplied bakery. The refrigerator keeps its original housing with a cleaned compartment. Eight initial slots can grow to 24. Product counts come from `StoreLedger`. The display animates newly visible items and respects reduced motion.
- The five catalog art paths per product cover facings, cargo, HUD and license icons, cartons and receiving trays. Product-specific missions, journal rows, selected upgrade cards and delivery notifications reuse these textures. The pre-stocked freezer and produce stand at the back are scenery. The two active departments in the opening store are bakery and dairy.
- Product prices, purchase gates and serialized gameplay fields use v0.4.0 rules and save schema 4. The Android build uses package `org.marketrush.idleempire`, version name 0.4.5, version code 5, arm64-v8a and x86_64.

## Reproduce the checks

Use Godot 4.5.1 stable. Run the seven suites in the README, followed by `godot --headless --fixed-fps 60 -s res://tests/preview.gd`. Two untouched v0.4.0 Android save slots from a disposable shift under `tests/fixtures/beta-040/` cover legacy restoration. The preview test also validates the source files through the desktop checkout.

For screenshots, set `MARKET_CAPTURE_DIR` to an output directory and run `godot --fixed-fps 60 -s res://tools/preview_capture.gd`. Repeat in a second directory with `-- --large`. Build the local APK with `godot --headless --export-debug Android build/market-rush-v0.4.5-visual-preview.apk`. The visual approval decision covers the first floor, store readability and the physical seam in the expansion preview. [Asset checks](ASSET_VALIDATION.md) · [QA results](VISUAL_QA.md)
