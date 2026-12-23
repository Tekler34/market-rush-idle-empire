# Market Rush: Idle Empire

## v0.4.29-beta · From shelf to scanner

Nine [Blender models](tools/blender_fittings.py) supply the active racks, cooling cases and registers. Watch the real inventory cross the belt and scanner in the [gameplay clip](docs/visual/fittings-0429/shift.mp4).

[Visual comparison](docs/visual/fittings-0429/compare.png) · [Emulator](docs/visual/fittings-0429/android-sale.png) · [Tests](docs/QA.md) · [Memory measurements](docs/MEMORY_OPTIMIZATION.md)

## v0.4.28-beta · The corner market

Look for the apple cart above the striped awning, walk to the sliding doors, and check the loading shutter during Surprise Delivery. The same wood and green trim continues around the inside windows and receiving stations. Each new department moves the border out to its exposed walls.

[Before and after](docs/VISUAL_QA.md) · [Android threshold](docs/visual/architecture-0428/android-passage.png) · [Blender source](tools/blender_architecture.py) · [Test results](docs/metrics/architecture-0428/release-tests.csv)

## v0.4.27-beta · Faces at the checkout

Watch the regular smile, the bargain hunter wink and the millionaire leave in sunglasses. Each shopper uses a different Blender-rendered expression and movement rhythm. The phone draws the existing 2D scene with one shared sheet.

[Checkout reel](docs/visual/blender-0427/checkout.mp4) · [All ten](docs/visual/blender-0427/cast.png) · [Rebuild the models](docs/ASSET_LICENSES.md) · [Tests](docs/metrics/blender-0427/release-tests.csv)

## v0.4.26-beta · Orders stay within reach

After the first sale, tap the short goal to see the full objective and reward. The gold row opens Missions. A gift shows how many rewards are waiting. When a notification arrives during an order, you can still tap the order to walk to the right station. Tap the purple timer for event instructions.

[Before and after](docs/VISUAL_QA.md) · [Tall screen](docs/visual/hud-0426/tall.webp) · [Validation](docs/QA.md)

## v0.4.25-beta · Window light and illuminated cabinets

Watch daylight fall through the outer windows, then look for the bakery's amber glow and blue reflections around the milk cooler. Moving the fixtures moves their lighting. Reduced motion keeps each shadow in place.

[Eight-second clock preview](docs/visual/light-0425/day.mp4) · [Morning and night comparisons](docs/VISUAL_QA.md) · [Test runs](docs/metrics/light-0425/release-tests.csv) · [Android startup findings](docs/QA.md)

## v0.4.24-beta · Department finishes

Look for the citrus slice over juice, the wave pattern under drinks and the yellow stripes at receiving. Moving a fixture in the planner moves its finish too. The numbers still report live stock.

[Compare the opening shop](docs/VISUAL_QA.md) · [All five departments](docs/visual/bays-0424/) · [Test results](docs/metrics/bays-0424/release-tests.csv) · [Memory and frame times](docs/MEMORY_OPTIMIZATION.md)

## v0.4.23-beta · From receiving to checkout

The red hand basket follows the carrier. Watch a stocker unload a batch, then watch the same products move over the scanner. The belt follows the register's service clock and stops when unattended. Reduced motion keeps the goods in place.

[Eight seconds of gameplay](docs/visual/parcels-0423/transfer.mp4) · [Before and after](docs/VISUAL_QA.md) · [Test runs](docs/metrics/parcels-0423/release-tests.csv) · [Memory measurements](docs/MEMORY_OPTIMIZATION.md)

## v0.4.22-beta · Watch the shop crew at work

The owner and team now take steps in time with their movement. Watch for the shelf reach, scanner sweep and a small nod when the receipt clears. These poses reuse the existing illustrations. Reduced motion keeps the poses still.

[Gameplay video](docs/visual/motion-0422/crew.mp4) · [Android checkout](docs/visual/motion-0422/android-play.webp) · [Tests](docs/QA.md) · [Memory profile](docs/MEMORY_OPTIMIZATION.md)

The next animation pass addresses the visible gap between hand and carried stack.

## v0.4.21-beta · Meet the regulars

Tap the service stars or open **Missions → Records** (**Görevler → İstatistik**). Customers join the neighborhood board after a second paid visit. See what they bought, how often they returned and how service and loyalty contribute to the neighborhood score. Repeated visits add up to 20 lasting points. Existing prices, rewards, arrival rates and the five store limits stay the same.

[Android screenshots](docs/VISUAL_QA.md) · [Tests and reproduction](docs/QA.md) · [Low-memory measurements](docs/MEMORY_OPTIMIZATION.md) · [Save compatibility](docs/ARCHITECTURE.md)

