# 0.4.29 · Shelf and register memory

Blender bakes each model independently. The product layer reuses the same cooler for milk, eggs, water and juice. Both quality levels load identical lossless textures with no mip chain. Individual resources keep late departments out of the opening store. The nine RGBA8 rectangles total 2,612,564 bytes versus 2,739,600 previously, a 4.6% reduction. This sum includes both bakery variants. Some cabinets grew taller. WebP files grew on disk. Alpha and all visible RGB samples matched the Blender PNGs. Asset widths are 267–300 px. Normal stock changes only visit the changed slots. Cached labels avoid formatting on unrelated ledger updates. The belt adds no separate timer or frame textures. Calm scans reuse parked drawings.

[Current benchmark](metrics/fittings-0429/stress.csv) and [0.4.28 baseline](metrics/architecture-0428/stress.csv) use Windows, RTX 4060 Ti, Godot 4.5.1 Compatibility, 720 × 1600, five departments, four employees, 13 shoppers and Black Friday. No fixed FPS. Texture usage dropped by 219,980 bytes at all four samples. Standard follow static memory rose by 93,392 bytes. Overview peak calls rose by four.

| Mode | Frames | Median / p95 ms | Peak calls | Texture bytes |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.654 / 17.101 | 414 | 52,046,039 |
| Standard overview | 120 | 16.673 / 17.295 | 700 | 53,358,669 |
| Low follow | 240 | 33.310 / 34.214 | 415 | 53,664,507 |
| Low overview | 120 | 33.295 / 34.064 | 726 | 54,727,215 |

[Android median PSS](metrics/fittings-0429/android-kib.csv) across three samples per phase was 163.50 MiB during milk checkout, 156.92 MiB after the sale, 148.27 MiB on restart and 149.94 MiB following a trim request. [Previous bread run](metrics/architecture-0428/android-kib.csv) measured 154.91 MiB at checkout and 152.57 MiB after restart. Different items, events, customers and caches limit comparisons. Total memory savings on a phone remain unverified.

# 0.4.28 · Blender modules

The 1024 × 640 RGBA8 page costs 2.5 MiB without mipmaps. It loads on shop entry and all purchased departments reuse the same page. Wind samples at most 20 Hz (10 Hz low), skipping trees outside a padded camera rectangle. Trees retain the original contact point. Door drawing invalidates only when the opening fraction changes. The Blender scene stays outside the build.

[Desktop benchmark](metrics/architecture-0428/stress.csv). Godot 4.5.1 Compatibility on Windows, RTX 4060 Ti, 720 × 1600, five departments, four employees, 13 customers and Black Friday. No fixed FPS. [0.4.26 comparison](metrics/hud-0426/stress.csv) predates both the expressions and building sheets. Standard overview peak calls fell from 795 to 696 while texture bytes rose from 50,192,240 to 53,578,649. These are separate runs over two releases, so the difference cannot be attributed to one change alone.

| Mode | Frames | Median / p95 ms | Peak calls | Texture bytes |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.657 / 17.275 | 414 | 52,266,019 |
| Standard overview | 120 | 16.685 / 17.528 | 696 | 53,578,649 |
| Low follow | 240 | 33.260 / 34.871 | 415 | 53,884,487 |
| Low overview | 120 | 33.371 / 34.406 | 722 | 54,947,195 |

[Three Android dumpsys samples per phase](metrics/architecture-0428/android-kib.csv). Median PSS on the 2 GiB MRCompare emulator was 154.91 MiB at checkout and 152.57 MiB after restart. Different activity and cache conditions preclude inferring a device memory saving. [Validation limits](QA.md).

# v0.4.26 · Compact HUD

The new goal card borrows the existing guide and gift artwork. It reuses the same controls, recomputes type size on content or width changes, and runs a timer only while the detail is open. The order slot and the floating feedback layer use the same measured coordinates. Textures and render resolution are unchanged.

[Desktop results](metrics/hud-0426/stress.csv) · [Previous runs](metrics/light-0425/stress.csv). Godot 4.5.1 Compatibility, Windows, RTX 4060 Ti, 720 × 1600, batch 4096, 5 departments, 13 customers, 4 employees and Black Friday. The daytime benchmark uses real frame time with a 60 or 30 FPS cap.

| Mode | Frames | Median / p95 ms | Peak calls | Texture bytes |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.665 / 17.231 | 421 | 48,879,610 |
| Standard overview | 120 | 16.664 / 17.537 | 795 | 50,192,240 |
| Low follow | 240 | 33.322 / 34.756 | 422 | 49,872,986 |
| Low overview | 120 | 33.321 / 34.304 | 820 | 50,686,974 |

The four texture counters matched 0.4.25 exactly. Each peak call count grew by two. Standard follow static bytes increased from 58,890,352 to 59,296,040 (roughly 396 KiB). These observations cover individual runs. They do not establish a memory saving or sustained handset frame rates.

**Android.** [Three dumpsys samples per screen](metrics/hud-0426/android-kib.csv). Median PSS in MiB on the 2 GiB host-backed MRCompare emulator was 142.36 at title, 143.53 on entry, 152.78 in play and 153.52 after restart. System cache, swap and shop conditions differ across runs. [SurfaceFlinger actual presentation intervals](metrics/hud-0426/presentation.csv) from the game SurfaceView show a median / p95 of 16.657 / 17.801 ms in play (62 intervals) and 16.733 / 17.743 ms after returning from the journal and language switch (63 intervals). Only positive, nonpending present timestamps were used. These are approximately one-second windows. Both launches recompiled a cached shader. [Boot and device limits](QA.md).

# v0.4.25 · Window and cabinet lighting, 20 December 2026

[Daytime benchmark](metrics/light-0425/stress.csv) · [Night benchmark](metrics/light-0425/night.csv) · [0.4.24 reference](metrics/bays-0424/stress.csv)

Windows, RTX 4060 Ti, Godot 4.5.1 Compatibility at 720 × 1600, item buffer 4096. Four independent runs of `tools/neighborhood_benchmark.gd` without fixed FPS, each with five departments, four employees, 13 customers and Black Friday. Pass `-- --low` for low mode. Adding `--after-dark` to the user arguments sets the clock to tick 184 and samples the two camera modes in full night lighting.

| Mode | Frames | Day median / p95 ms | Night median / p95 ms | Peak calls day / night |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.658 / 17.157 | 16.656 / 17.117 | 419 / 524 |
| Standard overview | 120 | 16.674 / 17.403 | 16.669 / 17.491 | 793 / 917 |
| Low follow | 240 | 33.323 / 34.428 | 33.340 / 34.282 | 420 / 523 |
| Low overview | 120 | 33.337 / 34.267 | 33.376 / 34.136 | 818 / 942 |

Standard daylight follow texture memory grew 5,462 bytes to 48,879,610. Static memory grew 701,884 bytes. Peak draw calls fell from 425 to 419 in that view but grew from 772 to 793 in overview. Night adds lamp and spill draws to the existing street lighting. The highest count was 942 in low overview. These capped desktop samples cannot establish mobile headroom.

