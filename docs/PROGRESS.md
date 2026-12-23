# v0.4.29-beta · Blender shop fittings · 23 December 2026

Nine model bakes replace the active cabinet and lane images. The eleven products, badges and prices still come from the existing game. A milk sale uses the same scanner timeline in normal and reduced motion. Physics, paths, customer limits, both languages, transaction rules and save schema 4 remain unchanged.

**Files.** Added tools/blender_fittings.py, tools/fittings_capture.gd and tests/fittings.gd. Updated nine assets/premium/interior WebPs, stock_display.gd, bay_finish.gd, fixture.gd, cabinet_light.gd, checkout_belt.gd, project.godot, export_presets.cfg, README, attribution, roadmap, QA and measurements.

[35 suites](metrics/fittings-0429/release-tests.csv) passed with 12,255 checks and a successful shift. Android retained the previous save through the update and restart. The local APK and editable assembly passed copy verification. [Visual evidence](VISUAL_QA.md) awaits owner review. [Memory](MEMORY_OPTIMIZATION.md) results vary by phase. The emulator still recompiles a cached shader. Physical device tests and cold emulator pressure remain open. Next manual work is visual and memory review with the deferred camera proposal.

# v0.4.28-beta · Market architecture · 23 December 2026

The Blender kit supplies the entrance, windows, awnings, planters, sign, lamps, inner walls, department plates, floor edging, receiving carts and loading door. The storefront cuts away near actors. The dock responds to the existing delivery event. Trees sway about their bases, with fewer updates on low and a fixed pose in reduced motion. Existing pedestrian and vehicle routes remain. No changes to save schema 4, pricing, AI, population, stock, fixture collision or department coordinates.

**Files.** Added tools/blender_architecture.py, assets/premium/environment/architecture.png, scripts/gameplay/market_kit.gd, tests/architecture.gd and tools/architecture_capture.gd. Updated facade_bay, fixture, premium_room, market_district and shop_world, project and export versions, README, roadmap, source attribution, QA, measurements and images.

**Results.** [34 suites and Android validation](QA.md), 11,877 checks passed. Verified both Desktop files. [Gameplay comparison](VISUAL_QA.md) and [memory tradeoffs](MEMORY_OPTIMIZATION.md). Owner review remains open. The shop assembly is a design scene with separate planning models for the till, two retail cases and streetscape. The phone uses the interactive Godot versions of those objects. Physical testing and the emulator's early boot pressure are outstanding. The next manual slot is camera and celebration polish.

# v0.4.27-beta · Blender reactions · 23 December 2026

Added tools/blender_reactions.py, assets/premium/hud/expressions.png, scripts/ui/customer_expression.gd, tests/expressions.gd and tools/expression_capture.gd. Updated shopper.gd and shop_feedback.gd for foot-pivot motion and illustrated positive reactions. Retained the ten existing character sheets, all negative and waiting cues, limits, routes, economics and save schema. Updated export and project versions, README, roadmap and [art provenance](ASSET_LICENSES.md).

[33 suites and 11,305 checks passed](QA.md). Offline emulator update, checkout and restart passed. Desktop APK verified. [Game reel and limitations](VISUAL_QA.md). Awaiting owner review. The early emulator startup pressure and shader warning remain open. Next manual item is street animation in 0.4.28.

# v0.4.26-beta · Compact goals and persistent order controls

## 20 December 2026 · Manual build

The tutorial explains the first sale in full. Later goals use short bilingual captions with a live fraction, progress bar and optional reward details. A single gift target shows the count. Orders and active events retain their touch positions when a notice arrives. The feedback layer follows the order and detail boundaries. No change to shop rules, the ten customer types, stage caps, prices, save schema 4 or artwork.

**Files.** Added `scripts/ui/goal_card.gd`, `tests/compact_hud.gd`, `tools/hud_focus_capture.gd`. Updated `scripts/ui/shop.gd`, `scripts/ui/shop_feedback.gd`, shop translations, project and export versions, README and roadmap. [Visual comparisons](VISUAL_QA.md) · [Raw measurements](metrics/hud-0426/) · [Desktop and Android memory](MEMORY_OPTIMIZATION.md).

**Tests and delivery.** Godot 4.5.1 import, 32 suites and 11,181 checks passed. The local Android update preserved progress on MRCompare. Touch, offline shopping, journal and forced restart passed. Verified Desktop and installed APK hashes against the build. [QA and SHA-256](QA.md).

**Open.** Waiting for owner review. Recompilation warnings, memory pressure during early emulator boot and physical phone testing remain open. The next manual item is 0.4.27 customer reactions. No scheduling, publication or merge.

# v0.4.25-beta · Light across a trading day

## 20 December 2026 · Manual build

The existing trading clock now lights the two panes in each exposed rear and right window, changes the floor and fixture tints and softens contact shadows. Pendants, bakery bulbs, refrigerator reflections, freezer rails, electronics and register screens respond to night and outages. Reduced motion keeps the shadow offset fixed. Player movement, stock, the ten customer types, stage limits, pricing, schema 4 and the event rules are unchanged.

**Changes.** Added `scripts/gameplay/cabinet_light.gd` and updated `market_district`, `premium_room`, `fixture`, `shop_world`, `street_life` and `carry_basket`. Updated version metadata, `tests/light.gd`, `tools/light_capture.gd`, `tools/neighborhood_benchmark.gd`, README and architecture, asset, roadmap and QA notes. [Day cycle and before/after](VISUAL_QA.md) · [Performance](MEMORY_OPTIMIZATION.md) · [31 suites and Android startup observations](QA.md).

**Checks.** Godot import passed. 10,794 automated checks passed, zero failures. The MRCompare emulator retained the installed shop in airplane mode, starting at level 3 with 466 coins. A four-loaf transfer and four sales moved the shop to level 4 and 486 coins. The later 490-coin balance persisted across a forced restart.

**Local preview.** `market-rush-v0.4.25-beta.apk` is 85,488,823 bytes. The export, installed package and Desktop copy matched SHA-256 `A9CF0E760DF1D63650F24DC343F4E6564EA0C53D9C1BF36BACE61B0D6CE632D4`. No APK in Git. No release or merge.

**Open.** Android can still terminate the process during a high-pressure emulator boot, including before Godot logs its version. Cached shader warnings, hardware checks, iOS and owner review remain open. The next requested development step would be 0.4.26 HUD spacing and secondary goals. No automation is scheduled.

# v0.4.24-beta · Department finishes

## 20 December 2026 · Manual build

The hourly schedule ended after 0.4.23. This change covers the interior only. The 11 shelf names now pair with catalog art. Milk, eggs, water and juice have distinct cooler badges. Ten materials identify the merchandise and service areas. The inlays follow the cabinet through layout previews, undo and commit. No rules, actor art, pricing, save format, localization keys, movement or customer limits changed.

**Files.** Added `scripts/gameplay/bay_finish.gd`, `assets/premium/interior/bays.png`, `tools/{bake_bays,bay_capture}.gd` and `tests/bays.gd`. Updated `scripts/gameplay/{fixture,premium_room}.gd`, `tests/layout.gd`, version metadata, README, roadmap, interior and asset notes. See [photos](VISUAL_QA.md), [measurements](MEMORY_OPTIMIZATION.md) and [checks](QA.md).

**Checks.** Godot 4.5.1 import succeeded. 30 suites, 10,584 counted checks, zero failures. MRCompare restored the 0.4.23 level-three shop in airplane mode. Restocking and four sales worked. Three consecutive app restarts retained progress.

**Local preview.** `market-rush-v0.4.24-beta.apk`, code 24, 85,484,548 bytes. Export, emulator package and Desktop copy matched SHA-256 `27BB4AC282479E1B16A0135436147ABA6474C5D8D93DF7C8ACF20477A08C0813`. No public release or merge.

**Open.** Two launches close to emulator boot ended in Android LOW_MEMORY. A later launch after the emulator reboot reached the saved shop. Cold-boot stability, the existing cached shader warning, physical devices, iOS and visual approval remain open. Investigate early startup pressure before broader testing. Next planned art step is 0.4.25 window and cabinet lighting. No next run is scheduled.

# v0.4.23-beta · Basket to conveyor

## 15 December 2026 · 08.00 development, 12.00 APK and 20.31 delivery follow-up in Istanbul

The 08.00 pass implemented and reviewed the basket, shelf and belt. Six initial checks exposed a stuck foreground layer. The correction passed 217 parcel checks. The Windows stress run ended at 08.13. At 12.03 the delivery was still open, so this slot finished 0.4.23 only. The APK was verified on the Windows Desktop at 12.08. No missed versions were batched.

**Changes.** Added `scripts/gameplay/{carry_basket,checkout_belt}.gd` and updated `avatar`, `crew_motion`, `employee`, `fixture`, `shop_world`, `stock_display`, `scripts/ai/shopper.gd`, `scripts/ui/{floor_editor,shop_feedback}.gd`, `project.godot` and `export_presets.cfg`. Added `tests/parcel_motion.gd`, `tools/parcel_capture.gd`, [video and comparison frames](VISUAL_QA.md), [measurements](MEMORY_OPTIMIZATION.md), asset notes and README updates.

**Behavior.** Real basket contents follow the wrist. Transfers address the current edited fixture and move one facing per committed unit. The belt takes its timing from the existing 0.65-second service clock. Ledger transactions, five expansion stages, schema 4, pricing, rewards, 10 personalities, 5/7/9/11/13 caps, arrival rates and both translations remain unchanged.

**Checks.** Import and [29 suites](metrics/parcels-0423/release-tests.csv) passed with 10,297 counted checks and zero failures. [MRCompare](QA.md) retained the shop on update from 0.4.22. After offline sales and new pickups, a forced restart preserved 434 coins and four milk units. Shop median PSS was 151.96 MiB on entry, 161.68 after play and 151.27 after restart.

