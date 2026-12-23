# v0.4.29-beta · Active fittings

[All 35 suites](metrics/fittings-0429/release-tests.csv) ran in Godot 4.5.1 after import. 11,877 existing checks plus 378 new checks passed without runner warnings or errors. The shift ran 246.1 simulated seconds with a first sale at 11.57 s. Use `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/fittings.gd` for resource reuse, row and alpha bounds, refits, stock deltas, calm belt, six-item scanner and packing alignment. See [capture conditions](VISUAL_QA.md).

MRCompare, Android API 37 x86_64, host GPU, 720 × 1280 override, airplane mode on, MemTotal 2,013,508 KiB. Confirmed the installed v0.4.28 hash and the same signer. The first ADB query failed during daemon startup. Rechecked the emulator identity before install -r. The cold app launch at emulator uptime 87.27 s opened the existing level 4 store with 561 coins. Four milk units cost 16. Touch pickup, restock and register sales brought the balance to 581. Home, force-stop and restart changed PID 8708 to 9373. Continue restored level 4 and 581. The process stayed alive after an ADB RUNNING_CRITICAL trim request. That request does not demonstrate real OS pressure or prove delivery of the warning to the engine.

Android reported shader cache recompilation on both launches. No physical device, SwiftShader, iOS or first 30 seconds of emulator boot tested. [PSS snapshots](metrics/fittings-0429/android-kib.csv).

**Local APK** `market-rush-v0.4.29-beta.apk`, 86,083,696 bytes, org.marketrush.idleempire 0.4.29 code 29. Release engine with debug signature, arm64-v8a and x86_64, vibration only. The installed, build and Windows Desktop SHA-256 values matched `798C7F5BAC780C4E8F5C7C695083FAC7595D983FDF64E9E6A9EFE3FD497412C8`. Desktop assembly MarketRush-Fittings-0.4.29.blend reopened from its source copy and matched SHA-256 `C4245F5CC8C4E27D62B7B118B32376AB955FA15A66BCEF88AEDB9887ACB284C1`. Neither file is distributed through Git.

# v0.4.28-beta · Architecture checks

