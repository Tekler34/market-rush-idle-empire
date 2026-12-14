# QA

## v0.4.20-beta · Layout, routing and cold preferences

Godot 4.5.1 import passed. All 23 suites passed, with 9,227 counted checks and no script errors or warnings in the captured logs. The separate playable shift finished after 247.5 simulated seconds with zero failures, first sale at 11.57 s and ten recovery sales in 65.8 s. The baseline had 8,998 checks across 22 suites. Added 160 layout checks. The paired language table adds 69 checks.

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/layout.gd`. This test uses a unique temporary schema 4 save, both languages, 720 × 1280 and 720 × 1600. It covers old data, rejection of malformed changes, pointer movement, conflict recovery, undo, discard, section reset, a refused write, active reservations, checkout relocation, a real single payment, employee task ownership, graph size, expansion, all five departments, customer limits and restart. The first draft of the harness skipped activating a pooled shopper. The final run verifies the ticket and the remaining scenarios after explicitly starting that visit.

Manual test sequence

1. In airplane mode, open title settings, try the store studio and return. Enter the shop and select Market → Layout.
2. Drag the bakery to a clear tile. Try dropping the milk case on top. Check that milk returns to its last valid spot. Clear the warning, move the checkout, save and sell bread.
3. Open the layout four times, check the retained positions and close. Reset without saving, background the game and resume. Check that the draft is still visible. Discard and relaunch after force-stop. Verify the purchased layout and wallet.
4. On a real low-memory device when authorized, repeat with a fully staffed five-department save. Exercise a power interruption, long sessions, an OS-initiated process kill and return with an offline settlement pending. On iOS check portrait insets and the native suspend/resume path.

See [visual evidence](VISUAL_QA.md) and [measurements](MEMORY_OPTIMIZATION.md).

## v0.4.19-beta checkout and reporting

After the Godot 4.5.1 import, run the 21 earlier scripts and `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/orders.gd`. The new script covers queued customers, denied duplicate payment, discounted prices, automatic checkout, abandoned and substituted orders, streak boundaries, payment across closing time, old schema 4 data, interrupted visits, invalid aggregates, offline separation and 100 simulated days. It opens both languages at two portrait sizes and checks navigation, touch targets, layout, motion and menu teardown.

For a manual run, sell bread once. Follow a star visitor from the request to payment. Let another order time out. Verify the same product sold to a different ticket cannot complete it. Check the clock shortcut, the Records link during a street event and the previous-day tab after 06:00. Background the game and relaunch with a partly filled order. Check the previous day's sales and ensure the refunded goods remain available. Use [visual evidence](VISUAL_QA.md) and [measurements](MEMORY_OPTIMIZATION.md) for the tested scope.

## v0.4.14 memory regression

Run the previous suites and `godot --headless --fixed-fps 60 --script res://tests/memory.gd`. The latter rebuilds original frame canvases, tests idle and active costumes under simulated memory warnings, checks event resource cleanup and exercises boot and viewport transitions. Run the graphical `tests/render.gd` suite for the 1080 × 1920 postcards. For the memory comparison procedure, Android build choice, actual CSVs and open hardware risks see [memory QA](MEMORY_OPTIMIZATION.md). Never run fixture injection on a player device.

## v0.4.9 regression entry points

Run the eleven existing suites and `godot --headless --fixed-fps 60 --script res://tests/ui_map.gd`. Use the graphical renderer for tests/render.gd. Repeat tools/route_benchmark.gd at fixed 60 Hz when changing department geometry. Capture with tools/ui_map_capture.gd and a temporary MARKET_CAPTURE_DIR. Use --tall for the taller layout and --profile without fixed FPS for frame timings. The film driver writes numbered JPEG frames to MARKET_FILM_DIR at a fixed 48 Hz for encoding at 24 fps.

[Actual release results](PROGRESS.md) · [Visual and device checks](VISUAL_QA.md)


## Milestone 4 beta

Run the seven suites listed in the README. The studio test writes an isolated checksummed version 3 save with an outstanding overnight receipt, migrates it and reopens the version 4 save. It exercises locked and earned cosmetics, mixer gains, quality, scene navigation, localization, animation transitions and atlas loading. The graphical suite checks all seven 1080 × 1920 stories, distinct images, painted pixels and PNG decoding.

| Performance sample | Frame intervals | Median | 95th percentile |
| --- | --- | --- | --- |
| Windows, RTX 4060 Ti, Compatibility, five wings, four workers, 13 shoppers, Friday event | 240 desktop process intervals | 16.67 ms | 17.51 ms |
| Android API 37 x86_64, 2 GB Pixel 7 emulator, host NVIDIA, 1080 × 2400, standard, two wings | 62 SurfaceFlinger presentation intervals | 16.74 ms | 30.95 ms |
| Same host emulator, 720 × 1280, standard, five wings and four workers during Friday | 62 presentation intervals | 17.80 ms | 32.78 ms |
| Same expanded store, Low preset | 62 presentation intervals | 31.89 ms | 51.34 ms |

Full-process PSS samples from `dumpsys meminfo` were 187,434 kB in the two-wing store, 199,770 kB in the expanded store on Standard and 199,243 kB on Low. These short host-emulator samples include emulator scheduling. Device thermal behavior and sustained mobile FPS require a physical phone.

### Reproduction and remaining checks

Set `MARKET_CAPTURE_DIR` to an empty output directory. Run `godot --position 0,0 --fixed-fps 60 -s res://tools/visual_capture.gd` for the staged rendered gallery. Its `-- --device-fixture` mode instead writes separate local five-wing event fixtures for an isolated emulator. Start the Android application with airplane mode enabled. Use a fresh shift for the touch tutorial and a backed-up v3 fixture for migration. After changing a preference, press Home, force-stop and relaunch.