**Local Android preview.** `market-rush-v0.4.23-beta.apk`, code 23, arm64-v8a and x86_64, 85,316,232 bytes. The export, installed APK and Desktop copy shared SHA-256 `26506511E8C9B3D7F8DE2D50441872F8C2B72362E606BF81370269721BFE33C2`. No APK in Git, no public release or merge.

**Delivery follow-up.** At 20.31 the tested files and recordings still needed a commit on the feature branch. Rechecked the Desktop and export hashes, all 29 result logs, both video streams and the remote branch before staging. No code or APK changed during this follow-up. The next scheduled slot is 21.00 Istanbul for 0.4.24 department interiors.

**Remaining.** The emulator recompiles a cached shader on launch. At maximum load units can overlap in the basket. Rear and alternate outfits use approximate grip placement. Owner review and physical-device measurements remain open.

# v0.4.22-beta · Crew motion

## 15 December 2026 · 07.40–07.58 Istanbul · First hourly build

The owner in the classic outfit, four employees and robot now reuse their own art for planted breathing, blinking and walking. Real speed drives the stride. Employees reach for the shelf, scan at checkout and acknowledge payment. Pickups and celebrations move the character without moving the collision body. Reduced motion uses still frames. Rear directions use the available art. Existing shopper designs, spawn rules, limits of 5/7/9/11/13, transactions, editable store, schema 4, prices and rewards are unchanged.

**Files.** Added `scripts/gameplay/crew_motion.gd` and `resources/characters/contact.tres`. Updated `scripts/gameplay/{avatar,employee,market_moment,player,shop_world}.gd`, `project.godot`, `export_presets.cfg` and `tools/character_capture.gd`. Added `tools/crew_study.gd` and `tests/crew_motion.gd`. See README, asset notes, roadmap, QA, visual review and memory profile for the evidence.

**Verification.** Godot 4.5.1 passed import and [28 suites](metrics/motion-0422/release-tests.csv) with 10,080 checks, including 123 new ones. [Gameplay footage](visual/motion-0422/crew.mp4) shows all six roles. The [shared shadow](MEMORY_OPTIMIZATION.md) cut peak calls from 534 to 449 compared to this morning's first pass. The previous release used 434. The five-department run measured 16.65 ms median and 17.19 ms p95 in Standard follow on Windows. The [Android check](QA.md) covered an offline update from 0.4.21, stocking, sales, a forced restart and the restored regulars board. Shop median PSS measured 155.04 MiB after update, 159.99 after play and 145.18 after restart on the 2 GB test emulator.

**Delivery.** The signed local preview `market-rush-v0.4.22-beta.apk` has version 0.4.22, code 22, arm64-v8a and x86_64 and 85,303,588 bytes. The Windows Desktop copy, export and installed package shared SHA-256 `7E49E31CCC654742B2166EC438CE07ACC500B99740E6101791442610F8BBB172`. The emulator recompiled a cached shader on both starts and continued rendering. No physical device, iOS build or public distribution.

**Next.** The first pass is ready for review. The seven additional outfits retain their older animations. See [visual limitations](VISUAL_QA.md). At the next hourly slot, 08.00 Istanbul, 0.4.23 should close the visible gap at the grip and carry the real products through stocking and checkout. Keep one version per slot.

# v0.4.21-beta · Android preview

## 15 December 2026 · 07.00 Istanbul · Validation and local delivery

**Changes.** Updated `project.godot`, `export_presets.cfg` and the README. Two customers with the same portrait and purchase could look identical. `scripts/ui/neighborhood_panel.gd` and the English and Turkish shop strings now distinguish them by stable local numbers only when needed, including their accessible names. Updated `tests/neighborhood_ui.gd`. Touch testing in the layout editor exposed a detached control. Updated `scripts/ui/{journal,management_sheet,shop}.gd` and `tests/layout.gd` to keep input targets attached through dispatch. The graphical tests in `tests/{environment,neighborhood_ui}.gd` use `tests/fixtures/shop_teardown.gd` to check audio playback release.

**Verification.** Godot 4.5.1 stable passed import and all [27 suites](metrics/neighborhood-0421/release-tests.csv), with 9,957 counted checks plus the playable shift. The first simulated sale took 11.57 s, or 11.03 s in the separate three-tap test. The five-department render test on the Windows RTX 4060 Ti measured 16.67 ms median and 17.09 ms p95 over 240 frames, with 13 shoppers, four staff and Black Friday. See [test conditions and issues fixed](QA.md), [Android captures](VISUAL_QA.md) and the [memory profile](MEMORY_OPTIMIZATION.md).

**Android.** Delivered `market-rush-v0.4.21-beta.apk` locally to the Windows Desktop. Version 0.4.21, code 21, 85,290,903 bytes, arm64-v8a and x86_64. SHA-256 `F448C3B202A03A954618ADCE570E065B58370D426BC423835445256A24B3AB5E` matched the export, installed package and Desktop file. The MRCompare emulator kept the 0.4.20 store during in-place upgrades. Tested in airplane mode, including both languages, editor navigation, receipts, paging and a process restart. No installation on a physical device. No package in Git or public release.

**Next.** Owner review of the in-game greetings, Records page and duplicate portraits. Remaining checks include a longer physical low-memory session when authorized, screen-reader playback and iOS. Hold publication and merging into main.

## 15 December 2026 · 06.00 Istanbul · Low-memory rendering

**Done.** Reduced the Compatibility canvas buffer reservation, deferred the title's initial store target, bounded road markings by the camera and released inactive management skins. Changed `project.godot`, `scenes/main/start.tscn`, `scripts/gameplay/{market_district,premium_room}.gd`, `scripts/ui/{floor_editor,management_sheet,shop}.gd`, `tools/{environment_capture,neighborhood_benchmark}.gd`, `tests/{environment,memory}.gd` and the [memory report](MEMORY_OPTIMIZATION.md), [measurements](metrics/neighborhood-0421/), [visual QA](VISUAL_QA.md) and [test instructions](QA.md). Artwork, gameplay constants, customer limits and save format are unchanged by this step.

**Verified.** The initial shared-viewport change failed the request bubble and direct-entry tap tests. Restricting it to the title restored both paths. Both subsequent runs passed all 27 suites with 9,795 counted checks and no errors or warnings. The final 4.5.1 import passed. The shift had its first sale at 11.57 simulated seconds and completed after 247.4 seconds. The three-tap test recorded 11.03 seconds. The 240-frame expanded render suite with 13 shoppers, four employees and Black Friday measured median 16.67 ms and p95 17.07 ms on Windows. Three additional full-store profiles per quality measured Standard and Low separately. All 17 before/after PNG pairs matched.

**Android.** In 216 emulator memory samples the paired comparison reduced median shop native heap allocated by 6.25 MiB and shop PSS by 4.46 MiB. The corrected launch scene measured 151.75 MiB shop PSS versus 152.63 MiB on the previous installed version. The ranges overlap. The earlier 0.4.20 elevation largely tracked mapped library pages with identical engine binaries. No physical-device, long-session or mobile GPU performance claim. Temporary in-place profiling builds used code 20. Restored the earlier desktop 0.4.20 package in place, verified its installed SHA-256 and shut down only the test AVD. No user data clear, release, commit or version change.

**Handoff for 07.00.** Verify and package 0.4.21 code 21 on the existing feature branch. Use the MRCompare AVD with its preserved save, airplane mode and host graphics. Wait for ADB to reconnect after exporting. The previous version's signing and release-engine approach is documented in the memory report. Verify installation and the actual Desktop copy by hash. Keep the physical phone, main branch and publication untouched. Owner visual review is pending.

## 15 December 2026 · 05.00 Istanbul · Neighborhood UI

**Done.** Tap the five service stars or open Journal → Records to see neighborhood reputation, service, loyalty, repeat purchases and regular customers. Three portrait cards are reused across pages. They show each guest's actual last purchase and visit count. Returning shoppers can greet the player, identify a special order and show the visit number after payment. Stock warnings retain priority. Updated `scripts/ui/{shop,shop_feedback,trade_strip,journal,neighborhood_panel}.gd`, `scripts/core/visit_book.gd`, the paired localization files, the HUD portrait atlas, the packing and capture tools, `tests/neighborhood_ui.gd` and the UI, art and QA documentation. [Gameplay screenshots and refinement notes](VISUAL_QA.md).

**Verified.** Windows Godot 4.5.1 import and all 27 suites passed with 9,768 counted checks and zero logged errors or warnings. The 357 extra checks include 294 UI checks and 63 localization checks. The shift finished after 247.4 simulated seconds with its first sale at 11.57 seconds. The UI suite covered Turkish and English at 720 × 1280, 1080 × 1920, 1080 × 2400 and 1179 × 2556. An initial test expected a checkout shortcut while the requested milk was out of stock. The corrected fixture stocks both possible requests before checking the till action. Six actual Godot captures are stored under `docs/visual/neighborhood-0421/`.

**Handoff for 06.00.** The Windows probe retained the 04.00 texture byte counts in all eight phases. The title retained 24 nodes. The built HUD added two nodes. Static allocations increased by 278,624–381,496 bytes across the snapshots. The probe does not open the new Records page. The targeted UI test verified its portrait sheet loads on demand and releases on close. Investigate total shop memory with repeated measurements and the expanded store without lowering visual quality. No phone, Android release build, version change or push in this step. The UI still needs owner review and native screen reader validation.

## 15 December 2026 · 04.00 Istanbul · Neighborhood reputation