![The neighborhood board with three returning shoppers](docs/visual/neighborhood-0421/regulars.webp)

Existing schema 4 saves start with an empty local history. No accounts or network access are required. To run the new checks in Godot 4.5.1, use the headless suites `tests/visit_book.gd`, `tests/regulars.gd` and `tests/neighborhood.gd` and run `tests/neighborhood_ui.gd` with Compatibility rendering. See the QA notes for graphics, capture and stress commands.

## v0.4.20-beta · Arrange your store

[Android walkthrough](docs/visual/layout-0420/android.mp4) · [Visual review](docs/VISUAL_QA.md) · [Memory results](docs/MEMORY_OPTIMIZATION.md)

![A shelf move, a blocked placement and the reopened store](docs/visual/layout-0420/layout.webp)

Open **Market → Layout** or **Market → Yerleşim**. Drag a shelf, receiving station or checkout within its department. You can also select it and tap a destination. Use the arrows for other purchased departments. Undo steps back, Default resets the displayed department and Save applies the entire plan for free. A red cross and a localized message explain rejected placements.

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/layout.gd` after import alongside the previous 22 suites. Set `MARKET_CAPTURE_DIR` to a temporary directory to run `tools/layout_capture.gd` with the same flags. The capture uses an isolated store.

## v0.4.19-beta · Special orders and daily reports

[Android gameplay](docs/visual/orders-0419/android.mp4) · [Screens and controls](docs/VISUAL_QA.md) · [Memory measurements](docs/MEMORY_OPTIMIZATION.md)

![An order on the floor, the sale streak and the daily report](docs/visual/orders-0419/shift.webp)

After the tutorial sale, look for a star on a customer's bubble. Tap the order strip to walk to the next station. Keep checkouts within 12 seconds to build a streak. Tap the clock or open Missions → Records → Daily report. The shop day closes at 06:00. All totals come from actual receipts.

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/orders.gd` after import alongside the 21 earlier suites. For screenshots set `MARKET_CAPTURE_DIR` to a temporary directory and run `tools/order_capture.gd` with the same flags.

## v0.4.18-beta · Day and night in the neighborhood

[Android game recording](docs/visual/street-0418/android.mp4) · [Lighting review](docs/VISUAL_QA.md) · [Memory results](docs/MEMORY_OPTIMIZATION.md)

![Daylight, sunset and night in the running store](docs/visual/street-0418/cycle.webp)

Zoom out to see passing cars and pedestrians. Four minutes of shop time take you from one sunrise to the next. The lights follow the clock without altering prices. Reduced motion removes passing traffic. After import, run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/night.gd` alongside the twenty earlier scripts.

## v0.4.17-beta · A livelier checkout

[Android gameplay](docs/visual/live-0417/android.mp4) · [Before and after](docs/visual/live-0417/compare.webp) · [Android and GPU measurements](docs/MEMORY_OPTIMIZATION.md) · [QA notes](docs/VISUAL_QA.md)

Customers show what they are looking for and how the visit went. Tap the stock hint above the bottom controls to walk to the suggested crates or shelf. It accounts for reservations and incoming employee loads. Each completed payment produces a receipt and a coin trail. Reduced motion keeps the amount visible in place.

![Requests, carrying milk and selling it on Android](docs/visual/live-0417/sale.webp)

After import, run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/live_floor.gd` alongside the nineteen earlier suites below.

## v0.4.16-beta · On the shop floor

[Before and after](docs/visual/hud-0416/compare-opening.webp) · [Five departments](docs/visual/hud-0416/compare-expanded.webp) · [Android gameplay](docs/visual/hud-0416/android.mp4) · [Memory measurements](docs/MEMORY_OPTIMIZATION.md)

The guide highlights the next station. Tap the green action to walk to receiving, restock or serve the next buyer. Nearby counters show real stock. Tap Map for department shortcuts, Follow to return, and the gift for unclaimed rewards.

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/play_hud.gd` alongside the eighteen earlier suites after importing the project. See [test and Android results](docs/PROGRESS.md).

## v0.4.15-beta · In-game menus

[Team comparison](docs/visual/menus-0415/compare-hiring.webp) · [Upgrade comparison](docs/visual/menus-0415/compare-upgrade.webp) · [Mission comparison](docs/visual/menus-0415/compare-missions.webp) · [Android walkthrough](docs/visual/menus-0415/android.mp4)

Tap a colored button to open the shop, team, equipment or journal. Tap it again to return to the floor. Compare two employees or two upgrades side by side. The gift by the objective takes you to available rewards. Mission shortcuts open the relevant department without purchasing anything. [Visual review and measurements](docs/VISUAL_QA.md) · [UI guide](docs/UI_DESIGN_SYSTEM.md)

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/counter.gd` alongside the previous seventeen suites.