Only the visible shop needs the 32 × 64 LA8 beam mask. Its 4 KiB base image is shared across windows, with a soft lateral ramp and a distance fade. The lighting uses cached draw commands, the existing 10 Hz sky update, lamp gradient and shadow texture. No per-fixture processing clocks or extra render targets. Both tiers retain full-size art. The main menu now defers two previously preloaded gameplay textures. See [device observations](QA.md) for the separate cold-boot memory issue.

# v0.4.24 · Department materials, 20 December 2026

[Five-wing benchmark](metrics/bays-0424/stress.csv) · [Previous run](metrics/parcels-0423/stress.csv) · [MRCompare KiB samples](metrics/bays-0424/android-kib.csv)

Windows, RTX 4060 Ti, Godot 4.5.1 Compatibility at 720 × 1600, item buffer 4096. One pass per tier of `tools/neighborhood_benchmark.gd` with four employees, 13 customers and Black Friday. No fixed simulation clock in these runs.

| Mode | Frames | Median ms | p95 ms | Peak calls | Prior peak |
| --- | ---: | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.661 | 17.048 | 425 | 449 |
| Standard overview | 120 | 16.675 | 17.402 | 772 | 773 |
| Low follow | 240 | 33.340 | 34.362 | 426 | 450 |
| Low overview | 120 | 33.356 | 34.225 | 797 | 798 |

Standard follow texture bytes grew from 47,428,242 to 48,874,148 (+1.38 MiB). The 1040 × 344 shared sheet occupies 1,431,040 RGBA bytes without mipmaps. It loads when fixtures are created. The title defers the floor. Static regions use the renderer's normal culling and no new process callback, material shader or viewport. Both tiers keep the same drawings. The old floor patches and receiving strip were retired.

Android API 37 x86_64, 2,013,508 KiB reported RAM, MRCompare at 720 × 1280. Android killed the first launch for low memory with 187 MB RSS reported in process exit history. For the next launch, median total PSS of three samples was 109.75 MiB on the title, 118.68 in the shop and 128.62 after play. The latter two had more than 20 MiB swap PSS. The three later starts measured 147.21, 148.28 and 150.21 MiB in the shop. Pressure and swap varied between runs. These figures do not establish a memory saving over 0.4.23 or predict physical phone FPS. See [Android checks](QA.md).

# v0.4.23 · Product handling, 15 December 2026

The basket reuses the existing art with two texture draws plus visible units. Units come from each avatar's reusable pool. Hidden sprites relinquish their texture, and the memory warning hook also releases cached product references. A moving product occupies its actual rack facing. Each rack stops its animation clock after the last landing. Each belt draws from borrowed textures and clears them with its ticket. No additional image sheet or viewport.

[Full shop benchmark](metrics/parcels-0423/stress.csv) · [Previous run](metrics/motion-0422/stress.csv) · [Android samples in KiB](metrics/parcels-0423/release-android-kib.csv)

| Mode | Frames | Median ms | p95 ms | Peak calls |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 240 | 16.664 | 17.209 | 449 |
| Standard overview | 120 | 16.675 | 17.320 | 773 |
| Low follow | 240 | 33.304 | 34.338 | 450 |
| Low overview | 120 | 33.337 | 33.977 | 798 |

Godot 4.5.1, Windows, RTX 4060 Ti, Compatibility, batch 4,096. The existing neighborhood stress script runs with five departments, four employees, 13 shoppers and Black Friday. One pass per tier. Standard follow reported the same 47,428,242 texture bytes and 449 peak draw calls as 0.4.22. Reported static memory rose by 792,684 bytes. Low overview peaked 19 calls above the previous run. No art was downsampled.

MRCompare reported 2,013,508 KiB of RAM. Median total PSS over three readings per phase was 150.64 MiB at the title, 151.96 in the shop, 159.32 on Records, 161.68 after play and 151.27 after restarting. The previous in-shop median was 155.04 MiB and the previous post-play value was 159.99. Different shifts, video recording and short samples prevent a reliable prediction of net memory savings or sustained phone FPS.

# v0.4.22 · Character rendering, 15 December 2026

[Initial shadows](metrics/motion-0422/first-shadows.csv) · [Final stress run](metrics/motion-0422/stress.csv) · [APK process samples](metrics/motion-0422/release-android-kib.csv)

Reused the atlas textures in the joint polygons, built profile joints on demand and replaced layered contact circles with one shared 64 × 32 radial texture. The five-department shop had four workers, 13 shoppers and Black Friday. Windows RTX 4060 Ti, Godot 4.5.1 Compatibility, 4,096 batch setting, one final pass per tier using `tools/neighborhood_benchmark.gd`. Add `-- --low` for the second pass.

| Mode | Frames | Median ms | p95 ms | Peak calls | Peak primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| Standard follow, first shadows | 240 | 16.659 | 17.082 | 534 | 22488 |
| Standard follow, final | 240 | 16.653 | 17.192 | 449 | 12657 |
| Standard overview | 120 | 16.677 | 17.403 | 768 | 15832 |
| Low follow | 240 | 33.330 | 34.655 | 445 | 12141 |
| Low overview | 120 | 33.392 | 34.256 | 779 | 16491 |

The final follow run used 85 fewer peak calls than the first trial. Compared with the [0.4.21 post runs](metrics/neighborhood-0421/windows-stress.csv), joints and shadows together cost 15 additional peak calls and 122,180 additional reported texture bytes (47,428,242 versus 47,306,062). Peak primitives fell from 15,734 to 12,657. Desktop timing includes possible contention with emulator validation.

Android MRCompare had 2,013,508 KiB of reported RAM. Median total PSS from three dumpsys samples at each screen was 147.46 MiB on the title, 155.04 in the shop, 156.84 on Records, 159.99 after playing and 145.18 in the shop after restarting. The store changed during play. These short emulator samples cannot establish long-session memory stability, an overall memory saving or physical-device frame rates.

# v0.4.21 · Low-memory profile, 15 December 2026

## Final APK verification at 07.00

The [21 additional readings](metrics/neighborhood-0421/release-android-kib.csv) are for the delivered 0.4.21 code 21 package. The test used the same MRCompare emulator as the earlier comparison, in airplane mode. Each entry below is the median of three `dumpsys meminfo` samples 550 ms apart. Values are in MiB. The second launch follows Home, force-stop and a new process. The final APK was installed as an update, preserving the existing shop.

| Screen | First PSS | Restart PSS | First native allocated | Restart native allocated |
| --- | ---: | ---: | ---: | ---: |
| Title | 152.31 | 152.13 | 70.67 | 70.67 |
| Shop | 158.28 | 154.99 | 77.36 | 76.60 |
| Neighborhood records | 165.81 | 163.38 | 84.61 | 83.94 |
| Shop after three editor visits | 162.67 | — | 79.05 | — |