**Done.** `scripts/economy/store.gd` now derives a score out of 100 from up to 80 recent service points and 20 permanent points for paid returns. `scripts/core/visit_book.gd` keeps distinct regulars and repeat receipts separate. Both totals rebuild from validated visit rows without additional save fields. Good service can repair the score after walkouts. Existing stars, customer selection, traffic, reward rules and offline earnings still use their original inputs. Added `tests/neighborhood.gd`, extended `tests/regulars.gd` and `tests/visit_book.gd`, and documented the model in [game design](GAME_DESIGN.md), [architecture](ARCHITECTURE.md) and [QA](QA.md).

**Verified.** Godot 4.5.1 Windows import and 26 suites passed with 9,411 counted checks, including 38 new checks. The separate shift finished after 246.8 simulated seconds with zero failures and a first sale at 11.57 seconds. The staffed shop's first repeat payment at 28.75 seconds earned one return point. In a controlled checkout test the score recovered from 28 to 100, with 29 paid returns by two customers. Matched 60-sale histories had identical save contents outside the timestamp and visit data. Legacy restoration, invalid newer slots, clock reversal, rejected writes, pending offline income, a repeated claim and the next live sale passed.

**Measurements.** Both Windows probe runs matched all eight 03.00 PNG hashes, texture byte counts and node counts. Static allocations increased by 73,624–78,128 bytes in the first run. Godot's reported video memory rose by 6,390,576 bytes after entering the shop on that run and returned to the 03.00 figures in every phase on the immediate rerun. The cause is unconfirmed. No Android measurements were made during this step.

**Handoff for 05.00.** The score and return counts are ready for localized in-game feedback. Read `neighborhood_reputation()`, `neighborhood_service()`, `return_points()`, `visits.regular_count()`, `visits.repeat_visits()` and the actor's `previous_visits`. Keep the original star rating separate. UI, device memory work and release verification remain pending. All edits remain local.

## 15 December 2026 · 03.00 Istanbul · Returning shoppers and checkout

**Done.** Connected the existing shopper pool to local identities in `scripts/ai/shopper.gd`, `scripts/core/visit_book.gd` and `scripts/economy/store.gd`. A known shopper can return on a different actor. Each identity stays reserved until exit. Additional simultaneous shoppers of the same personality can still shop anonymously. Manual and staffed lanes record one visit per paid basket with the actual last product. Failed, duplicate and abandoned transactions do not add visits. Matching consumes no random numbers. Spawn rules, caps, costs, rewards, preferences, art and save schema remain unchanged. Added `tests/regulars.gd`, extended `tests/visits.gd` and updated the [architecture](ARCHITECTURE.md) and [test instructions](QA.md).

**Verified.** Windows, Godot 4.5.1 stable. Import and all 25 suites passed with 9,373 counted checks, zero failures and 51 new checks. The seed-17 staffed shop recorded its first returning customer payment at 28.75 simulated seconds, with five payments and four pooled actors. The playable shift finished after 246.1 simulated seconds, with its first sale at 11.57 s. The eight Compatibility probe PNGs matched the 02.00 run byte for byte. Node counts and texture bytes were identical. Reported static allocations increased by 86,768–87,524 bytes across these snapshots. These are Windows results only.

**Handoff for 04.00.** No known failed checks. Customer recognition is internal at this step. Connect neighborhood reputation to satisfaction and completed visits, then test persistence, recovery and offline handling without changing existing demand or rewards. Bilingual presentation, mobile measurements, versioning and delivery remain scheduled for later steps. The changes remain local on the feature branch.

## 15 December 2026 · 02.00 Istanbul · Local visit records

**Done.** Started from `452a9d1` on `feature/premium-asset-integration`. Added `scripts/core/visit_book.gd` and its UID, a ledger field in `scripts/economy/store.gd`, optional schema 4 persistence in `scripts/core/shop_save.gd`, and `tests/visit_book.gd`. Each existing personality can have two stable local identities independent of pooled actors. The 20-row cap affects saved history only. Legacy saves start with no attributed visits. Older receipts and aggregate offline claims never create profiles. The data model has no effect on live play yet.

**Verified.** Godot 4.5.1 stable on Windows. Baseline import, 23 suites and 9,227 counted checks passed. The second import and 24 suites passed with 9,322 counted checks, including 95 new checks. Both runs had zero shift failures and a first sale at 11.57 simulated seconds. The final shift ran for 247.4 simulated seconds. The migration test initially compared legacy integer and float dictionaries directly. It now checks both complete decoded JSON bodies excluding the refreshed timestamp, plus explicit integer checks for the visit rows. All eight memory-probe images and resource inventories matched byte for byte. Static allocations increased by about 0.35 MiB. In the model stress test, 50,000 updates retained 20 profiles in 647 bytes of JSON. See [architecture](ARCHITECTURE.md), [test instructions](QA.md) and [memory measurements](MEMORY_OPTIMIZATION.md).

**Handoff for 03.00.** Connect `StoreLedger.visits` to shopper assignment and successful checkout. Ensure two live shoppers cannot share one assigned identity. Preserve the normal spawn sequence, prices, preferences and population limits. Cover abandonment, reuse, double payment and real repeat visits. The current changes are local. Version bump, Android testing, delivery and Git push remain scheduled for the final step.

# v0.4.20-beta · Free layout and low-memory startup

Market → Layout supports drag or select-and-tap placement of shelves, deliveries and tills in all five purchased departments. The player can undo up to 20 steps, reset one department, cancel or commit at no cost. Existing prices, upgrade and expansion gates, missions, ten customer types and population caps of 5/7/9/11/13 remain unchanged. Schema 4 saves without layout use the original floor. Only committed changes survive process death.

**Files.** Added `scripts/gameplay/shop_layout.gd`, `scripts/ui/floor_editor.gd`, `tests/layout.gd`, `tools/layout_capture.gd` and [captures](visual/layout-0420/). Updated shop world, premium room, district, fixture, aisle graph, shopper, employee, store, save, storefront, office, department plan, shop UI, theme, bilingual table and translations, memory probe, project and export versions. Updated README, design, architecture, map, UI, QA, visual, memory and roadmap docs.

**Validation.** Godot 4.5.1 stable, Windows Compatibility. Baseline 22 suites, 8,998 counted checks. Final import and 23 suites passed, 9,227 counted checks, zero failures. The separate shift scenario finished after 247.5 simulated seconds. Windows expanded shop with 13 shoppers, 4 employees and Black Friday, 240 frames, median 16.67 ms and p95 17.23 ms. [Visual review](VISUAL_QA.md) · [Memory results and limitations](MEMORY_OPTIMIZATION.md).

**Android.** `market-rush-v0.4.20-beta.apk`, 85,134,701 bytes, version 0.4.20 (20), `org.marketrush.idleempire`, arm64-v8a and x86_64. Local test signing with the release engine, v2 and v3 signatures verified. Vibration only. Test, tool, documentation, marketing and build directories excluded. Build, Windows Desktop and installed emulator SHA-256 matched `f40e369776b59ddb83c595003ab2630d881252fb6fc03293eff9bc7ab694b02b`. API 37 in-place upgrade, offline play, touch placement, blocked overlap, checkout, trim request, background, discard and restart tested. [Android walkthrough](visual/layout-0420/android.mp4).

**Limitations.** Mobile PSS varies with resident code and OS pressure. A smaller graph and lower cold settings costs do not guarantee a lower whole-process footprint. The editor moves equipment within each purchased department. Cross-department moves and rotation remain outside this slice. No physical phone or iOS run. Next planned work after review is 0.4.21 returning customers and neighborhood reputation. No main merge or publication.

# v0.4.19-beta · Orders, streaks and daily close

After the first sale, a featured visitor's real product, remaining patience and next stop appear above the floor. Their order succeeds once at payment. Sales within 12 active seconds build a streak. Tap the clock or open Records to review current and previous shop days. The display tracks gross profit and best sellers independently of offline earnings. No changes to prices, bonuses, rewards, AI, staffing costs, map, ten personalities or caps of 5/7/9/11/13.

**Files.** Added `scripts/core/trade_day.gd`, `scripts/ui/trade_strip.gd`, `scripts/ui/trade_report.gd`, `tests/orders.gd`, `tools/order_capture.gd` and [captures](visual/orders-0419/). Updated save, shopper, ledger, fixture, district, room, world, shop HUD, feedback, stick, journal, management sheet, office, translations, project and export versions. See README, game design, architecture, interface, QA, visual, memory and roadmap notes.

**Validation.** Godot 4.5.1 stable, Windows Compatibility. The baseline passed 21 suites and 8,737 counted checks. The final import and 22 suites passed with 8,998 checks including 177 new order checks and 84 additional CSV checks. The playable shift also completed 247.6 simulated seconds without a failure. Fixed an early UI type inference error, wrapped profit label and a save round-trip bug where numeric JSON fields remained floats. The new optional analytics block uses the existing schema 4 digest and backup slots.

**Android.** Local test-signed release engine, `market-rush-v0.4.19-beta.apk`, package `org.marketrush.idleempire`, 0.4.19 (19), arm64-v8a and x86_64, 85,109,785 bytes. Verified APK signature schemes v2 and v3. The APK requests vibration only. No test, tool, build or documentation directories in the game assets. SHA-256 matched between build, Windows Desktop and installed emulator package at `4e05f14fc17c7375981cadc41f350a010238b2111d1e7879266b9f899ea9fa56`. In-place update, touch routing, order delivery, automated day close, flight mode, Home, critical trim request, force-stop and relaunch checked on API 37. [Emulator footage](visual/orders-0419/android.mp4) · [Test notes](VISUAL_QA.md) · [Memory](MEMORY_OPTIMIZATION.md)

**Open work.** Android process memory varies with system pressure. No physical phone or iOS run for this version. Old saves have no retrospective receipt breakdown. Unpaid visitors restart at the entrance as before. The next planned milestone is 0.4.20 free layout after review. No main merge, store submission or APK publication.