## v0.4.14-beta · Lower memory use

The local Android preview uses the Godot 4.5.1 release runtime with the same local beta signature. The full-resolution game retains the existing visual presets, mechanics, population caps and schema-4 saves. Lossless character packing, deferred store setup, on-demand event art and direct viewport use for postcards reduce the working set. [Memory comparison and build procedure](docs/MEMORY_OPTIMIZATION.md) · [Pixel checks](docs/ASSET_VALIDATION.md) · [Gameplay evidence](docs/VISUAL_QA.md)

Run `godot --headless --fixed-fps 60 --script res://tests/memory.gd` alongside the other suites. For a development build use the normal Android preset. Its debug engine has higher memory use than the local preview.

## v0.4.13-beta · Walk to a fixture

Tap a crate, shelf or checkout to walk to its work spot. Tap the green action beside the queue for the suggested next stop. A drag or movement key takes over immediately. The first sale can be made by collecting bread, stocking its rack and serving the first customer. Each department has 26% more floor area. Visit the terrace in overview, check the team's live duties and see the lights turn on during the night discount.

[Android gameplay](docs/visual/promenade-0413/android.mp4) · [Before and after](docs/visual/promenade-0413/compare-opening.webp) · [Gallery](docs/VISUAL_QA.md) · [Floor plan](docs/MAP_EXPANSION_ARCHITECTURE.md) · [QA and local build](docs/PROGRESS.md)

Add `godot --headless --fixed-fps 60 --script res://tests/promenade.gd` to the earlier suites. This preview preserves schema 4. Android debug distribution is local pending review.

## v0.4.12-beta · Store interior

The bakery, cold cases, produce stands, grocery displays, receiving racks and checkouts now use modular artwork with real per-slot stock. The five-stage market retains the existing customers, economy, management screens and schema-4 saves. Android debug delivery is local. Owner review is pending. The previous Android low-memory risk remains open.

[Before and after](docs/visual/interior-0412/compare-opening.webp) · [Android gameplay](docs/visual/interior-0412/android.mp4) · [Full gallery](docs/VISUAL_QA.md) · [Memory measurements](docs/MEMORY_OPTIMIZATION.md) · [Build and QA](docs/PROGRESS.md)

Run `godot --headless --fixed-fps 60 --script res://tests/interior.gd` alongside the earlier suites. See the [interior system](docs/INTERIOR_DESIGN_SYSTEM.md) for the capture procedure.

## v0.4.11-beta · Management screens

The team, training, equipment, expansion, licenses, journal, settings, cosmetics and return receipt use an illustrated management sheet. The build is available locally for owner review. See the [bilingual capture gallery and device findings](docs/VISUAL_QA.md). Run the additional regression suite with `godot --headless --fixed-fps 60 --script res://tests/management_ui.gd`.

## v0.4.10-beta · Supermarket and forecourt

The main entrance now belongs to the building. Customers use its sliding glass doors to reach every department. New purchases rebuild the street frontage, receiving court and paths around the purchased floor. The local Android preview is ready for owner review. [Gameplay video](docs/visual/environment-0410/gameplay.mp4) · [Environment gallery and device results](docs/VISUAL_QA.md) · [Architecture](docs/ENVIRONMENT_ARCHITECTURE.md)

## v0.4.9-beta · Full-screen market

The playable market fills the portrait display. Four illustrated controls open the market, team, upgrades and missions. Tap the map to see each purchased department, then choose a department number to visit it. Pinch the floor or use the zoom controls for local detail.

[Opening comparison](docs/visual/ui-map-049/compare-stage-1.webp) · [Five-department comparison](docs/visual/ui-map-049/compare-overview.webp) · [Gameplay video](docs/visual/ui-map-049/gameplay.mp4) · [QA and Android delivery](docs/PROGRESS.md)

Run the additional layout regression with `godot --headless --fixed-fps 60 --script res://tests/ui_map.gd`. The established-store benchmark runs with `godot --headless --fixed-fps 60 --script res://tools/route_benchmark.gd`.

**v0.4.8-beta** introduces eight illustrated headings for all ten existing customers. [Customer comparison and checkout video](docs/VISUAL_QA.md)

**v0.4.7-beta** adds the v3 keeper, four staff uniforms and the event robot to the playable shop. [Character comparison and gameplay recording](docs/VISUAL_QA.md)