These spot checks cover a shop with five regulars, active events, inventory changes and progression from level 2 to 3. They are separate from the controlled comparison below. The final APK's first shop median exceeded the earlier 0.4.20 median. The measurements do not demonstrate a decrease on every launch. The emulator does not provide a reliable mobile GPU memory figure. Test cold starts, repeated navigation and longer shifts on a low-memory phone when authorized.

## What changed at 06.00

- The Compatibility renderer now reserves 4,096 entries per canvas instance buffer. Godot 4.5.1 previously reserved 16,384. At 128 bytes per entry this removes 1.5 MiB of initial CPU staging and 4.5 MiB across the three initial graphics buffers. The renderer can allocate additional buffers when needed. These are allocation sizes and cannot be added to an Android PSS reading. See the engine's [buffer allocation](https://github.com/godotengine/godot/blob/4.5.1-stable/drivers/gles3/rasterizer_canvas_gles3.cpp#L2522-L2549) and [buffer rollover](https://github.com/godotengine/godot/blob/4.5.1-stable/drivers/gles3/rasterizer_canvas_gles3.cpp#L1395-L1430).
- The title scene starts with a 2 × 2 inactive store target. Continuing sizes it to the full game view before opening the floor. Applying this override to the shared shop scene initially broke the direct-entry camera, a request bubble and the three-tap sale. The override now lives on the title scene only. The direct shop scene retains its original initial dimensions.
- The district previously submitted every distant road stripe because the entire surrounding ground shared one draw list. The camera now projects all four viewport corners into ground coordinates. The cached area extends three stripe intervals past those bounds plus an extra 80 units for stripe length and antialiasing. Small pans reuse the list. Returning from overview shrinks oversized lists. The floor editor and capture cameras use the same calculation.
- The last management sheet to close releases the shared card/button art cache alongside transient glyphs. HUD skins remain available. After visiting Team and Stamps, two inactive images leave the cache, reducing texture use by 258,664 bytes in the return and expanded gameplay samples. Reopening loads the original textures.

No changes to sprite scale, texture resolution, filtering, antialiasing, world resolution, effects presets, population, navigation, prices, demand or progression.

## What caused the 0.4.20 store increase?

The historical 0.4.19 and first 0.4.20 shop snapshots below showed 41,284 and 59,248 KiB in Android's Code category. Within the detailed memory maps, shared-library PSS rose from 42,292 to 59,120 KiB. Native heap allocated rose from 83,646 to 86,238 KiB, then measured 84,300 KiB on restart. These categories measure different things and overlap.

The desktop 0.4.19 and 0.4.20 APKs and the pre-optimization profiling build contained byte-identical x86_64 engine and C++ libraries. The Godot library measured 73,402,080 bytes with SHA-256 `10E4A3A3C12F32185436EFA68A094F3FF7D114C9EFD1EBFA6DDE100E351327D0`. The older increase was largely associated with resident mapped pages. Its exact cause remains uncertain. A larger engine binary and growth in texture dimensions do not explain it.

## Android results

MRCompare API 37 x86_64, host graphics, airplane mode, 720 × 1280, 2,013,508 KiB reported RAM. All installs used the same package, code 20, the release engine and existing local signing configuration. Each install used `adb install -r` and a package hash check. The saved one-department shop continued across launches. No data clear, physical phone or production distribution. All tests here used temporary comparison builds. The previous 0.4.20 APK was restored in place and its hash verified before shutting down the emulator.

Each series ran three process restarts. Sample after 5 seconds at title, then 3 seconds after Continue, Team and closing Team. Take three `dumpsys meminfo` readings 550 ms apart per phase, then capture the screen. The order was original 0.4.20, A, B, B, A, corrected scene. A contains the neighborhood work through 05.00. B includes the optimizations before moving the initial viewport override into the title scene. The corrected scene was measured separately. An ADB server restart interrupted one start before the first reading. That trial restarted from the title. All 72 completed screen samples matched the expected screen probes. [216 readings in KiB](metrics/neighborhood-0421/android-kib.csv). The second A and B series have a B suffix in the raw data.

| Median MiB | 0.4.20 | A | B | Corrected scene |
| --- | ---: | ---: | ---: | ---: |
| Readings per screen | 9 | 18 | 18 | 9 |
| Title PSS | 148.76 | 152.51 | 148.78 | 148.83 |
| Shop PSS | 152.63 | 157.21 | 152.75 | 151.75 |
| Team PSS | 161.26 | 163.76 | 160.40 | 160.19 |
| Back to shop PSS | 158.81 | 161.79 | 156.99 | 158.12 |
| Shop native heap allocated | 82.11 | 82.87 | 76.62 | 76.63 |
| Shop native heap in App Summary | 74.66 | 76.93 | 74.37 | 71.74 |
| Shop Code in App Summary | 57.54 | 58.95 | 60.18 | 60.55 |

The A/B comparison shows a 6.25 MiB drop in allocated native heap and a 4.46 MiB reduction in median shop PSS. The corrected build's shop PSS ranged from 150.97 to 157.95 MiB, overlapping the original 152.19–158.83 MiB range. The title median rose by 0.07 MiB against 0.4.20. PSS varies with code residency, process age, events, stock and the Android allocator. The emulator reported zero in Graphics, so it cannot establish mobile GPU memory consumption. These results do not establish physical-device FPS or a universal RAM reduction.

## Full-store and image checks on Windows

Godot 4.5.1 Compatibility, RTX 4060 Ti, 720 × 1600, real frame intervals. The [benchmark](../tools/neighborhood_benchmark.gd) starts five departments, eleven stocked categories, four employees, thirteen customers and Black Friday, with a synthetic full register of twenty regulars. It samples 240 follow frames and 120 overview frames after separate 30-frame warmups. It also cycles Records, Stamps, Products and the live floor three times per run. [Phase measurements](metrics/neighborhood-0421/windows-stress.csv) include the original 05.00 build once per quality and three runs after the fix. The table reports ranges across the three later runs.

| Mode | Median ms | p95 ms | Peak objects before → after | Peak reported buffer bytes before → after |
| --- | ---: | ---: | ---: | ---: |
| Standard follow | 16.655–16.674 | 17.043–17.223 | 7,712 → 3,032 | 7,277,456 → 2,558,864 |
| Standard overview | 16.658–16.661 | 17.286–17.308 | 8,407 → 6,247 | 7,287,584 → 4,141,856 |
| Low follow | 33.267–33.330 | 34.327–34.436 | 7,708 → 3,028 | 7,277,456 → 2,558,864 |
| Low overview | 33.334–33.381 | 34.050–34.155 | 8,451 → 6,291 | 7,287,584 → 4,141,856 |

Peak follow draw calls remained 434 Standard and 430 Low. Overview added one call at each quality. Follow and overview texture bytes matched their respective baselines. Counters include the entire rendered frame. Oversized menus and overview can grow the buffer pool. The short page cycles are a cache check, not a long-session leak test.