# v0.4.18-beta · Neighborhood day and night

A four-minute cycle uses the saved playtime counter. The clock, window light, exterior palette, interior lamps and headlights follow time. Four vehicle designs and sidewalk walkers move on separate decorative routes around all five layouts. Reduced motion removes those travelers. No changes to customer behavior, ten personalities, population limits, economy, daily timing, offline calculation, schema 4 or progression.

**Files.** See `scripts/gameplay/{market_district,street_life,shop_world}.gd`, `scripts/ui/shop.gd`, `assets/premium/{district,hud}`, `localization/shop.*`, project and export settings, `tests/night.gd`, `tools/pack_street.gd`, `tools/street_capture.gd` and [visual evidence](VISUAL_QA.md). Updated README and the environment, UI, game design, asset, memory and roadmap notes.

**Tests.** The 0.4.17 baseline passed 20 scripts with 8,508 checks. All 21 scripts passed in Godot 4.5.1 after import. There were 8,737 counted checks, including 197 street checks, 29 extra placement checks and three localization checks. The shift script also completed 248.2 simulated seconds with zero failures. We fixed an invalid test fixture that set sales and XP to different values. The actual save validator is unchanged.

**Android.** Local test-signed APK `market-rush-v0.4.18-beta.apk`, version 0.4.18 (18), package `org.marketrush.idleempire`, arm64-v8a and x86_64, 85,092,910 bytes. v2 and v3 signatures verified. The release engine was packaged with local test signing. Build, Desktop and emulator SHA-256 matched `64d510e06190514b227ebc2c8bd65422e0b9b01199059e50dc79b6443a4a53be`. Excluded the local build tree after a preliminary packaging check found extra source copies and QA images. Verified their absence in the delivered APK.

**Open items.** [Texture and allocator readings](MEMORY_OPTIMIZATION.md) fell on desktop. Total emulator process memory rose in the initial update comparison. Physical low-memory and iOS performance are unverified. The owner requested emulator testing only. Review the neighborhood visuals before the planned 0.4.19 order, streak and daily report work. The feature branch remains separate from main.

# v0.4.17-beta · Shop floor feedback and lossless packing

Shoppers now show their product choice, impatience and reactions to purchases or stockouts. The stock hint can guide the player to a real destination. Receipt effects reuse three slots. All ages and display counters are transient. No changes to save schema 4, prices, staffing, spawn rules, ten personalities, population limits (5, 7, 9, 11, 13) or map geometry.

**Implementation.** See `scripts/ui/{shop,shop_feedback}.gd`, `scripts/ai/shopper.gd`, `scripts/gameplay/{shop_world,fixture}.gd`, the shared price query in `scripts/economy/store.gd`, teardown in `scripts/services/market_audio.gd`, `localization/shop.*`, project and export settings. The reaction sheet lives under `assets/premium/hud`. District and cast atlas changes live under `assets/premium/{environment,packed}` and `resources/characters`. Added `tests/live_floor.gd`, `tools/{pack_live,live_capture}.gd`, updated `tools/pack_cast.gd` and documented the design, provenance, roadmap and QA in README and docs.

**Validation.** Godot 4.5.1 Compatibility. Imported both revisions. The previous 19 scripts counted 8,218 checks. All 20 final scripts exited successfully with 8,508 counted checks, including 275 live-floor checks and 15 additional localization checks. The shift suite also ran 247.6 simulated seconds with zero failures. Tests exercise a 100-receipt burst, payment idempotency, affordable demand, substitute goods, staff coverage, bilingual layouts and reduced motion. The initial audio resource warning during environment test teardown did not recur in the final suite.

**Delivery.** Local Android APK `market-rush-v0.4.17-beta.apk`, 86,459,197 bytes, package `org.marketrush.idleempire`, version 0.4.17 (17), arm64-v8a and x86_64. The release engine uses local test signing. SHA-256 `8a648aee57446bee0cb2a11b78568841c2daac0cd1f94848df724b02ee7e041c` matched the build, Desktop copy, emulator and Galaxy A36 installation. The APK is excluded from Git.

**Remaining work.** [Visual review](VISUAL_QA.md) is pending. [Renderer memory](MEMORY_OPTIMIZATION.md) fell at the original resolution. Android PSS varied and increased in some comparisons. A budget phone soak, thermal testing and iOS validation remain open. No store upload or main merge.

# v0.4.16-beta · Gameplay HUD and memory

The gameplay overlay now uses the illustrated management controls and Nunito. The mission guide, gift, stock count, queue, contextual action, reputation and map read current game data. The screen can give up its inactive render target on pause. Costs, saves (schema 4), shopper behavior, customer caps, store geometry and quality presets remain unchanged.

**Files.** The implementation is in `scripts/ui/{shop,play_hud,premium_ui,department_plan}.gd`, `scripts/gameplay/{shop_world,premium_room,fixture,facade_bay,market_moment}.gd`, shop localization, `assets/premium/hud`, packed decor, `assets/art/decor`, `tools/{hud_pack,pack_cast}.gd`, version and export settings. See the new play_hud suite and the reusable image comparison in tests/memory.gd. [Visual QA](VISUAL_QA.md) links the captures. README, UI_DESIGN_SYSTEM, ROADMAP, ASSET_LICENSES and [MEMORY_OPTIMIZATION](MEMORY_OPTIMIZATION.md) document the design and measurements.

**Tests.** Godot 4.5.1 import and all 19 test scripts succeeded on the final revision. 8,218 counted checks include 150 new HUD checks and the current localization key counts. The separate 247.5-second simulated shift finished with zero failures. Three taps made a sale after 11.15 simulated seconds. The movement scenario sold after 11.68 seconds and reached ten sales after another 65.7 seconds. The first pass exposed three locale assertions in ui_map. Switching the refresh key to the active translation locale fixed them. No final test log reported script errors or warnings.

**Android.** Local development-signed beta using the same lean Android template as 0.4.15. Version 0.4.16 (16), package `org.marketrush.idleempire`, arm64-v8a and x86_64. The only manifest permission is vibration. `market-rush-v0.4.16-beta.apk` is 86,507,970 bytes. The original, installed base and Desktop copy matched SHA-256 `30b15f0b4c4a74b8b5020e119cad987c062176fe35bd662895e40b225dd20419`. Android signatures v2 and v3 verified. The APK stays local.

**Open work.** Owner visual review, physical budget-device memory and thermal tests, and iOS checks. Android process memory after menu navigation varied. The emulator logged shader cache recompilation and surface disconnect messages on backgrounding. The floor and team sheet resumed correctly. No main merge or store release.

# v0.4.15-beta · In-game menu review

**Scope.** Updated `scripts/ui/{management_sheet,office,journal,shop,premium_ui}.gd`, bilingual shop translations, project versions and export presets. New files include four menu strips, Nunito and its license, `tools/counter_import.gd`, `tests/counter.gd` and [captured menus](visual/menus-0415/compare-hiring.webp). See README, UI_DESIGN_SYSTEM, ASSET_LICENSES, VISUAL_QA and ROADMAP. No changes to simulation, store geometry, prices, population limits or save schema 4.

**Tests.** Godot 4.5.1 import and all 18 test scripts succeeded. 8,047 counted checks include 94 new interaction checks, plus the playable shift with zero failures over 255.1 simulated seconds. Counts include localization checks generated from the current keys. The three-tap scenario made its first sale in 11.15 simulated seconds. The movement test made a sale after 11.68 simulated seconds and reached ten sales 73.3 seconds later. The card rendering checks passed. No script errors or warnings in test logs.

**Android.** Local beta signed with the development key and the same lean runtime procedure as 0.4.14. Package `org.marketrush.idleempire`, version 0.4.15 (15), arm64-v8a and x86_64. File `market-rush-v0.4.15-beta.apk`, 85,915,076 bytes. Export, installed base and Desktop copy matched SHA-256 `9214684427b2537d7174156cd4f9999f0cb6793b1020882d2aaf2bd95d128d2b`. The local APK stays out of version control.

**Next.** [Review recordings, visual limitations and the menu texture increase](VISUAL_QA.md). Owner review and physical low-memory Android and iOS validation remain open. No merge or publication.

# v0.4.14-beta · Memory pass

The renderer now avoids constructing a hidden shop on first launch. Actor packs retain all 373 logical frames with their original visible pixels. The active costume selects a small stride strip, inactive customers can relinquish their textures, event assets are temporary, and postcards use the existing viewport. Active resolution, quality settings, gameplay, costs, customer limits and schema 4 are unchanged.

**Files.** Updated `project.godot`, Android/iOS version and source exclusions in `export_presets.cfg`, character resources, accessory atlas references and `assets/premium/packed/`. Changes cover shopper, avatar, player, room, world, event art, audio, department plan, journal, shop and postcard rendering. Added `tools/pack_cast.gd`, `tools/memory_probe.gd`, `tests/memory.gd`, the [QA gallery](VISUAL_QA.md) and [measurements](MEMORY_OPTIMIZATION.md).

**Verification.** Godot 4.5.1 import and all 17 suites succeeded with 7,920 counted checks, including 788 new memory and art checks, plus the 246.3-second playable shift. The three-tap test reached a sale in 11.15 simulated seconds. The movement test reached one sale in 11.68 seconds, then recovered to ten in 64.5 more seconds. Seven postcard categories rendered at 1080 × 1920. On the QA emulator, both slots held 247 coins, one sale and Turkish after force-stop and restart. The original test slots were restored and verified. Relative to the reinstalled control, mean expanded play PSS fell from 214.3 to 172.2 MiB. The comparison includes the lighter engine template.