Godot 4.5.1 stable import and [34 suites](metrics/architecture-0428/release-tests.csv) passed. 11,305 previous checks plus [572 new ones](../tests/architecture.gd) total 11,877. No runner errors or warnings. The shift completed 245.5 simulated seconds with a first sale at 11.57 s. Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/architecture.gd`. The test covers deferred loading, region separation, shared textures, construction across five stages, opening and closing, wind reset, calm mode, isolated stock and loading changes. Set MARKET_CAPTURE_DIR to an empty scratch directory and run tools/architecture_capture.gd with the same flags for controlled comparisons. [Blender and gameplay differences](VISUAL_QA.md).

**Android.** Release engine with local debug signing, package org.marketrush.idleempire, name 0.4.28, code 28, arm64-v8a and x86_64, only vibration permission. Verified signer continuity and previous installed hash before install -r on MRCompare API 37 x86_64, 2,013,508 KiB RAM, host graphics and 720 × 1280 override, airplane mode. Continued a level 4 store with 536 coins. Tapped the bread order from a four-item pickup to the rack and register. Moved with the joystick to open and leave the entrance. After Home and force-stop a fresh process resumed at level 4 with 561 coins. Android logged a shader cache recompile warning. Cold app launch at emulator uptime 72.76 seconds does not test pressure in the first 30 seconds. Physical phones, iOS and SwiftShader untested.

Desktop, build and installed APK matched SHA-256 `5EC8540A93F8783A9E780A61719466EAF9BE38A8BDD3302156DBB50574F56C5C`. Build size 86,231,152 bytes. Reopened the desktop Blender file in 5.3.1 with both scenes, packed typeface and its license.

# v0.4.27-beta · Customer expressions

Godot 4.5.1 stable import and [33 suites](metrics/blender-0427/release-tests.csv) passed 11,305 checks including 124 in `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/expressions.gd`. The shift reported a first sale at 11.57 simulated seconds. Set MARKET_CAPTURE_DIR to an empty directory for tools/expression_capture.gd with the same flags and append `-- --film` to save 360 frames. [Visual review](VISUAL_QA.md).

**Android.** Local debug-signed 4.5.1 release engine, org.marketrush.idleempire 0.4.27 (27), arm64-v8a and x86_64, vibration permission only. The installed 0.4.26 hash matched the old desktop build. Verified the same signer and installed with -r on MRCompare API 37 x86_64, 2 GiB, 720 × 1280, host GPU, airplane mode. The existing level 4 shop opened with 520 coins. Tapped milk receiving, shelf and checkout. [Two distinct faces leaving the till](visual/blender-0427/android.png). After Home and force-stop a new process resumed at level 4 with 536 coins. Build, installed base and Desktop SHA-256 all matched `A7412175F452BDA00D20019650C5A4B5CABD946F5D94A60CED8CDC3AC17F7B3D`.

[Three samples per phase](metrics/blender-0427/android-kib.csv) gave median PSS 160.17 MiB after sales and 153.12 MiB after restart. The single lazy 640 × 256 sheet costs 640 KiB raw RGBA8 with no mipmaps. No live 3D renderer or per-shopper textures. No inference of PSS savings across different scenes. The emulator logged a shader cache recompile on launch. Boot-time memory pressure remains untested here (app launched at uptime 69 seconds). No physical device or iOS test.

# v0.4.26-beta · Compact HUD checks

**Results.** Imported with Godot 4.5.1 stable and ran [32 suites](metrics/hud-0426/release-tests.csv), 11,181 checks, zero failures. None of the 31 older suites lost checks. The localization suite gained 66 and [compact_hud](../tests/compact_hud.gd) added 321. First sale took 11.57 simulated seconds in the playable shift and 11.03 seconds with three taps. The shift completed 246.8 simulated seconds.

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/compact_hud.gd`. The new suite checks English and Turkish, 720 × 1280, 1080 × 1920 and 1080 × 2400, simulated insets, all 20 mission summaries, ten event explanations, input during a notice, overview, Back, journal, timeout, reduced motion and no automatic payout. For paired captures set `MARKET_CAPTURE_DIR` to an empty scratch directory and run `tools/hud_focus_capture.gd` with the same render and clock flags. [Visual comparison](VISUAL_QA.md).

**Local Android build.** `org.marketrush.idleempire`, 0.4.26 (26), arm64-v8a and x86_64, 85,497,174 bytes. APK verification checked v2 and v3, the prior signer, both translation files and compiled GoalCard. Only the vibrate permission was requested. The initial editor Java path was empty and the fallback signer differed from the installed build. Re-exported using the Android Studio runtime and existing matching debug key with the 4.5.1 release engine. Restored local editor settings and project export overrides. The mismatched package was never installed or delivered.

**Emulator.** MRCompare API 37 x86_64, 2,013,508 KiB RAM, host GPU, 720 × 1280 override, airplane mode on throughout. Verified the installed 0.4.25 hash first. Used install -r. Launch at 70.21 s emulator uptime showed the Turkish Continue screen. Level 4 and 490 coins survived the update. Opened and closed the goal, tapped the event timer and tapped the milk request during the event notice. Followed the same order shortcut to receiving, shelf and till. Four sales later the shop had 520 coins. Tapped goal → gold row → Missions, returned using Android Back, switched to English and back to Turkish. Home, force-stop, restart and Continue showed 520 coins, level 4 and 21 ready rewards in a new process. [Captures](VISUAL_QA.md) · [Memory](MEMORY_OPTIMIZATION.md).

Build, installed base APK and verified Windows Desktop copy of `market-rush-v0.4.26-beta.apk` all matched SHA-256 `A2E17C552AEE84076E4D514FB4B4F94DDBD9579221F2A6D26B81B47AB6A4894C`. Both launches logged a cached shader recompile warning and rendered successfully. The early emulator boot pressure reported below remains open. No physical phone, iOS, SwiftShader or first-seconds-of-boot result for this build.

# v0.4.25-beta · Lighting validation