The supermarket extends the premium supermarket across five connected departments. Walk between the bakery, farm stands, beverages and electronics or open the numbered overview to visit an owned wing. All eleven product displays follow the actual stock. [Five-stage gameplay gallery](docs/PREMIUM_ASSET_INTEGRATION.md) · [Android verification and performance](docs/VISUAL_QA.md)

![Market Rush · Idle Empire](marketing/feature-graphic.png)

**v0.4.0-beta** brings five painted store interiors, illustrated shoppers and employees, eight outfits, four interior themes, a new storefront menu and an original score. Earn achievement stamps to unlock studio choices. Settings provide master, music and effects volume, vibration, reduced motion and three visual quality presets.

[Before and after](marketing/before-after.jpg) · [Android gameplay](marketing/screens/android-automation.webp) · [Visual QA](docs/VISUAL_QA.md) · [Beta test results](docs/PROGRESS.md)

An offline portrait supermarket game built with Godot 4.5.1 and typed GDScript. Open project.godot and press F5. Choose Open the market to begin with 250 coins. Continue restores the most recent local shift and presents any pending overnight receipt.

Drag on the floor or use WASD or arrow keys. Pick up bread at receiving, deliver it to the bakery shelf and stand at the checkout. Tap the green task banner to open missions, stamps, records and postcards. The office also has a Journal tab. Use the four bottom tabs to visit a department, manage the team, buy upgrades or open the journal. The gear opens settings and the Market studio. Staff continue working while the office is open.

The cashier and shelf stocker can run the shop together. The warehouse worker prepays small deliveries and the manager's rounds temporarily speed up work. Each new wing includes a department, its own register and room for two more shoppers. All eleven products become available across five stages. Investment purchases keep 16 coins available for supplies.

[Hiring in Turkish](docs/m2-team-tr.png) · [Equipment in English](docs/m2-upgrades-en.png) · [Expanded shop on Android](docs/m2-east-wing.png)

## The shift journal

Collect coins from 20 missions and earn 48 bronze, silver and gold stamps. Daily lists follow the local calendar. Sound, vibration and optional tutorial guidance can be changed in the office. Ten shopper personalities use the register and ten timed events run during shifts. Walk up to the escaped chicken, power switch or delivery parcel to interact.

A cashier and stocker can sell available goods while you are away for up to eight hours. A warehouse worker can buy replacements using the store's working capital. The welcome-back slip shows the money available to collect. Postcards render locally at 1080 × 1920. On Android 10+ you can share from the preview. Desktop exports save to Pictures/Market Rush. The fallback displays the saved path.

[First receipt](docs/m3-first-sale.png) · [Missions](docs/m3-missions.png) · [Stamps](docs/m3-stamps.png) · [Chicken event](docs/m3-chicken.png) · [Welcome back](docs/m3-welcome.png) · [Postcard](docs/m3-postcard.png)

## Run the checks

Run these commands inside the project directory. The playable tests use an isolated session or temporary save slots. On Windows use the Godot console executable.

```sh
godot --headless --import
godot --headless --script res://tests/run.gd
godot --headless --fixed-fps 60 --script res://tests/shift.gd
godot --headless --fixed-fps 60 --script res://tests/management.gd
godot --headless --fixed-fps 60 --script res://tests/retention.gd
godot --headless --fixed-fps 60 --script res://tests/visits.gd
godot --headless --fixed-fps 60 --script res://tests/polish.gd
godot --headless --fixed-fps 60 --script res://tests/preview.gd
godot --headless --fixed-fps 60 --script res://tests/departments.gd
godot --headless --fixed-fps 60 --script res://tests/characters.gd
godot --headless --fixed-fps 60 --script res://tests/customers.gd
godot --rendering-method gl_compatibility --script res://tests/render.gd
godot --headless --fixed-fps 60 --script res://tools/simulate.gd -- --seed=17 --pace=1.0 --seconds=1500 --rewards
```

## Android debug build

The local five-department debug APK is `build/market-rush-v0.4.8-beta.apk`, version 0.4.8 (8), for arm64-v8a and x86_64. Install the matching Godot export templates, configure the SDK, JDK and local debug keystore in Godot, then create the build directory and run the following command.

```sh
godot --headless --export-debug Android build/market-rush-v0.4.8-beta.apk
```

Builds and signing material stay outside Git. See [progress](docs/PROGRESS.md) for observed results, [architecture](docs/ARCHITECTURE.md) for the save format, [QA](docs/QA.md) for device procedures and [roadmap](docs/ROADMAP.md) for the next milestone.