**Delivery.** Local beta, Android package `org.marketrush.idleempire` 0.4.14 (14), arm64-v8a and x86_64, 85,090,657 bytes. The installed base, export and Desktop `market-rush-v0.4.14-beta.apk` matched SHA-256 `18d73027a38c344a993c546022c0f1881f4e2aba666a43df7f8656a039d398e0`. The signing certificate matches the 0.4.13 beta. No APK in source control.

**Next.** Physical low-memory phone and iOS checks, sustained pressure, thermal testing and owner review remain pending. The AVD still logs shader cache recompilation on some starts. No merge or store publication.

# v0.4.13-beta · Wider aisles and tap navigation

[Before and after](visual/promenade-0413/compare-opening.webp) · [Android first sale](visual/promenade-0413/android.mp4) · [Gameplay gallery](VISUAL_QA.md) · [Department geometry](MAP_EXPANSION_ARCHITECTURE.md)

**Playability.** Cells grow from 680 × 824 to 756 × 936, adding 26.3% floor area per department. The return queue, separate cashier position, staggered fixtures and 416-unit cross aisle use the physical navigation grid. A tap on a fixture or a suggested action steers the keeper to a work point. Joystick and keyboard override the route. Entering management suspends manual interaction. Night lighting, terrace planting, new signage, illustrated controls, staff activity and stock gauges use existing save data. The ten personalities, 5 / 7 / 9 / 11 / 13 limits, progression, prices and save schema 4 remain intact.

**Changes.** New `assets/premium/district/`, `tools/district_import.gd`, `scripts/gameplay/walk_route.gd` and `tests/promenade.gd`. Updated department layout, shop world, player, worker, shopper, lane geometry, district, premium room and fixture views. Updated storefront, shop, management sheet, office, department plan, premium styles, stick, translations and project/export versions. The shift and department tests use the new coordinates. Department, environment and interior capture tools generate the [review evidence](visual/promenade-0413/). README, roadmap, asset provenance, QA and architecture notes accompany the build.

**Godot 4.5.1 Compatibility.** The unchanged checkout passed 6,186 checks in 15 suites. After import, all 16 suites exited successfully, with 7,132 counted checks and a separate 246.9-second playable shift. No warnings or errors appeared in the final verbose test logs. The 525 new promenade checks cover projected taps, payment, cancellation, cross-store routes, lane spacing, staff duties, stock gauges, sprites and reduced-motion lights. Touch simulation reached one sale in 11.15 seconds with a balance of 247. The keyboard shift took 11.68 seconds to the first sale and recovered to ten sales in another 65.1 seconds. Layout tests include 720 × 1280, 1080 × 1920, 1080 × 2400, 1179 × 2556 and 1440 × 3200. An intermediate capture reported two resources at shutdown. The final capture scripts now release the scene before exit and completed cleanly.

| Fixed seed 17, 450 simulated seconds | v0.4.12 | v0.4.13 |
| --- | ---: | ---: |
| Automatic receipts | 53 | 51 |
| Revenue | 1,886 | 1,960 |
| Available stock | 78 | 78 |
| Estimated one-hour offline net | 4,260 | 4,250 |

Run `godot --headless --fixed-fps 60 --script res://tools/route_benchmark.gd` on both revisions. A single deterministic run measures route and basket differences. It cannot establish a general revenue improvement. No economic parameters were adjusted.

**Performance.** [Windows measurements](visual/promenade-0413/desktop-profile.csv) cover each stage in overview with four employees, the existing customer cap and the rush event. On a GeForce RTX 4060 Ti, 1080 × 1920, 180 timed frames per stage after 30 warm-up frames, medians were 16.66–16.67 ms and p95 ranged from 16.85 to 17.17 ms. Stage five world draws rose from [447](visual/interior-0412/desktop-0412.csv) to 639 and texture memory rose from 89,873,565 to 93,620,391 bytes. The richer exterior costs more to draw. Device performance remains open.

**Android.** Debug build `org.marketrush.idleempire` 0.4.13 (13), arm64-v8a and x86_64, 89,644,247 bytes. Export, installed base and Windows Desktop copy of `market-rush-v0.4.13-beta.apk` shared SHA-256 `24c65daf36d1f018eed8ecceb86393823594b7e04034717cc3921e6a1f0189b9`. Local distribution only. Android 17 API 37, MarketRushQA x86_64, 2,048 MB requested RAM, host graphics, 720 × 1280 override and airplane mode. The update over 0.4.12 retained the existing shop. After one manual sale, Home, force-stop and restart, both slots retained one sale, 247 coins and Turkish. All five isolated stage saves loaded and retained their department count. The last stage started at 603 sales and ended at 609 including offline settlement. Both original emulator slots were restored byte for byte. [PSS snapshots](visual/promenade-0413/android.csv) ranged from 196,511 to 220,576 KiB in the five overviews. These short checks cannot rule out long-session memory pressure.

**Next.** Await owner review on the feature branch. Investigate overview batching and the existing memory and SwiftShader issues before a release. Physical phones, iOS, thermal stability and sustained mobile frame rate remain unverified.

# v0.4.12-beta · Supermarket interior and memory investigation

The eleven product IDs now use eight empty fixture designs plus separate receiving, checkout and pendant art. Product facings track the real stock of each cabinet. The bread display changes after the existing shelf upgrade. Cabinet cutaways, localized signs, floor finishes and a wider opening view preserve the five purchased cells and the v6 exterior. The v7 management sheets release hidden content. Character resources load on demand. Economy and AI tables, customer caps 5 / 7 / 9 / 11 / 13, the ten personalities and schema 4 are unchanged.

**Files.** `assets/premium/interior/`, `resources/characters/cast.tres`, gameplay scripts for avatar, wardrobe, fixture, stock and room, UI scripts for storefront, shop, management, office, journal and map, `project.godot`, `export_presets.cfg`, `tests/interior.gd`, `tools/{character_capture,interior_capture,interior_benchmark}.gd`, README, art and environment notes, [design system](INTERIOR_DESIGN_SYSTEM.md), [profiling](MEMORY_OPTIMIZATION.md) and [gameplay gallery](VISUAL_QA.md).

**Verification.** The baseline was 4,965 counted assertions in 14 suites including a separate playable shift. Final Godot 4.5.1 import and all 15 suites exited successfully. The final total was 6,186 counted assertions and zero failures. The additional interior suite contributed 1,221. The playable shift ran 245.2 simulated seconds, made its first sale after 10.77 seconds and recovered to ten sales after a further 64.6 seconds. The final verbose pass was clean. A prior intermittent engine shutdown warning remains under observation.

**Android debug delivery.** Package `org.marketrush.idleempire`, version 0.4.12 (12), arm64-v8a and x86_64, 88,925,353 bytes. The built APK, installed base APK and local Windows Desktop file `market-rush-v0.4.12-beta.apk` matched SHA-256 `63940af34d8a7ec9fbb1b5691ebef71e11c1b559b916febc6e348a501880186e`. Local delivery only. The upgrade ran over the earlier app and exercised the existing save. Five isolated stage saves, 10 menu cycles, two returns from Home and a five-minute staffed shop ran in airplane mode. ADB disconnected briefly. The same process continued and both slots retained 648 sales through a forced restart. Original AVD saves were restored and checked.

**Open.** Measured renderer texture savings on Windows did not translate into lower peak Android menu PSS. The original LOW_MEMORY issue needs further testing. The longer wall runs and bespoke signage remain visual gaps. Owner approval, physical-device validation, iOS and the prior software-renderer limitation are pending. Work stops on `feature/premium-asset-integration` before merge or publication.

# v0.4.11-beta · Illustrated management

The Team sheet combines hiring and training with real ranks, costs, requirements and performance. Upgrades use eight equipment illustrations. Market shows the purchased department footprint and eleven product licenses. The journal presents mission progress, reward actions and achievement tiers. Settings, cosmetics and the welcome-back receipt share the new layout. Transactions continue through the existing model and saves retain schema 4.

Changed files include `scripts/ui/{management_sheet,office,journal,department_plan,shop}.gd`, the management textures, shop localization, project/export versions, `tests/management_ui.gd` and `tools/management_capture.gd`. Actual captures and comparison images are in [visual QA](VISUAL_QA.md).

Godot 4.5.1 baseline passed 3,813 checks and the playable shift. The final 14 suites passed 4,965 checks and completed the 244.2-second simulated shift with zero failures. First sale took 10.77 simulated seconds. The new UI suite passed 1,062 checks. The expanded desktop render measured median 16.66 ms and p95 17.13 ms over 240 frames with five departments, 13 customers, four staff and a Friday rush.

Android debug package `org.marketrush.idleempire`, version 0.4.11 (11), 88,017,764 bytes. Build and Desktop SHA-256 both measured `a5548012fe8159419d9a5bcd48db8f51a91cac2bbd24f98b60b3e173806faeea`. Owner review and physical-device memory testing remain pending.

# v0.4.10-beta · Building, forecourt and UI corrections

Replaced the miniature facade with a continuous building around the actual sales floor. The entrance slides open for actors, front bays fade when necessary and new departments remove the former exterior. A dedicated northern service court, landscaped sidewalks, marked car park and cart corral now follow the purchased geometry. Hiring cards wrap to their content and the mission banner wraps within its allocated width in both languages. Development and review remain on `feature/premium-asset-integration`.

The baseline comprised 3,205 counted assertions plus the playable shift. The final 13 suites reported **3,813 passed assertions and zero failures**, including 548 in the new environment suite. The existing UI/map suite performs 60 extra boundary assertions against the split entrance. Both baseline and final shift tests made their first sale after 10.77 simulated seconds. Source changes cover the district and facade, layout walls, shopper routing, localized UI layout, export metadata, atlas builder, capture and tests. Schema 4 and the economy tables retain their prior values.