**Test results.** The local test runner executed [31 suites](metrics/light-0425/release-tests.csv) after a Godot 4.5.1 stable import. All 10,584 previous checks and [210 new ones](../tests/light.gd) passed. The shift ran 246.1 simulated seconds with no failures and a first sale at 11.57 seconds. Three taps took 11.03 seconds. The new test uses `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/light.gd`. It covers deferred textures, actual exterior window counts as all five departments connect, light/stock ordering, shared texture references, bakery upgrade alignment, the discount override, power outage, reduced motion, clock wrap and unchanged ledger snapshots.

Set `MARKET_CAPTURE_DIR` to a scratch directory and run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/light_capture.gd`. Append `-- --film` for the 240 stills. Encode at 30 fps. [Visual review and limitations](VISUAL_QA.md).

**Android.** Local APK from the Godot 4.5.1 Android release template using the debug export preset, package `org.marketrush.idleempire`, name 0.4.25, code 25, arm64-v8a and x86_64. Confirmed the previous signing identity, v2 and v3 verification, compiled lighting script and both translations. Only vibration was requested. Checked the installed 0.4.24 hash before upgrading with `install -r`. MRCompare ran API 37 x86_64 with host graphics, 2,013,508 KiB RAM, 720 × 1280 override and airplane mode.

**Open issue during emulator boot.** The 0.4.24 control launched at 21.42 s uptime. Android terminated the foreground process at 218,736 KiB RSS after graphics initialization. The 0.4.25 run launched at 22.48 s uptime just after the update. Android terminated the first process at 160,912 KiB before it logged an engine version, then the OS retry at 194,984 KiB just after that log. In both tests the system low memory killer reported a breached minimum watermark. The log windows included 93 and 95 kill records across the system respectively. The runs include different installation work and cannot establish a difference in launch reliability. Deferring two small textures reduces title dependencies but does not resolve that pressure. The next manual launch at 39.23 s uptime succeeded. Cached shader recompilation warnings remain. No physical phone or iOS tests.

**Offline smoke test.** The [restored store](visual/light-0425/android-entry.webp) had 466 coins and level 3. Taps transferred four bread units to the [rack](visual/light-0425/android-restock.webp) and served four sales. The [resulting shop](visual/light-0425/android-paid.webp) had 486 coins and level 4. Swipe input changed the follow camera view. The clock ran normally through [19:00](visual/light-0425/android-evening.webp) and [23:06](visual/light-0425/android-dark.webp). By [midnight](visual/light-0425/android-midnight.webp) the balance was 490. Home, force-stop, relaunch and Continue [restored level 4 with 490](visual/light-0425/android-resume.webp) at 00:24 in a new process. No fatal exception or GDScript error appeared in the sampled gameplay logs.

**Short emulator samples.** [Three PSS samples per phase](metrics/light-0425/android-kib.csv) gave medians of 146.21 MiB on the title, 125.18 on entry, 115.32 after play, 105.79 at night and 150.29 after restart. Swap and residency varied. [SurfaceFlinger presentation intervals](metrics/light-0425/presentation.csv) use positive, non-pending actual present timestamps of the game's BLAST surface. Each window contains 62 intervals. Median / p95 in milliseconds were 16.72 / 18.39 during the day, 16.67 / 20.01 at 19:00 and 16.55 / 22.71 at 23:06. Medians average the middle two samples. These are approximately one-second presentation samples on the host-backed emulator and cannot establish sustained phone FPS.

# v0.4.24-beta · Manual Android and rendering checks

Godot 4.5.1 stable import and [30 suites](metrics/bays-0424/release-tests.csv) passed. The prior 10,297 checks were retained, [bays](../tests/bays.gd) adds 284 and the planner adds three. Total 10,584. The shift completed 246.8 simulated seconds without failure. First sale at 11.57 s in the shift and 11.03 s with three taps. Use the listed renderer and clock per suite. The new command is `godot --headless --fixed-fps 60 --script res://tests/bays.gd`. To capture the review, set `MARKET_CAPTURE_DIR` and run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/bay_capture.gd`.