In the isolated 720 × 1280 [eight-phase probe](metrics/neighborhood-0421/windows-probe.csv), shop static allocations fell from 46,270,202 to 44,364,582 bytes against 05.00. Opening texture use stayed at 30,074,514 bytes. The original 0.4.20 baseline at 02.00 measured 45,428,254 static bytes. All eight probe PNG hashes and all [nine neighborhood captures](metrics/neighborhood-0421/visitors.csv) matched the final 05.00 captures. Live pixel tests also compared four street views against full road rendering and confirmed that each view contained visible stripes.

# v0.4.21-beta · Visit history baseline

The 02.00 step compared commit `452a9d1` against the isolated save-model change. Both runs used Godot 4.5.1 stable on Windows, RTX 4060 Ti, Compatibility, `tools/memory_probe.gd`, seed 17, fixed 60 simulation and 720 × 1280. The snapshots contained no assigned visits. File hashes matched for all eight PNG pairs. Each phase retained the same node count, loaded texture dimensions and reported texture memory. The new revision increased Godot static allocations by 361,700 to 366,204 bytes across these phases. These numbers include the development runtime and scripts.

| Phase | Texture bytes, both runs | Static bytes before | Static bytes after |
| --- | ---: | ---: | ---: |
| Title | 14,973,262 | 41,512,828 | 41,874,528 |
| Opening | 30,074,514 | 45,428,254 | 45,794,458 |
| Team | 34,578,922 | 50,670,881 | 51,032,581 |
| Achievements | 35,567,088 | 56,256,269 | 56,622,473 |
| Return | 31,075,920 | 48,580,989 | 48,942,689 |
| Expanded | 40,969,548 | 53,212,150 | 53,573,850 |
| Products | 43,416,844 | 56,829,578 | 57,191,278 |
| Expanded return | 40,969,548 | 53,240,890 | 53,602,590 |

In a separate headless model test, 50,000 updates across all 20 identities produced 647 UTF-8 JSON bytes for the visit dictionary. The same roster with long sale ordinals and electronics identifiers stayed below 1,536 bytes. These are serialized sizes only. Android process measurements are pending.

# Layout and phone memory · 0.4.20-beta

## Work avoided

The same navigation grid serves live play, connectivity checks and rollback. Filling clipped obstacle spans keeps the collision clearance and exact destinations. The layout editor loads only on demand, hides the cast and draws through the same SubViewport. No extra snapshot of the store is taken. The floor redraws on changes. Undo is capped at 20 sparse states.

| Departments | 0.4.19 cells | 0.4.20 cells |
| --- | ---: | ---: |
| 1 | 5,166 | 2,310 |
| 2 | 10,332 | 4,620 |
| 3 and 4 | 20,160 | 8,988 |
| 5 | 30,240 | 13,482 |

The largest grid has **55.4% fewer cells**. This measures graph capacity only. The gameplay shift test first sale moved from 11.68 to 11.57 simulated seconds. All five floors passed reachability checks.

## Godot capture

Godot 4.5.1 stable on Windows, Compatibility, RTX 4060 Ti, seed 17, 720 × 1280, fixed 60 simulation. Run `tools/memory_probe.gd` with a temporary MARKET_CAPTURE_DIR. Use `-- --preferences` to include startup settings and the return to title. No resampling or asset quality changes.

| Phase | Texture MiB 0.4.19 | Texture MiB 0.4.20 | Static MiB 0.4.19 | Static MiB 0.4.20 |
| --- | ---: | ---: | ---: | ---: |
| Title | 14.39 | 14.28 | 38.21 | 39.62 |
| Opening | 29.04 | 28.68 | 42.25 | 43.36 |
| Team | 33.34 | 32.98 | 47.25 | 48.35 |
| Expanded | 39.27 | 39.07 | 50.54 | 50.78 |
| Products | 41.60 | 41.41 | 53.96 | 54.23 |
| Expanded return | 39.27 | 39.07 | 50.56 | 50.80 |

The editor build added script and static overhead. Measured texture use fell with on-demand art and title glyph release. A separate within-0.4.20 run before and after deferring the floor on title settings reduced textures from 29.96 to 18.04 MiB, nodes from 479 to 106 and static allocations from 45.66 to 43.03 MiB. On returning to title, textures went from 26.86 to 14.67 MiB. Four returns from the editor in the expanded 720 × 1600 Low test all reported 42,721,492 texture bytes. The graphical stress test with four employees, 13 shoppers and Black Friday reported a 16.67 ms median and 17.23 ms p95 over 240 frames. These are PC timings.

## Android measurements

MRCompare API 37 x86_64, airplane mode, 720 × 1280, host graphics. The AVD reported 2,013,508 KiB MemTotal even with a 1,536 MiB launch request. Median of three `dumpsys meminfo` total PSS readings per step, at least 450 ms apart. Same saved game with normal progression between measurements. The order, visitor positions, stock, day and time can differ.

| Step | 0.4.19 | 0.4.20 in-place update | 0.4.20 app restart | 0.4.20 AVD reboot |
| --- | ---: | ---: | ---: | ---: |
| Title | 146.10 | 149.90 | 147.42 | 147.09 |
| Store | 138.78 | 155.52 | 153.13 | 150.97 |
| Team | 137.21 | 163.96 | 159.49 | 160.55 |
| Back | 134.67 | 161.73 | 157.66 | 157.23 |

Total PSS rose on the first update. In the detailed shop snapshots the resident Code entry rose from 41,284 to 59,248 KiB and Native Heap from 75,444 to 78,424 KiB. After the emulator reboot the store snapshot had 57,644 KiB of code and 68,332 KiB of native heap with 10,590 KiB swap PSS. Android can reclaim code pages under pressure. These runs do not establish a general process RAM improvement.

A separate launch straight to Settings measured 154.22 MiB on 0.4.19 and 152.62 MiB on 0.4.20. Four consecutive Layout visits on 0.4.20 measured 167.44, 167.42, 167.42 and 167.44 MiB. Corresponding returns were 165.35, 165.34, 165.36 and 165.31 MiB. The same process survived Home, a RUNNING_CRITICAL request and resume. The request does not prove a real hardware memory emergency. No physical handset, iOS or long-duration soak was tested.

# Orders and phone memory · 0.4.19-beta

## Changes and desktop check

The day book stores two aggregate rows, each with at most eleven product totals. The 100-day test with 24,000 single-item transactions retained days 99 and 100 in less than 550 serialized characters. One touch control draws the order, countdown and action. Featured shoppers reuse an existing response slot and the star atlas. The shopping report exists only while open. The journal uses shared paper, metal and bar styles and content padding instead of a margin node per row. The achievement screen dropped from 894 to 848 nodes including the new HUD controls. Street and fixture textures load on floor entry. The joystick loads its two original textures on first use and can drop them during an idle trim.

Identical Godot 4.5.1 Compatibility runs of `tools/memory_probe.gd`, Windows RTX 4060 Ti, 720 × 1280, seed 17. MiB values for renderer textures and Godot static allocation are separate metrics. The version label differs at the title. The other seven corresponding PNG files were byte-identical. No sprite resizing or quality setting change.