The Android debug package is `org.marketrush.idleempire`, version 0.4.10, code 10, arm64-v8a and x86_64. The build output, installed APK and Windows Desktop copy matched SHA-256 `8ee366f2484dabd3a3e2f7e261ecce40a7ab0b119374a74777c2e29cba61ee03` (87,417,782 bytes). The APK was delivered locally. Owner visual approval is pending. [Screenshots, video, profiling and limitations](VISUAL_QA.md) · [Implementation](ENVIRONMENT_ARCHITECTURE.md)

# v0.4.9-beta · Full-screen market and two-axis expansion

The owner review build is on feature/premium-asset-integration. The Godot world now fills the portrait surface. A shared department map drives the five shop floors, barriers, reservations' destinations, staff paths, checkout lanes and camera. Four illustrated buttons open the existing management systems. Source changes span scripts/ui, scripts/gameplay, scripts/ai and the lane-position helpers in scripts/economy/rules.gd. Inventory, merchandise prices, employment costs, personality probabilities, population caps, Black Friday rules and schema 4 remain compatible.

## Regression and pacing

Godot 4.5.1 ran all eleven baseline suites successfully before implementation. The final twelve suites completed with zero failures. Model and localization passed 940, management 181, retention 239, personality visits 35, studio 131, premium preview 441, departments 292, characters 175, customer art 369, rendered cards 30 and UI/map 372. This totals **3,205 counted checks**, plus the playable shift runner. That runner completed its first receipt in 10.77 simulated seconds. Existing department tests now assert the physical destination and projected map bounds of the redesigned floor.

| Fixed-seed simulation | v0.4.8 | v0.4.9 |
| --- | ---: | ---: |
| First sale / carry upgrade (seconds) | 10.23 / 71.15 | 10.23 / 71.15 |
| Cashier / stocker (seconds) | 186.63 / 186.65 | 186.63 / 186.65 |
| First expansion (seconds) | 509.15 | 509.15 |
| Receipts / wallet at first expansion | 111 / 26 | 111 / 26 |
| Five-department automated receipts over 450 seconds | 44 | 55 |
| Gross receipts during that run | 1,463 | 1,974 |
| Available shelf units at end | 74 | 79 |
| One-hour offline estimate from each ending inventory | 4,258 | 4,158 |

The early-game run used seed 17, full pace and rewards. The established-store benchmark used the same script, inventory, seed and four employees in both revisions. The shorter connections produced 11 more completed receipts in this sample. The offline estimates used the two resulting store states, which had different inventory and cash. No prices or reward formulas were tuned.

## Android delivery

The debug APK is 87,135,264 bytes, package org.marketrush.idleempire, version 0.4.9 (9), x86_64 and arm64-v8a. The build, installed base APK and Desktop copy matched SHA-256 `7dbcfe59164a32b77eb29412e229cddaecd01e6c90f88ba548eb9b731aeaf770`. Windows resolved the destination to `C:\Users\PC\Desktop\market-rush-v0.4.9-beta.apk`. Distribution is local.

Installed over the v0.4.8 QA shop with five departments, eleven products and four employees. The entire saved ledger compared equal immediately after the update. On the final restart the game retained cash, merchandise, department count, employees, upgrades, language, cosmetics and 1,932 receipts. The graphics-enabled emulator remained usable in airplane mode. Host GPU measurements, software rendering limitations, evidence and remaining physical-device checks are in [visual QA](VISUAL_QA.md).

The next step is owner visual approval. [Gameplay](visual/ui-map-049/gameplay.mp4) · [Store overview](visual/ui-map-049/after/overview.webp) · [Tall phone](visual/ui-map-049/android/tall-follow.webp)

# v0.4.8-beta · Ten customer looks

All ten existing personalities now load their v4 look through the cast registry when a shopper enters the store. Projected movement selects one of eight headings. Idle and moving poses share a ground anchor. Turning preserves walk phase, and reduced motion freezes the selected heading. Current saves keep the same personality IDs and schema. The approved future interface and two-dimensional store expansion requirements are in the [roadmap](ROADMAP.md).

All 10 previous suites passed on the v0.4.7 baseline. All 11 suites passed after integration. In addition to the 2,461 previously counted checks, 369 customer checks passed, for 2,830 counted assertions plus the successful playable shift. The earlier character suite explicitly exercises its legacy customer renderer when testing the old portrait. The new suite loads the ten packs through pooled shopper entry and tests their real direction mapping, feet, reduced motion, visit caps, expansion purchases and save round-trip. The five-wing test exercises cross-store automation; the renderer suite exercises a full Black Friday store.

The standard cap progresses through 5, 7, 9, 11 and 13 customers. Black Friday uses the current store cap. The existing 4.8-second base interval, traffic upgrades, reputation factor and 1.45 rush demand multiplier continue to drive arrivals. Comparison with commit `0e4b64e` confirmed no changes in AI, spawn code, event rules, economy, goods data, save logic or store scene.

The local debug APK `build/market-rush-v0.4.8-beta.apk` is 86,818,624 bytes. Package `org.marketrush.idleempire`, version 0.4.8 (8), arm64-v8a and x86_64. SHA-256 `cc63a38a2139e85afb5c09b57a2fd32a9c17b1ba49a567117c545839b04f480b`. The desktop copy matched this hash. [Gameplay video and Android verification](VISUAL_QA.md) · [Source validation and limitations](ASSET_VALIDATION.md)

Changes include the ten mobile atlases and look resources, cast mapping, look and avatar scripts, version metadata, import and capture tools, automated customer tests and approval gallery. The release stops at customer visual approval.

# v0.4.7-beta · Character approval build

Integrated the supplied player, four employee roles and event robot through the existing roster and SpriteFrames. Classic uses the new keeper. Earned outfits and customers continue through their previous renderer. Work, cargo, reservations, expansion and savings use the existing game model. Direction is measured after projection into the store view. The original source has no complete forward or diagonal walking cycles. [Clip coverage and provenance](ASSET_VALIDATION.md) · [Six-character comparison, video and device results](VISUAL_QA.md)

All 10 suites passed. The original 2,286 counted assertions passed, the new character suite added 175, and the playable shift finished with zero failures. The legacy stride test explicitly selects its original renderer so it continues testing the existing fallback. The new suite loads every packed character through its gameplay ID, checks atlas cells, pivots, projected headings, turning, cargo depth, work and reduced-motion playback. Five layouts, employee activity at the final checkout, model transactions, save restore and the rendered postcard suite also passed.

| Counted suites | Assertions |
| --- | ---: |
| Core / management / retention / visits | 937 / 181 / 239 / 35 |
| Polish / first-store preview / five departments | 131 / 441 / 292 |
| Rendered postcards / characters | 30 / 175 |
| Total | 2,461 |

Android package `org.marketrush.idleempire`, version 0.4.7 (7), arm64-v8a and x86_64. The local debug artifact `build/market-rush-v0.4.7-beta.apk` is 81,661,364 bytes. SHA-256 `d073c256fadeef8af4cc4ade5e7072f71ac419a54e355478d69ff7bbb604c9fe`. The desktop delivery copy matched its hash. Testing covered one x86_64 emulator. Visual approval for any further customer-art work is pending.

Changes include six character atlases under `assets/premium/characters`, six look resources and the existing cast registry under `resources/characters`, avatar playback, robot event rendering, fixture label depth, the storefront version label and export metadata. Source and QA tooling are in `tools/import_character_pack.py`, `tools/character_capture.gd` and `tests/characters.gd`. No archive or APK is stored in Git.

# v0.4.6-beta · Five-store premium conversion

All five store stages use the approved high-angle art. Eleven live product displays, shared checkout routing, a bounded follow camera, a pinch gesture and a numbered overview are playable. External directional character packs can now bind to the existing roster. The current cast ships with this beta. The economy, unlock order and save schema (4) carry forward. [Stage gallery and character authoring](PREMIUM_ASSET_INTEGRATION.md) · [Android results and profiling](VISUAL_QA.md)

| Godot test suite | Final run |
| --- | ---: |
| Core | 937 passed |
| Management | 181 passed |
| Retention | 239 passed |
| Customer visits | 35 passed |
| Polish | 131 passed |
| First-store preview | 441 passed |
| Department integration | 292 passed |
| Render and postcards | 30 passed |
| Playable shift | Passed, first sale in 10.77 simulated seconds |

Nine suites finished with zero failures. The eight counted suites cover 2,286 assertions. The previous 1,973 assertions passed before work started. The new department tests exposed a chocolate-shelf approach that overlapped a till clearance zone. Repositioning the rack restored the walking route. The tests also cover the fifth lane with a working cashier and a distant stocker, queue routing, all product fixtures, camera transforms, external frame clips, touch handling and save restoration. The seed-17 economy simulation at pace 1 with rewards reached the first sale at 10.23 s, carry upgrade at 71.15 s, cashier at 186.63 s and expansion at 509.15 s.

The Godot 4.5.1 debug export produced `build/market-rush-v0.4.6-beta.apk`, 80,061,306 bytes. Package `org.marketrush.idleempire`, version 0.4.6 (6), arm64-v8a and x86_64. SHA-256 `65fad02cf03abcf9a0564c57d6696e2430098bc186e3c2482e5e36c13a96cee2`. The APK was installed over 0.4.5 and exercised offline on an Android emulator. The binary is distributed locally. Physical mobile testing and fitting the forthcoming external character art are outstanding.

## Historical releases



# v0.4.5-beta · First supermarket at visual approval

The feature branch `feature/premium-asset-integration` starts at `0a0f170`. The preview integrates a projected first store, modular architecture, precise shelf stock, carried product stacks and a catalog with eleven sets of product art. Later-stage room conversion awaits visual approval. [Playable gallery and integration](PREMIUM_ASSET_INTEGRATION.md) · [Device verification](VISUAL_QA.md)