**Android package.** 4.5.1 release engine via local debug export, version 0.4.24 (24), package `org.marketrush.idleempire`, arm64-v8a and x86_64. Verified v2 and v3 signatures, same signing identity as 0.4.23, compiled script and imported sheet in the APK, both translations, vibration permission only. Updated in place with `install -r` on MRCompare after checking the installed 0.4.23 hash. The exported file, installed base and Desktop copy match the hash in [progress](PROGRESS.md).

**Observed in airplane mode.** API 37 x86_64, 2 GB RAM, host graphics, 720 × 1280. The [saved game](visual/bays-0424/android-entry.webp) opened with 434 coins, four milk units and level 3. Taps [filled the cooler](visual/bays-0424/stocking.webp) and [served customers](visual/bays-0424/payment.webp). Four discounted milk units paid 7 each. Home, force-stop and three consecutive launches [retained 462 coins](visual/bays-0424/restart-1.webp) until the [night discount finished](visual/bays-0424/restart-3.webp) and the balance reached 466. No physical device or iOS run.

**Open cold-start failure.** Two of seven launch attempts ended before the title. Android exit history reported LOW_MEMORY at 187 MB RSS on first launch after update. Rebooting MRCompare and launching at 20.17 s uptime reproduced the kill at 184 MB RSS. Retrying at 44.89 s reached the title, then [the same level and 466 coins](visual/bays-0424/settled-shop.webp). Timing is observational. No comparison with the prior build under identical boot pressure was run. The title defers building the store. No evidence isolates the cause to any single texture. Shader cache recompilation warnings persist. [Memory observations](MEMORY_OPTIMIZATION.md).

# QA

## v0.4.23-beta · Baskets, rack transfers and checkout

- The final Godot 4.5.1 stable import and [all 29 suites](metrics/parcels-0423/release-tests.csv) passed. The 28 prior suites retained 10,080 checks. The new [parcel suite](../tests/parcel_motion.gd) added 217 for a total of 10,297, with zero failures. The separate simulated shift ran 247.5 seconds, with the first sale after 11.57 seconds. The three-tap test reported 11.03 seconds. Use the same flags as the previous release. The new suite uses `godot --headless --fixed-fps 60 --script res://tests/parcel_motion.gd`.
- Six initial reduced-motion checks caught a precision bug. A packed single-precision age could stay below the end time and leave a settled item at foreground depth. The final state now has an exactly representable sentinel. Tests cover the six crew poses, depth on turns, all eleven products, 12-unit loads, a mid-flight collection, a shelf upgrade, a staff batch, independent lanes, a moved register, an abandoned order, same-tick service and snapshot refunds.
- To reproduce the Windows film, set `MARKET_CAPTURE_DIR` to an empty scratch directory and run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/parcel_capture.gd`. The [script](../tools/parcel_capture.gd) passes an empty save prefix. See [visual QA](VISUAL_QA.md) for setup details.
- The local APK used the 4.5.1 Android release engine, local signing identity, package `org.marketrush.idleempire`, Android version 0.4.23, code 23, minimum API 24, target 35. Verified v2 and v3 signing, both native libraries, both translations, new scripts and exclusion of development directories. Only the vibration permission was requested.
- Updated the installed 0.4.22 APK in place with install -r. MRCompare ran Android API 37 x86_64 with 2 GB RAM, host graphics, airplane mode and a 720 × 1280 display override. The first screen showed level 3, four milk units, 412 coins, six regulars and 14 repeats. Touches triggered stocking, checkout and new pickups. Four milk sales moved the wallet to 448 before further play. Home, force-stop and relaunch changed the process ID. The wallet held 434 coins and four milk units on both sides of restart. The board showed six regulars and 15 repeat visits after restart. Both processes logged a cached shader recompilation warning. No script errors or fatal exception were observed. Physical phone and iOS validation remain open.

## v0.4.22-beta · Crew movement, 15 December 2026

- Godot 4.5.1 stable. The 27-suite baseline passed 9,957 checks. The [final run](metrics/motion-0422/release-tests.csv) passed 28 suites with 10,080 checks and zero failures. Nine suites used Compatibility rendering. The playable shift reports success separately after 246.1 simulated seconds. First sale at 11.57 seconds and 11.03 seconds in the three-tap run.
- Run `godot --headless --fixed-fps 60 --script res://tests/crew_motion.gd` after import. The 123 checks exercise six sets of joints, pivots, blinking, distance-based footwork, profile reuse, task poses, scanner ownership, the paid gesture, outfits and reduced motion. For the full suite use the backend and clock columns as in the previous run below.
- Set `MARKET_CAPTURE_DIR` to a fresh temporary output directory. Use `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/character_capture.gd` for the game frames. See [visual review](VISUAL_QA.md) for the seeded setup and remaining issues.
- Checked APK v2 and v3 signing schemes, same signing identity as 0.4.21, minimum API 24, target 35 and only VIBRATE permission. Updated MRCompare in place using install -r. Android API 37, x86_64, 2 GB, 720 × 1280 override, airplane mode on. Started with a level 3 shop, 400 coins, 5 regulars and 11 repeat visits. Used touch to collect, stock, serve and collect again. Balance went to 420 then 408. After Home, force-stop and launch in a new process the shop showed 408 coins, four milk units, six regulars and 14 repeat visits. Both launches logged a cached shader recompilation warning. No Godot script error or Android fatal exception in the two process logs. No phone or iOS run.