A software-GPU AVD reproduced a blank frame and a fragment uniform link failure on both scene and canvas shaders. The host-GPU AVD rendered the store and share cards. On macOS, install matching iOS templates, configure your developer team locally, export with Xcode and verify safe areas, application suspension, local images, the sharing fallback, device audio and haptics. No physical-device or signed iOS run was available for this beta.

[Device images and visual review](VISUAL_QA.md) · [Results and package checksum](PROGRESS.md)

Run the suites and economy simulator in the README after importing the project. Use fixed 60 Hz for simulation-time comparisons. The shift suite drives the keeper through the real stock and checkout interactions. The management suite seeds money and XP to exercise purchasing, actor behavior and restoration independently of early-game pacing.

## Milestone 3 regression checks

| Check | Procedure and expected outcome |
| --- | --- |
| Mission and stamp claims | Complete an objective, collect it, close the app and reopen it. The balance and collected state must agree. Retention tests also inject a failed disk write and retry the transaction. |
| Local dates | Complete a daily list, advance one day, then move the clock back. The new baseline and current claims must survive the rollback. An old claim button cannot collect against a new day. |
| Offline settlement | Save a stocked, staffed store, return after a gap and inspect the slip. Restart both before and after collection. The same units and coins must settle once. Repeat without a cashier, with unaffordable purchases and with an absence longer than eight hours. |
| Customer visits | The visits suite runs all ten profiles through the actual AI, shelf, lane and staff checkout. Check departure, inventory conservation, larger baskets and event-visitor payment. |
| Events | Exercise eligibility, conflicts, cooldowns, expiry and completion. The optional retention test argument `-- --chicken-fixture` writes a disposable local snapshot for touch QA. Keep test saves separate from a player's data. |
| Cards | Run the graphical render suite with a display. It exercises seven card categories, PNG dimensions, image differences and disk readback on a five-wing store. On Android, preview a card, open the share sheet, inspect the image thumbnail and cancel. |
| Android lifecycle | Upgrade over an installed v0.2.0 save, turn on airplane mode, toggle language and motion, claim an offline slip and force-stop. Compare the saved wallet, receipts and pending balance after restart. |
| iOS | Use a Mac with Godot 4.5.1 export templates, Xcode and the developer's own signing team. Check safe areas, haptics, suspension, saved card access and native sharing if a share adapter is installed. |

The [Milestone 3 report](PROGRESS.md) records measured results, Android package details, screenshots and remaining device coverage.

| Check | Procedure | Expected result |
| --- | --- | --- |
| Onboarding and controls | Start a fresh installation. Drag near the bread crates, bakery and checkout. Repeat with keyboard on desktop. | Four loaves cost 8 coins. The first receipt pays 5. Releasing a second finger preserves the steering finger. |
| Management | Open Store office. Hire a cashier and stocker, then leave the keeper in an aisle. Add a warehouse worker and manager when eligible. | Staff move, carry goods and ring up customers. Hired roles can train. An outdated quote cannot charge again. |
| Equipment | Buy each upgrade and inspect its next displayed benefit and cost. Attempt purchases at the float boundary. | Rank advances once per accepted purchase. The wallet retains operating capital. |
| Expansion and products | Buy a wing, visit its floor, walk back across the seam and unlock another department. Watch its checkout. | New floor, shelves, crate pair, shoppers and lane work. Separate queues can process independently. |
| Save interruptions | Background during checkout, kill the process, then launch. In an isolated test prefix corrupt the newest slot, add an unfinished .tmp and reload. | Last durable wallet, settings and goods return. A valid older slot recovers the shift. Unpaid goods return to receiving. |
| Mobile layout | Exercise tall phones, tablets, both languages, motion settings and scrollable rows. Change tabs during automation. | Captions, prices, icons and controls stay usable. The store view resumes when the office closes. |
| Airplane mode | Disable networking before launch. Hire, buy, expand, suspend and reopen. | Purchases and local saves remain functional. |
| Soak and heat | Trade on multiple floors for 30 minutes on physical phones. Record memory, frame times, OS, renderer and temperature. | Bounded pool and stock, stable memory and navigable aisles. Physical-device gate remains open. |
| Android / iOS | Rebuild the debug APK with matching templates. On macOS configure the iOS preset, export and run in Xcode. | Verify touch, safe areas and process lifecycle for each target. |

The desktop simulation accepts --seed, --pace (0.2–1) and --seconds after the Godot argument separator. It visits receiving, shelving and the till with real movement, buys carry capacity, hires staff and then waits for a wing. Inspect PROGRESS.md for measured results.

For isolated Android management QA, the management test's --android-fixture mode writes a versioned level-four starting snapshot to the Windows temporary directory. Copy it only to a disposable test app's private storage. Employee purchases, upgrades, extra sales and reopening in the device report were exercised through the running APK. The distributable game starts at level one.

## Verified emulator configuration

Use the Pixel 7 profile with Android API 37 x86_64, 2048 MB of guest RAM and host graphics. The APK also contains arm64-v8a. Enable airplane mode before launch. Use the hardware Home action to trigger a lifecycle save, then force-stop the package and cold-launch it. Compare persisted balance, stock, receipt count, upgrades, employees and selected language.

Software graphics produced a blank shop in this environment. Both swiftshader_indirect and swangle reported Google SwiftShader and a GLES fragment-uniform link error. See the [Milestone 2 device report](PROGRESS.md) for the observed limits and screenshots.