| Check | Baseline v0.4.0 | Final preview |
| --- | ---: | ---: |
| Model and localization | 916 passed | 916 passed |
| Playable shift | 0 failures | 0 failures, first receipt at 10.77 simulated seconds |
| Management | 181 passed | 181 passed |
| Retention | 239 passed | 239 passed |
| Personality visits | 35 passed | 35 passed |
| Studio | 131 passed | 131 passed |
| Rendered cards | 30 passed | 30 passed |
| Premium textures, exact stock, footprint, projection, transfers, checkout and old save | New suite | 441 passed |

The fixed-60-Hz economy driver with rewards, seed 17 and pace 1.0 recorded the first sale at 10.23 simulated seconds, first upgrade at 71.15, cashier at 186.63, stocker at 186.65 and expansion at 509.15. It finished with 111 receipts and 26 coins.

The local Android debug APK is `build/market-rush-v0.4.5-visual-preview.apk`, 79,703,265 bytes. SHA-256 is `799842e50fdf0fcb2071af93582bb6c1c06b7700b5c164ec6b150364a1639a9e`. The test build passed Android installation, save restoration, airplane-mode shopping, employee automation and restart on the host-GPU emulator.

Changes cover `assets/premium/`, the product catalog, world and actor presentation, fixture and stock rendering, related UI scripts, version metadata, two authoring and capture tools, `tests/preview.gd`, legacy save fixtures, source provenance and the screenshot gallery. Review the narrow dairy case at phone size and the opening between store styles before authorizing further conversion.

# Progress

## Milestone 4 · v0.4.0-beta · 8 December 2026

The beta integrates the new art through the live store, title screen, wardrobe, office, journal and seven story-card categories. The classic keeper has directional and action poses. A shared four-phase gait animates the cast. Collecting, restocking, scanning, expansion and reward collection have separate feedback. Version 4 saves persist earnable cosmetics, audio levels and quality settings.

| Changed area | Source |
| --- | --- |
| Startup, settings, management, journal and postcards | `scenes/main/start.tscn`, `scripts/ui/` |
| Interiors, characters, products, badges, icon and wordmark | `assets/art/`, `assets/brand/`, `assets/ui/`, `resources/products/catalog.json`, `scenes/world/store.tscn` |
| Game integration and event presentation | `scripts/gameplay/`, `scripts/ai/shopper.gd` |
| Save migration and cosmetic gates | `scripts/core/shop_save.gd`, `scripts/core/presentation.gd`, `scripts/economy/store.gd` |
| Audio, localization, exports | `assets/audio/`, `scripts/services/market_audio.gd`, `localization/`, `project.godot`, `export_presets.cfg` |
| Tests, art tools and evidence | `tests/polish.gd`, `tests/render.gd`, `tools/`, `docs/visual/`, `marketing/` |

### Automated results

| Suite | Result |
| --- | --- |
| Economy, inventory and localization | 916 passed |
| Management, saves and world automation | 181 passed |
| Retention, events and offline accounting | 239 passed |
| Personality visits | 35 checks passed |
| Studio, asset loading, navigation, accessibility and migration | 131 passed |
| Graphical store profile, seven rendered stories and PNG round trips | 30 passed |
| Playable shift | Zero failures. First sale in 10.77 simulated seconds, wallet 247. Recovered shift reached ten sales in another 65.3 simulated seconds. |

A fresh directory populated from the staged Git index imported successfully and repeated all seven suites. The 1,532 counted assertions passed, alongside the playable-shift run.

### Android package and observed behavior

The local debug APK is 75,093,504 bytes, version 0.4.0, code 4, package `org.marketrush.idleempire`. The manifest contains arm64-v8a and x86_64. Android build tools verified the v2 and v3 signatures. SHA-256 is `b0d2dfef6abb97beb285600d4312c700c072fb8ee902d463b59e1b57b89803c9`. The binary stays in the ignored build directory and the local desktop copy.

An existing version 3 Android save reopened with 801 coins, 197 sales, two wings, all four employees and both purchased upgrades. A pending offline receipt could be collected once. On a fresh shift, touchscreen pickup, shelf fill and checkout produced the first receipt. Staff training, a movement upgrade, new theme selection, language, motion and audio settings were exercised. Android resumed the store after Home and force-stop. A generated PNG opened in the native chooser in airplane mode.

[Visual comparison and iteration notes](VISUAL_QA.md) · [Device conditions and timing](QA.md) · [Art and audio provenance](ASSET_LICENSES.md)

The host-GPU Android build is playable. Software SwiftShader still produces a blank surface. Physical Android listening, haptics and thermal tests, and a signed iOS device run remain open release checks. Milestone 5 has not started.

## Milestone 3 · Retention · v0.3.0-alpha

The shift journal adds 20 missions and 48 collectible stamps. Tutorial steps observe actual movement, stock and checkout. Ten shopper profiles and ten events use the existing pool, reservation and payment systems. Reputation, statistics, local daily lists, preferences and active events survive restarts. A staffed store can earn up to eight hours of inventory-backed offline income. Seven postcard categories render locally at 1080 × 1920. Android opens its own share sheet after an explicit tap.

### Verification

Godot 4.5.1 started from a passing 0.2.0 baseline of 373 model and localization checks, 179 management checks and a playable shift with zero failures. The final suites produced the following results.

| Suite | Observed result |
| --- | --- |
| Model and EN/TR localization | 811 passed, 0 failed |
| Management and saves | 181 passed, 0 failed |
| Playable shift | First receipt at 10.77 simulated seconds, wallet 247, zero failures through 244.2 seconds |
| Retention | 239 passed, 0 failed, including failed writes, replay, clock rollback, time cap, migration, event conflicts and inventory bounds |
| Shopper visits | 35 checks, 0 failures across ten pooled personalities using the normal cashier |
| Graphical postcard and expanded store | 29 passed, 0 failed. All seven categories produced distinct PNGs at the requested resolution. |

A separate copy of the staged sources imported with an empty Godot cache and ran all five headless suites again. Each exited successfully without script or engine errors.

### Economy simulation

The keeper followed the real shop routes and purchased carry capacity, a cashier, a stocker and the east wing. The reward variant collected available mission and stamp rewards every ten simulated seconds. The prior milestone results below come from its recorded runs. The adjacent 0.3 columns compare runs with identical seeds and movement speeds. Times are in simulated seconds.

| Seed / movement speed | 0.2 wing | 0.3 first sale | First upgrade | First cashier | 0.3 wing without claims | 0.3 wing with claims | Claims by expansion |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 17 / 100% | 658.3 | 10.2 | 66.5 | 178.7 | 508.2 | 464.2 | 29 |
| 41 / 100% | 662.3 | 10.2 | 73.2 | 177.7 | 567.1 | 502.8 | 29 |
| 89 / 75% | 702.4 | 10.8 | 72.8 | 190.5 | 589.8 | 523.9 | 30 |

The first reward-enabled run on seed 17 reached expansion at 450 seconds. Raising the first wing price from 440 to 500 coins moved it to 464 seconds. The fastest case is still 16 seconds ahead of the original eight-minute target. All three first sales stayed under 11 seconds. These are scripted pacing measurements.

### Android and performance

The local Godot debug export is `build/market-rush-v0.3.0-alpha.apk`, 56,371,388 bytes, package `org.marketrush.idleempire`, version name 0.3.0 and code 3, arm64-v8a and x86_64. The installed base APK matched SHA-256 `3982AF8B0ACDF8377590DFCE872868E56E6669558108E9929E377D3FC16F3B6D`. The binary remains local.

An API 37 Pixel 7 emulator with 2 GB of guest RAM and host graphics upgraded over a real two-wing v0.2.0 save with four employees and 107 receipts. Its first pending slip recorded 27 customers, 279 coins in revenue, 27 in operating costs and 252 net. Claiming raised the wallet from 153 to 405 and receipts to 134. Force-stop and cold launch retained both values with an empty pending slip. On the final installed APK a second check took the wallet from 801 to 877 and receipts from 197 to 205. Reopening retained 877, 205 and an empty slip.

With airplane mode enabled, touch swipes on a fresh shift collected four loaves, filled the shelf and served the first customer for a 247-coin wallet. The installed app also advanced staff receipts, unlocked stamps, collected rewards, switched language and saved both reduced-motion settings. A live surprise delivery appeared. In a seeded event, approaching the escaped chicken completed the challenge. A postcard appeared in the Android chooser with its image thumbnail, and the share action was cancelled. The final APK also opened the Android chooser.

[First sale](m3-first-sale.png) · [Missions](m3-missions.png) · [Stamps in Turkish](m3-stamps.png) · [Welcome-back slip](m3-welcome.png) · [Chicken event](m3-chicken.png) · [Surprise delivery](m3-delivery.png) · [Postcard preview](m3-postcard.png)