## v0.4.21-beta · Local package, 15 December 2026

- Import with Godot 4.5.1 stable. The [per-suite results](metrics/neighborhood-0421/release-tests.csv) name the runner and timing for every top-level test script. Use `--rendering-method gl_compatibility` for compatibility rows and `--headless` otherwise. Add `--fixed-fps 60` for fixed60, then `--script res://tests/<suite>.gd`. The final run passed 27 suites, 9,957 counted checks, zero failures. The shift reports completion separately. It ended at 246.8 simulated seconds and reached ten sales 65.1 seconds after restoration.
- During earlier runs two graphical tests intermittently reported retained Ogg playback resources on exit. The [teardown helper](../tests/fixtures/shop_teardown.gd) follows weak references while the driver drains after scene deletion. It allows at least 100 ms on a real display and fails at 1.5 s. Eight consecutive verbose runs of each affected suite exited cleanly. The game still plays audio. An untyped layout-test local also failed parsing once and was corrected to `Button` before the full rerun.
- Android used a 2 GiB MRCompare API 37 x86_64 emulator, 720 × 1280, host graphics and airplane mode. On a cold emulator boot Android killed the old 0.4.20 process under memory pressure. Once boot completed the old package opened the saved shop. Install 0.4.21 over it using `adb -s <emulator> install -r`. All candidates used the same signing identity and retained app data. The first upgrade kept level 1, 299 coins, four carried bread and the relocated shelf. Eleven earlier sales stayed anonymous. Only new paid visits contributed to the board.
- The first Android editor test logged `can_process` on a detached node. Delaying hardware Back alone did not fix it. Sampling logcat before and after each action isolated the error to replacing controls during touch dispatch, including Product and Layout tabs and the editor close button. The final rerun covered both tabs, three entries to the editor, two Back requests and one red close button. A swipe starting on a portrait card also reached the daily report. The report and tabs opened with no detached controls. Host OpenGL warned that the cached shader had to be recompiled on launch. No run-time script or fatal error appeared in the tested flows.
- The delivered application advanced from 396 coins at level 2 to 400 at level 3 through normal gameplay. It recorded two further paid returns. After switching to English and back, opening page two, pressing Home, force-stopping the application and relaunching with a new process, the player still had 400 coins, level 3, five regulars, eleven returns and 46/100 reputation (35 service + 11 loyalty). The restored floor retained the edited shelf and the running event. [Screenshots](VISUAL_QA.md) and [process memory](MEMORY_OPTIMIZATION.md).
- The test APK uses the Godot 4.5.1 release engine with local debug signing, following the previous memory protocol. The template override was temporary. `aapt` verified `org.marketrush.idleempire`, version 0.4.21, code 21, API 24 minimum, target 35, arm64-v8a and x86_64, vibration permission and no internet permission. `apksigner` verified v2 and v3 signatures with the 0.4.20 certificate. Development folders were absent. See [local delivery](PROGRESS.md) for the verified digest. No physical phone, signing for distribution or iOS build.

