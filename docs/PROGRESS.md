# Progress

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