| Scene | Textures 0.4.18 | Textures 0.4.19 | Static 0.4.18 | Static 0.4.19 |
| --- | ---: | ---: | ---: | ---: |
| Title | 15.29 | 14.39 | 37.58 | 38.17 |
| First shop | 29.25 | 29.04 | 41.50 | 42.22 |
| Crew | 33.54 | 33.34 | 46.56 | 47.22 |
| Achievements | 34.49 | 34.28 | 52.64 | 52.54 |
| Return | 30.20 | 30.00 | 44.69 | 45.22 |
| All departments | 39.47 | 39.27 | 49.90 | 50.49 |
| Products | 41.80 | 41.60 | 53.34 | 53.93 |
| Expanded play | 39.47 | 39.27 | 49.94 | 50.53 |

Renderer texture usage fell. Static allocations rose by roughly 0.5–0.7 MiB in most scenes with the new scripts and controls. The achievement page used slightly less of both.

## In-place emulator update

MRCompare API 37 x86_64, host graphics, 720 × 1280, airplane mode. Android reported 2,013,508 KiB MemTotal despite a 1536 MiB command-line request. Each comparison uses the median of three total PSS readings at least 450 ms apart. Android recorded LOW_MEMORY on the first 0.4.18 launch. Its successful retry had markedly fewer resident code pages. After the update, first-shop PSS went from 128.53 to 159.07 MiB. Detailed snapshots showed code moving from 38,444 to 64,552 KiB and native heap from 71,956 to 78,408 KiB. The change in system pressure and residency limits the comparison.

| Step | 0.4.18 retry | 0.4.19 update |
| --- | ---: | ---: |
| Title | 124.29 | 152.45 |
| Shop | 128.53 | 159.07 |
| Team | 128.44 | 165.87 |
| Return | 117.28 | 162.82 |

0.4.19 with four receipts showed 161.74 MiB inside the report. An event covered the clock during a repeat-tap run, opening Missions. The first and fourth returns to the floor measured 159.28 and 156.06 MiB. After a critical trim request and after Home/return the same process measured 155.94 and 155.41 MiB. Relaunch measured 140.61 MiB at the title and 144.31 MiB on the floor. After rollover, the first and sixth archived report views measured 147.82 and 147.92 MiB. Short runs cannot establish leak freedom or sustained physical phone performance.

## Controlled opening scene

We repeated on a fresh, independent API 37 x86_64 AVD with the same MemTotal, host GPU, airplane mode and resolution. Both installed packages matched their local SHA-256. A system LOW_MEMORY exit also interrupted the initial 0.4.18 warmup here. For each build we completed a warmup and then force-stopped, started, waited eight seconds, sampled the title three times, tapped Continue, waited 3.5 seconds and sampled three times. The system's first-use fullscreen guidance overlaid the same starting scene in both runs. Neither build had completed its first sale.

| Median total PSS (MiB) | 0.4.18 | 0.4.19 |
| --- | ---: | ---: |
| Title | 155.21 | 160.08 |
| Opening floor | 156.89 | 159.85 |

The measured opening increase was 2.96 MiB. Detailed floor samples showed 64,104 → 67,292 KiB Code and 74,396 → 75,264 KiB Native Heap. This run does not demonstrate a total RAM reduction. Both emulators used host graphics. Android PSS is sensitive to shared pages, swap and system activity. Keep actual low-RAM phone validation open. No physical phone was used.

# Street life and phone memory · 0.4.18-beta

## Where the memory went

The previous title built the hidden floor HUD and management sheets. The title now starts with 24 nodes in the probe, down from 119. Play, Continue and Settings share a single initialization path after releasing the title poster. A standalone 38 px plus/minus pair was using two 512 KiB font textures. The same Nunito symbols are now a 96 × 48 two-cell PNG. The controller releases the title's own 26 and 35 px sizes and records existing glyph sizes on entry to management. Closing the final sheet releases only sizes added while in those panels.

The district reuses its 96 px soft light falloff for the window, lamp, headlight and ground lighting. Sun and ceiling reflections are cached canvas commands. There is no screen-sized light texture, scene copy or fullscreen shader. Eight lanes share two fixed 32-entry buffers. Three walkers share two small strips with original pixels. The camera limits which sprites are drawn. After two seconds outside the view, unused moving artwork is released. Reduced motion clears all passing traffic. Management uses its existing frozen backdrop. These changes preserve resolution, customer caps, stock animation, game clock speed and frame limits.

## Same-scene desktop probe

Godot 4.5.1 Compatibility on Windows, GeForce RTX 4060 Ti, separate processes at 720 × 1280 with seed 17. Compared 176bd8c and the preview using the same `tools/memory_probe.gd` sequence. Units are MiB. Static memory is Godot's allocator monitor. These two columns are distinct measurements and should not be summed.

| Scene | Texture 0.4.17 | Texture 0.4.18 | Static 0.4.17 | Static 0.4.18 |
| --- | ---: | ---: | ---: | ---: |
| Title | 17.02 | 15.29 | 39.99 | 37.59 |
| Opening | 29.87 | 29.25 | 43.46 | 41.51 |
| Team | 34.16 | 33.54 | 48.52 | 46.57 |
| Achievements | 35.11 | 34.49 | 54.47 | 52.65 |
| Back on floor | 32.57 | 30.20 | 48.31 | 44.71 |
| Five departments | 41.72 | 39.47 | 53.31 | 49.92 |
| Expanded products | 42.55 | 41.80 | 55.23 | 53.35 |

In a separate fixed-step evening run, each of four Team → Achievements → floor visits returned to exactly 32,106,178 bytes of renderer textures. This is a short repeatability check, not a leak or thermal guarantee.

## Android process comparison

The API 37 x86_64 emulator ran with host graphics, 720 × 1280 override, airplane mode and MemTotal 2,013,504 KiB. Android killed the first 0.4.17 launch under system memory pressure. Logcat attributed that exit to lowmemorykiller. We retried it successfully before installing the 0.4.18 update over that save. Values are medians of three Total PSS samples per step, spaced at least 450 ms apart.

| Step | 0.4.17 retry | 0.4.18 update |
| --- | ---: | ---: |
| Title | 148.07 | 151.03 |
| First store | 151.04 | 154.56 |
| Team | 159.54 | 163.09 |
| Return | 157.42 | 161.00 |

Total Android PSS rose in this pair despite the lower renderer and static numbers on desktop. The additional detailed title samples showed 70,888 → 68,720 KiB Native Heap and 59,356 → 61,288 KiB Code. On the floor the same categories measured 72,952 → 74,796 KiB and 59,108 → 61,312 KiB. Different cache residency, prior system pressure, live time and scene state limit the comparison. No claim of lower total RAM, assured survival under pressure or physical-device frame rate.

After zooming out, the 0.4.18 process measured 161.18 MiB at 11:42, 158.87 MiB at 20:36 and 160.89 MiB at 22:18. After selling bread, during the first and fourth complete menu cycles, floor readings were 170.19 and 169.62 MiB. After a critical trim request the sample was 167.02 MiB. After Home and return it was 167.28 MiB in the same process. On relaunch, title and shop measured 147.91 and 152.17 MiB. These are observations at different times in the game, not a controlled comparison between builds. No physical phone was used for this build.