## v0.4.21 · Verifying low-memory rendering

Use the Godot 4.5.1 editor executable and import first. These probes use isolated ledgers. Do not add `--fixed-fps` to wall-clock benchmarks.

~~~text
godot --headless --fixed-fps 60 --script res://tests/memory.gd
godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/environment.gd
godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/live_floor.gd
godot --headless --fixed-fps 60 --script res://tests/promenade.gd
godot --rendering-method gl_compatibility --script res://tools/neighborhood_benchmark.gd
godot --rendering-method gl_compatibility --script res://tools/neighborhood_benchmark.gd -- --low
~~~

Require live road readback on all four sides of a five-department shop. A headless run skips the pixel comparisons. Check both direct shop entry and title → Continue. The title starts small, but the first rendered floor must preserve gesture targets and bubble placement. For each of two journal visits verify the active tab has art, closing releases the menu textures and reopening restores them. Check the [memory report and raw measurements](MEMORY_OPTIMIZATION.md) for the Android comparison protocol. Use an emulator by explicit serial, preserve app data and verify each installed hash. After Godot imports or exports, wait for the emulator to reappear in ADB before sampling.

## v0.4.21-beta · Local visit history

Run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tests/neighborhood_ui.gd`. Check both the stars and Journal → Records, a first visit, a repeat order, the last actual item after substitution, the receipt count, urgent stock requests, hiding bubbles in overview and a mid-trip language switch. The second scenario uses synthetic history for all 20 identities to verify paging in both languages. It checks all register shortcuts, named progress bars, disabled motion, separate clock and rating hit targets, the retained daily report and releasing portrait textures.

To reproduce the [gameplay captures](VISUAL_QA.md), set `MARKET_CAPTURE_DIR` to a temporary folder and run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/neighborhood_capture.gd`. The tool never opens a player save. It starts a cashier-equipped test store with 60 prior anonymous sales. New receipts come from the live simulation.

Run `godot --headless --fixed-fps 60 --script res://tests/neighborhood.gd`. The recovery case starts with two returning customers, drives service down through delays and walkouts, then completes 25 good purchases. The permanent portion should survive the decline. A separate pair of stores processes the same 60 receipts with and without attributed identities. Star and effective reputation must match after every payment. All save fields except the timestamp and visit history must match. Restart tests cover a legacy store, invalid history, an invalid service rating, interrupted offline settlement, refused writes, a backward clock, a claimed reward and the next live receipt.

Run `godot --headless --fixed-fps 60 --script res://tests/regulars.gd` for arrival, checkout and pool reuse. Fixed examples cover simultaneous customers, substitutions, duplicate service, a receipt callback attempting a second payment, queue timeout, a forced pool return, a new actor returning with the same identity and restoring a save with shoppers on the floor. Paired random streams check that history preserves demand and budgets. The final seed-17 scenario lets the regular spawner, navigation, shelf collection and staffed checkout run until a second paid trip or 120 simulated seconds. Its test scene disables normal saves. Restart checks use a separate temporary file.

Run `godot --headless --fixed-fps 60 --script res://tests/visits.gd` for one real cashier receipt per personality, including special guests and multi-item baskets. Each receipt should produce one visit.

After importing the project, run `godot --headless --fixed-fps 60 --script res://tests/visit_book.gd` alongside the previous suites. The test uses a private temporary save folder. It exercises anonymous gaps, identity separation, stale sale rejection, detached snapshots, malformed values, long histories, upgrades from schemas 1–4, a newer corrupted slot with a valid digest, interrupted writes and offline settlement without invented visits. The 50,000 writes directly exercise the data model. Live shopping and payment integration are tracked separately.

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
