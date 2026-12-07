# Progress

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