# Full-resolution reactions · 0.4.17-beta

## Renderer and asset checks

Same probe as 0.4.16 below, separate processes, 720 × 1280, seed 17, Windows RTX 4060 Ti, Godot 4.5.1 Compatibility. Values are MiB from `RENDER_TEXTURE_MEM_USED`. Compare against 06228e2. Simulation timing was fixed. Frame rate and device power use were not measured.

| Scene | 0.4.16 | 0.4.17 |
| --- | ---: | ---: |
| Title | 17.02 | 17.02 |
| Opening | 30.93 | 29.87 |
| Team | 35.23 | 34.16 |
| Achievements | 36.17 | 35.11 |
| Returned | 33.64 | 32.57 |
| Five departments | 43.26 | 41.72 |
| Expanded products | 44.09 | 42.55 |

Repacking the cast with repeated frames shared and tighter columns brought 4,901,887 texels down to 4,483,137. All 373 frame checks retained visible pixels and anchors. The district atlas shrank from 512 × 675 to 427 × 502 with two-pixel guards. All 12 source regions matched the previous RGBA data byte for byte. Fixed opening screenshots matched exactly in the bakery and milk regions. The keeper and van samples differed in 14 of 9,520 and 20 of 4,200 pixels respectively, by at most one channel step. No changes to active resolution, texture sampling, camera zoom, quality caps or customer counts.

The new feedback uses a lazy 216 × 216 atlas, pooled speech and receipt records and two drawing layers. Godot static memory readings increased by roughly 306–344 KiB. The separate 1,000-tick Black Friday fixture in `tools/live_capture.gd` reached 50.86 MiB of textures with four employees, thirteen shoppers using all ten appearances and eleven stocked categories. At Low quality the maximum was two simultaneous bubbles, none in overview. Two cashier transactions occurred. This is a desktop stress fixture.

## Android total process memory

API 37, x86_64, host GPU, airplane mode, 720 × 1280, MemTotal 2,013,504 KiB. We used a separate disposable emulator for clean installs. Android's first fullscreen help obscured the initial trial. After dismissing the prompt, we measured both orders with fresh app data. Each cell is the median of three `dumpsys meminfo` TOTAL PSS readings in MiB, at least 450 ms apart. The same script waited eight seconds after launching the activity, tapped through to the store, opened Team and returned to the floor.

| Screen | First 0.4.16 | Then 0.4.17 | Reverse 0.4.17 | Then 0.4.16 |
| --- | ---: | ---: | ---: | ---: |
| Title | 159.47 | 167.35 | 165.75 | 170.54 |
| Opening | 164.87 | 167.53 | 166.11 | 175.03 |
| Team | 170.53 | 175.89 | 174.57 | 180.23 |
| Returned | 169.68 | 175.41 | 173.46 | 178.14 |

Opening PSS rose 2.66 MiB in forward order and fell 8.92 MiB in reverse order. An additional detailed snapshot at each opening showed native heap dropping from 78,996 to 76,624 KiB and from 78,960 to 76,384 KiB respectively, while the Code category varied from 66,088 to 75,012 KiB across builds and order. Host graphics reported zero in the Android Graphics bucket. This test does not establish a consistent reduction in total process memory.

An earlier update run on a different emulator with a live save (MemTotal 2,013,508 KiB) also gave different opening readings of 130.52 MiB on 0.4.16, 157.57 MiB after updating to 0.4.17 and 149.05 MiB after rebooting. On returning Home there were surface teardown messages, including error -19. No crash observed during the trim, resume and restoration checks. A trim request alone cannot reproduce the low-memory killer.

## Physical Android sample

Galaxy A36 (SM-A366B), API 37, 1080 × 2340, MemTotal 7,529,432 KiB. Activity launch reported 1,588 ms from `am start -W`. That measures activity startup only. Sample medians for the installed 0.4.17 process were 196.43 MiB PSS on the initial game floor, 198.92 after interaction and 225.20 later during play. There was no previous install to compare on this phone. A sustained run on a physical low-RAM device is still needed.

# Full-resolution shop floor · 0.4.16-beta

## Paired render probe

`tools/memory_probe.gd` ran in separate processes on 0.4.15 (2f0ef5f) and 0.4.16. Godot 4.5.1 Compatibility on Windows with a GeForce RTX 4060 Ti, 720 × 1280, seed 17 and fixed 60 Hz simulation. The old instructions below also apply to this comparison. This table measures texture allocations reported by the renderer in MiB. It cannot establish total phone RAM or frame rate.

| Scene | 0.4.15 | 0.4.16 | Reduction |
| --- | ---: | ---: | ---: |
| Title | 21.72 | 17.02 | 21.6% |
| First store | 33.92 | 30.93 | 8.8% |
| Team | 38.10 | 35.23 | 7.5% |
| Achievements | 39.04 | 36.17 | 7.3% |
| Back on floor | 36.51 | 33.64 | 7.9% |
| Five departments with staff | 46.33 | 43.26 | 6.6% |
| Expanded product list | 47.17 | 44.09 | 6.5% |

The title defers the facade, checkout and receiving textures. Visible buttons share their normal and pressed styles. Repeated button fill columns use a nine-patch strip. An event or decor item loads its own lossless cell. The nine frequent HUD motifs share one 360 × 360 upload. The ledger revision and current locale control mission refresh. Suspension drops the inactive render target to 2 × 2 and restores its full dimensions on return. A paused management sheet requests one backdrop frame. Active gameplay resumes continuous rendering. No changes to character dimensions, stock art, resolution during play, customer counts or quality caps.

## Android process memory

API 37 x86_64 emulator on host graphics in airplane mode, 720 × 1280 override. Requested 1,536 MiB, guest MemTotal 2,013,508 KiB. Each cell is the median of three dumpsys meminfo TOTAL PSS samples in MiB, spaced at least 450 ms apart. Navigation started from the existing stage-one save. The two final runs used Turkish and English. The title, first store, team, missions and back sequence used the same tap positions. Events, customer mix, shader caches and allocation timing varied in the live save.

| Screen | 0.4.15 EN | 0.4.16 TR | 0.4.16 EN |
| --- | ---: | ---: | ---: |
| Title | 152.77 | 151.32 | 151.40 |
| Store | 161.09 | 156.63 | 158.40 |
| Team | 164.06 | 163.92 | 165.56 |
| Missions | 169.89 | 168.33 | 171.85 |
| Returned | 168.46 | 166.66 | 170.69 |

The final APK used less PSS at the title and on entry in both runs. The English return sample exceeded the old run by 2.23 MiB. The earlier development build's 154.39 MiB store reading preceded the wall translation fix and is excluded from the table. Renderer savings are reproducible in the fixed scene. Overall PSS varies, particularly after opening menus. No physical-device thermal, frame-rate or low-memory-killer claims.