The desktop Compatibility run with five wings, four employees, 13 shoppers and a Black Friday event sampled 240 rendered frames. The RTX 4060 Ti recorded 16.67 ms median and 17.71 ms p95. Android host-graphics memory samples during journal and sharing checks included 196,457 kB PSS and 298,728 kB RSS. A separate 2 GB emulator with Google SwiftShader displayed a single flat background color after dismissing the system overlay. Lower Compatibility light limits did not clear this failure. The earlier shader-link diagnostic is recorded below. [Related Godot issue](https://github.com/godotengine/godot/issues/109550)

### Source changes and remaining work

New runtime modules include shift_book.gd, offline_shift.gd, customer_types.gd, shift_events.gd, market_moment.gd, journal.gd, story_card.gd and card_export.gd. Existing checkout, save, AI, employee, floor, office and HUD scripts integrate them. Assets include an original chicken illustration, eight synthesized sound cues, the bilingual catalog and device screenshots. The export presets, project version, simulation tool and documentation were updated. The new suites are retention.gd, visits.gd and render.gd.

Physical Android frame times, thermal soak, tactile feedback and iOS export remain unverified. The earlier save format did not store historical revenue, profit or rare encounters, so those statistics start at migration. SwiftShader remains an open compatibility issue. The next milestone is visual and accessibility polish.

## Milestone 2 · Management

The store can now trade unattended with a cashier and a shelf stocker. Two additional roles prepay deliveries and boost work speed. Each of the four employees has three trainable ranks, a uniform, animated movement and exclusive task ownership. The Store office offers eight equipment tracks, product licenses, floor visits, language selection and reduced motion. Each of five connected stages adds a checkout and shopper capacity. Eleven products have physical receiving and shelf stations. Progress survives restarting the application.

**Implementation.** The main changes are in scripts/economy/store.gd and rules.gd, scripts/gameplay/employee.gd, tasks.gd, shop_world.gd, avatar.gd and fixture.gd, scripts/ai/aisles.gd and shopper.gd, scripts/core/shop_save.gd, and scripts/ui/office.gd and shop.gd. The main scene, renderer settings, export presets, bilingual catalog, four uniform illustrations and delivery crate art were updated. Tests live in tests/management.gd, tests/run.gd and tests/shift.gd. The configurable pacing driver is tools/simulate.gd.

### Tests and pacing

Before changes, the existing 187 assertions passed and the original playable shift finished without failures. The final Godot 4.5.1 import and headless runs produced these results. A separate clean copy of the staged sources reproduced all three passing suites without an existing Godot cache.

| Check | Observed result |
| --- | --- |
| Model, catalog and EN/TR translation rows | 373 assertions passed |
| Onboarding and playable shift | First sale at 10.77 simulated seconds, balance 247. Reached the ten-sale goal after abandonment and restocking. Zero failures in 244.8 simulated seconds. |
| Management and persistence | 179 assertions passed. Covered hiring/training, eight upgrade tracks, stale prices, operating float, reservations, simultaneous lanes, autonomous trade, warehouse and manager behavior, all eleven fixture pairs, five connected wings, migration, corrupted slots, interrupted temp writes, suspension, reconstruction and required UI keys. |

The first tuning pass gave the carry upgrade at 56.95 seconds and cashier at 137.27 seconds on seed 17. The equipment gate moved from 9 to 12 XP, the first staff gate from 24 to 36 XP and the cashier price from 185 to 285 coins. The table uses in-game seconds with an automated keeper following real paths. The player buys a carry upgrade, hires a cashier and stocker, then saves for the first wing.

| Seed / keeper pace | First sale | Carry upgrade | Cashier | Stocker | East wing |
| --- | ---: | ---: | ---: | ---: | ---: |
| 17 / 100% | 10.2 | 72.0 | 188.2 | 272.1 | 658.3 |
| 41 / 100% | 10.2 | 71.1 | 191.6 | 243.6 | 662.3 |
| 89 / 75% | 10.8 | 69.5 | 192.7 | 259.0 | 702.4 |

### Android and screenshots

Godot exported and verified the Android debug APK at `build/market-rush-v0.2.0-alpha.apk` (56,290,380 bytes). The package is org.marketrush.idleempire, versionName 0.2.0, versionCode 2, arm64-v8a and x86_64. SHA-256 is `224D81C6A911AAAA87C88F38F8B8096FDA8E283C231B13CFEB7AF9D93BAEF74F`. The APK is delivered locally.

On a disposable API 37 Pixel 7 emulator with 2 GB guest RAM, 1080 × 2400 resolution, host GPU and airplane mode, touch swipes completed an opening sale. A cold launch restored the 247-coin wallet and three loaves. A separate level-four QA fixture started with 63 sales and 1,450 coins. Through the office we hired three staff, bought carry capacity and walking shoes, opened the second wing and licensed eggs. The crew reached 95 receipts while the keeper was away. Backgrounding and force-stopping the app retained 338 coins, 95 XP, two wings, all three employees, both upgrades and the selected language. English and Turkish controls were checked on the emulator. On the final APK, the session reached level five, hired the manager through the office and enabled reduced motion. After another Home, force-stop and cold launch, the HUD showed the saved 163 coins and 107 receipts. All four staff were present.

[Employee office in Turkish](m2-team-tr.png) · [Equipment purchase in English](m2-upgrades-en.png) · [Trading in the new wing](m2-east-wing.png) · [Restored shift with four employees](m2-restored-store.png)

### Performance and open issues

The shop now renders at base resolution. The two viewports have 3D disabled, the office suspends shop rendering, shoppers and cargo sprites allocate on demand, and inactive actors avoid repeated drawing. Navigation rebakes on layout changes. A 2 GB host-GPU guest returned 127,746 kB total PSS and 184,908 kB RSS in the expanded shop. A separate sample just after cold-launching the four-employee shift reported 175,059 kB PSS and 274,936 kB RSS. Both are point-in-time emulator measurements.

The 2 GB SwiftShader test reproduced an Android low-memory process termination and GLES scene/canvas shader-link failures. Another run with the emulator's swangle option also reported the SwiftShader renderer, the 261 fragment-uniform limit and a blank shop. The same APK's shop rendered with host graphics on a 2 GB guest. Software-only emulator rendering remains an open compatibility issue. The engine project tracks the same log signature. [Godot issue 109550](https://github.com/godotengine/godot/issues/109550)

Physical Android frame times, thermal soak, iOS export and device verification remain open. During an abrupt kill ordinary transactions can roll back to the preceding five-second autosave. Saving settles in-flight goods back to receiving and starts fresh shopper visits. Next is Milestone 3, covering missions, events and single-claim offline rewards.

## Milestone 1 · Playable prototype

Implemented the Neighborhood Grocery shift, with a 250-coin wallet, two delivery stations, two eight-unit shelves, one attended checkout and a four-unit carry stack. Players use keyboard movement or a floating touchscreen joystick. The first-sale guide, visible carried goods, stock counts, queue indicator, receipt animation and ten-sale shift goal run in English and Turkish.

Shoppers enter from the doormat, reserve affordable goods, browse, collect, queue, pay and leave. A shared navigation grid routes around fixtures. The five-shopper default pool staggers decisions. Abandoning a basket returns its contents to deliveries at their original paid cost. The catalog validates eleven products. Bread and milk are available during this milestone.

### Verification

| Check | Observed result |
| --- | --- |
| Godot 4.5.1 stable import and startup | Imported the project and launched the main scene with the Compatibility renderer. No script parse errors. |
| Model and translations | 187 assertions passed, 0 failed. Covered purchase prices, capacity, ownership, reservations, queue order, repeated payment, returned goods, budget limits and both imported languages. |
| Headless playable shift | 0 failures over 245.0 simulated seconds in the final run. Keyboard input completed the first sale in 10.63 simulated seconds. Four loaves cost 8, the first receipt paid 5 and the wallet reached 247. |
| Recovery and progression | Walked away until unattended shoppers timed out. Restocked both products and reached ten paid baskets in another 64.6 simulated seconds. Checked bounded pool size, fixture collisions, touch finger ownership and locale switching. |
| Windows rendering | Inspected both languages and captured the running shop. A separate 720 × 1280 opening-scene sample on an RTX 4060 Ti reported five consecutive 60 FPS readings with V-sync. |
| Android export | Godot exported and verified a 56,231,199-byte debug APK with arm64-v8a and x86_64. Inspected its manifest and installed it on an Android API 37 Pixel 7 emulator. Package ID is org.marketrush.idleempire. |
| Android offline play | Cold-launched with airplane mode enabled. Tapped to Turkish and used touch swipes to buy four loaves, stock the shelf and collect a 5-coin receipt. Sent the app to background and hot-resumed the same process. Captured the Turkish receipt on the emulator. |

The debug APK SHA-256 is `6F68CA7986571CE0A493E47EF6D6B380942B4C5C50608B1B28235E1387577CC6`.

### Changed files

All project additions are under MarketRush.

| Directory | Files |
| --- | --- |
| Project root | project.godot, export_presets.cfg, AGENTS.md, README.md, .gitignore |
| docs | GAME_DESIGN.md, ARCHITECTURE.md, ROADMAP.md, PROGRESS.md, QA.md, first-shift.png, android-first-sale.png, .gdignore |
| scenes | main/shop.tscn, world/store.tscn, player/keeper.tscn, customers/shopper.tscn, objects/fixture.tscn |
| scripts | core/catalog.gd, economy/store.gd, ai/aisles.gd, ai/shopper.gd, gameplay/avatar.gd, gameplay/fixture.gd, gameplay/player.gd, gameplay/shop_world.gd, ui/shop.gd, ui/stick.gd, ui/theme.gd and their Godot UIDs |
| resources and localization | products/catalog.json, shop.csv, translation resources for en and tr |
| assets | Eleven product SVGs, the keeper and five shopper SVGs, two delivery crates, the shop floor, register and shelf, seven HUD SVGs and matching import settings |
| tests | run.gd, shift.gd, .gdignore |
| Local build output | build/market-rush.apk and its debug signature sidecar |

### Known limitations and next milestone

The process owns the current shift. Restarting creates a fresh store. Employee automation, upgrade purchases, campaign progression and durable saves are Milestone 2 work. The first-release acceptance criteria covering those systems remain open.

The first emulator configuration used a 2 GB guest and the SwiftShader software driver. It hit a shader uniform limit and Android terminated the process for low memory. The successful test used host graphics and a 6 GB guest. Godot logged a shader-cache recompile warning after the graphics change. Lower-memory devices, physical touch ergonomics, thermal performance and iOS export still require testing. The iOS preset has no signing team assigned.

**Next milestone:** implement hiring, exclusive staff tasks, shelf and checkout upgrades, unlocks, expansion and versioned save/load. Validate recovery from interrupted writes before building offline rewards.