Android accepted a RUNNING_CRITICAL trim request, the same process then opened upgrades, and switching from 720 × 1280 to 1080 × 2400 preserved the live store. A trim request cannot reproduce every real system memory condition. [Android capture](visual/hud-0416/android-trim.webp) · [Tall layout](visual/hud-0416/android-tall.webp)

# Working set and visual fidelity · 0.4.14-beta

## What changed

The title loads the save, language, preferences and music immediately. The world builds once when needed for play or the backdrop of the settings sheet. While only the poster is visible the world viewport is disabled and uses a 2 × 2 target. It returns to the full, original portrait resolution **before** drawing the playable shop. A five-wing restore builds the final perimeter once instead of allocating four additional streets on the way. No visible viewport scale, frame cap, shader quality, texture filter, crowd cap or animation timing was reduced.

The [lossless atlas check](ASSET_VALIDATION.md) verifies all source frames. A non-classic outfit now uses a 512 × 128 strip in place of the old 2,048 × 896 stride sheet. Inactive shoppers release their costume after eight idle one-second ticks. A returning shopper can request the same look again. Event art, the robot and map-only images are bound to their active use. Application pause and the engine memory-warning notification trim inactive resources, including sounds and style caches. Live actors and displayed controls keep their references. Postcards sample the shop viewport directly, keep one full-size preview texture and read it back for saving on demand. A deferred dismissal keeps the offline claim button in the tree for the rest of its touch event.

## Desktop rendering

Godot 4.5.1, Windows, RTX 4060 Ti, Compatibility, 720 × 1280. Run the commands below in two separate processes, using different output folders for the two revisions. The original baseline used the same probe script in the v0.4.13 checkout. This is a fixed-step capture, so its frame durations are unsuitable for performance claims.

```powershell
$env:MARKET_CAPTURE_DIR = Join-Path $env:TEMP "market-memory"
godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/memory_probe.gd
```

| Phase | 0.4.13 texture MiB | 0.4.14 texture MiB |
| --- | ---: | ---: |
| Title | 49.31 | 21.89 |
| First shop | 45.62 | 33.73 |
| Team | 48.61 | 36.38 |
| Badges | 47.92 | 37.42 |
| Back to floor | 47.91 | 35.73 |
| Five departments | 64.34 | 45.28 |

[Original renderer trace](visual/memory-0414/desktop-0413.csv) · [New renderer trace](visual/memory-0414/desktop-0414.csv). The title contained 106 nodes versus 379 before. Both open shops contained 379 nodes. Reported texture bytes include render targets and caches. Source-file pixel counts are a separate diagnostic.

## Android process

MarketRushQA, Android 17 API 37 x86_64, host GLES translation, airplane mode and a 720 × 1280 display override. The emulator was launched with a 1,536 MB request but the guest reported **2,013,508 KiB** of RAM. Treat this as a roughly 2 GiB emulator. The device reported zero graphics PSS for the host renderer, so total process PSS does not capture the entire cost of the host GPU. No physical-device measurements were made.

Values below are total PSS in MiB from `adb shell dumpsys meminfo org.marketrush.idleempire`. The table includes the already-installed build, a repeat after reinstalling that same build, an intermediate debug-engine build, and the delivered beta. Compare the reinstalled 0.4.13 control with the local preview to reduce the effect of initial installation state. The first run had different code residency and swap. The intermediate debug run shows why the engine template matters.

| Phase | 0.4.13 initial | 0.4.13 reinstalled | 0.4.14 debug trial | 0.4.14 delivered |
| --- | ---: | ---: | ---: | ---: |
| Title | 192.2 | 208.6 | 198.6 | 166.2 |
| First shop | 196.0 | 200.2 | 202.4 | 168.9 |
| Fifth panel cycle | 198.1 | 210.3 | 210.5 | 175.6 |
| Title with expanded save | 205.9 | 219.6 | 200.9 | 164.4 |
| Expanded overview | 201.8 | 213.1 | 207.5 | 171.1 |
| Staffed play, mean of six samples | 202.5 | 214.3 | 210.7 | 172.2 |
| Highest observed sample | 206.0 | 219.6 | 212.8 | 175.8 |

[Initial](visual/memory-0414/android-0413-initial.csv) · [Reinstalled control](visual/memory-0414/android-0413-reinstalled.csv) · [Intermediate trial](visual/memory-0414/android-0414-debug.csv) · [Delivered preview](visual/memory-0414/android-0414-local.csv)

1. Preserve both emulator save slots. Start the same unstaffed shop. Read the title, open the shop and cycle Team → Upgrades → Missions → Market five times. Go Home and return after cycle three.
2. Restore the same separate fully expanded test fixture with four employees. Start again, claim the offline receipt, enter overview and return to follow. Sample six times at approximately four-second intervals. Elapsed offline time, baskets and event moments vary between runs. The release runtime lacks direct debug save access, so the test used a same-signed debug reader between installs to set up fixtures and verify restoration.
3. Independently exercise pickup, fill and checkout in Turkish. Send the app Home, force-stop, reopen and verify the ledger. Restore the original slots byte for byte. Never replace saves on a player's phone to make a benchmark.

The highest observed total PSS fell 19.9% relative to the reinstalled control and 14.7% relative to the initial run. Mean staffed-play PSS fell 19.6% relative to the reinstalled control. These are samples, not a bound on instantaneous peaks. The savings include the release engine and project changes. The debug trial alone did not consistently improve PSS. Recheck on a real constrained phone under long sessions and competing app pressure. A past low-memory exit and software GLES limitations remain open. The host emulator sometimes recompiled cached shaders during startup.

## Local beta build

The source Android preset remains a normal debuggable developer build. To reproduce the lighter preview, use the official [Godot 4.5.1 standard export templates](https://godotengine.org/download/archive/4.5.1-stable/) and extract `templates/android_release.apk` outside the project. Its SHA-256 in this run was `5c65ea869de294d14738371089b38d2ccf6a101e904e79a1df9f9db37b237711`. Temporarily select that file as the Android preset's custom **debug** template and use `godot --headless --export-debug Android build/market-rush-v0.4.14-beta.apk`. Restore the preset afterward. This selects the release engine while keeping the existing local debug signing identity for in-place beta upgrades. The APK manifest lacks the debuggable flag. APK signature schemes v2 and v3 verified. A production store submission needs a separate signing and publishing process.

# Resource lifetime and memory checks · 0.4.12

**Android low-memory risk remains open.** The previous build had an Android LOW_MEMORY exit. The latest Android run stayed alive during the sampled sessions. The matched menu test showed higher total PSS on the new build. Desktop renderer texture reductions alone cannot establish that Android memory pressure is fixed.

## Resource lifetime

- The old cast held the full set of character resources from a preloaded registry. The new registry stores 17 keys, with the keeper and classic outfit sharing a resource path. Each avatar requests its own SpriteFrames and retains the live pack. The legacy portrait and stride texture are requested only by looks that use them. Existing frame atlases and pivots are intact.
- The start screen binds the poster and wordmark only while visible and stops processing while hidden. A menu transition detaches finished rows and tabs, empties offer, preview and progress references, and queues the nodes for deletion. Leaving a postcard invalidates its pending generation. The management shell stays available. Action buttons share three immutable style variants.
- Runtime furniture is split by cabinet so an unused product does not require the whole source grid. A shared cooler serves four categories. Each occupied slot uses the category's existing small unit texture. Cabinet artwork is at most 300 px on its long axis. The artwork adds no full-screen lighting pass.
- The Godot resource cache, canvas, driver and Android allocator can retain pages after a Control releases its references. The tests check the actual node and texture references. They do not assert that the operating system immediately reclaims memory.

## Matched desktop renderer samples

Godot 4.5.1 stable, Compatibility, Windows, RTX 4060 Ti, NVIDIA 610.88, 1080 × 1920. Ran `res://tools/environment_capture.gd -- --profile` with a separate empty output directory in `MARKET_CAPTURE_DIR` for each build. The script uses the same seeded overview, starts a Friday event, employs all four workers and refills the available pool. Per row, it discards 30 frames and samples 180 real process-frame intervals. Calls are median canvas draws from the shop viewport. Texture memory is the engine renderer monitor at the end of the row, measured in MiB. This includes other resident textures.

| Stage | Customers | Median ms 411 → 412 | P95 ms 411 → 412 | Draws 411 → 412 | Textures MiB 411 → 412 |
|---|---:|---:|---:|---:|---:|
| 1 | 5 | 16.67 → 16.67 | 16.82 → 16.83 | 170 → 175 | 118.48 → 76.12 |
| 2 | 7 | 16.67 → 16.66 | 17.08 → 17.16 | 252 → 263 | 118.99 → 77.00 |
| 3 | 9 | 16.67 → 16.67 | 16.87 → 16.95 | 326 → 340 | 120.11 → 81.37 |
| 4 | 11 | 16.67 → 16.67 | 17.13 → 17.04 | 355 → 372 | 120.51 → 81.92 |
| 5 | 13 | 16.68 → 16.67 | 17.13 → 17.16 | 427 → 447 | 121.07 → 85.71 |

[Previous samples](visual/interior-0412/desktop-0411.csv) · [Current samples](visual/interior-0412/desktop-0412.csv)

The opening texture reading fell 35.8%, and the last stage fell 29.2%. More individual displays and signs raised draw counts. A separate live expanded-shop run with 13 customers and four employees measured 240 intervals after warmup. Overview was 16.67 / 17.20 ms median / P95 with 471 world calls. Local detail measured 16.66 / 17.22 ms with 154. Low measured 33.29 / 34.22 ms with 158. High measured 16.67 / 17.37 ms with 163. These are desktop observations under a frame cap.

### Timed synchronous resource requests

In a fresh Godot graphical process run `godot --rendering-method gl_compatibility --script res://tools/interior_benchmark.gd`. The first pass holds the resources while the second pass requests the same paths. A single run gave the following wall times for each group. File caches may already be warm. The timer excludes subsequent rendering and presentation.

| Group | Resources | First ms | Reuse ms |
|---|---:|---:|---:|
| Interior WebPs | 11 | 17.078 | 0.030 |
| Management PNGs | 27 | 21.238 | 0.083 |
| Player and regular shopper | 2 | 14.778 | 0.010 |

## Android investigation

MarketRushQA x86_64 AVD, Android API 37, emulator 36.5.10, host GLES translation on the RTX 4060 Ti, 2 GiB configured RAM, 720 × 1280 override, airplane mode. Sampled `adb shell dumpsys meminfo org.marketrush.idleempire` total proportional set size. A peak below means the largest observed reading, so short allocation spikes between samples can be missed.

### Same opening shop and menu sequence

On each APK, cold-start the unstaffed opening save, enter the shop, tap Team → Upgrades → Missions → Market, sample and close. Repeat ten times, sending the application Home and relaunching after the third and seventh cycles.

| PSS in KiB | 0.4.11 | 0.4.12 |
|---|---:|---:|
| Front menu | 201,574 | 212,412 |
| Shop | 195,586 | 204,266 |
| First cycle | 204,805 | 211,572 |
| First resume | 186,496 | 211,447 |
| Second resume | 187,096 | 212,450 |
| Last cycle | 187,673 | 213,714 |
| Highest sample | 204,805 | 213,838 |

[Previous menu trace](visual/interior-0412/panels-0411.csv) · [Current menu trace](visual/interior-0412/panels-0412.csv)

The new sequence held one PID. Its last cycle was 2,142 KiB above its first. Peak PSS rose 4.4% between runs. The older process released more pages during the first Home transition. These runs cannot separate allocator retention, driver memory and background pressure. The earlier LOW_MEMORY event remains a release concern.

### Five stages and foreground play

Loaded isolated schema-4 saves into both slots on the test AVD. Each stage entered the actual scene and opened the map. Stage one had no workers. Stages two through five had all four. The initial activity timings from Android `am start -W` are distinct from scene load and first playable frame.

| Stage | Cold activity TotalTime ms | Overview PSS KiB |
|---|---:|---:|
| 1 | 989 | 209,506 |
| 2 | 986 | 213,355 |
| 3 | 883 | 214,695 |
| 4 | 954 | 214,655 |
| 5 | 859 | 218,099 |

The stage-five process ran for 5 min 33 s before Home. There were 24 roughly ten-second samples, a temporary ADB disconnect and two further readings after reconnect. PID 9900 survived. Foreground samples ranged from 213,752 to 217,507 KiB and ended at 216,517 KiB. The highest reading across stages was 218,099 KiB. Sales advanced from 604 to 648. After Home, force-stop and cold restart, both saves still held 648 sales, five wings and all four employees. Restart PSS was 212,985 KiB. The original emulator saves were put back and verified byte for byte.

Nine separate SurfaceFlinger latency buffers from the active game layer yielded 566 within-buffer presentation intervals. Removed zero and sentinel timestamps and skipped gaps between buffers. Median 16.74 ms, nearest-rank P95 19.42 ms and maximum 82.13 ms. This sampled the foreground scene only. The Android video uses a separate encoder with its own frame pacing.

[Stage and lifecycle trace](visual/interior-0412/android-0412.csv) · [Presentation samples](visual/interior-0412/presentation.csv) · [Android emulator recording](visual/interior-0412/android.mp4)

## Remaining checks

An earlier local fixed-step UI test passed assertions but logged ObjectDB and eight resources in use at engine shutdown. The full verbose rerun exited cleanly across all 15 suites. A separate capture also showed a transient shutdown warning. Track this intermittent teardown behavior separately from Android process pressure.

Repeat cold and warm loops on a physical low-memory Android device, capture Java/native/graphics breakdowns and process exits under real competing workloads, and extend the foreground soak. The previous SwiftShader GLES failure exceeded GL_MAX_FRAGMENT_UNIFORM_VECTORS (261). The present test used the host GPU and did not exercise that software backend. No physical Android, thermal, iOS or mobile low-quality frame-rate claim follows from these results.
