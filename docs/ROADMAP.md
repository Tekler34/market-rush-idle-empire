# Roadmap

## Animation and art series · Manual continuation, 20 December 2026

The hourly run has stopped. Work on one requested version at a time. Keep save schema 4, editable fixtures, the ten existing customer types and population caps, all prices and rewards, full-resolution art, bilingual controls and reduced motion. Validate Android on the MRCompare emulator only. Retain local APKs on the Desktop, with no publication or merge.

| Order | Scope and visual check |
| --- | --- |
| 0.4.22 | [Local preview delivered](VISUAL_QA.md). Checked walking, idle, reaching, scanning, thanking and celebration. Awaiting visual review. |
| 0.4.23 | [Local preview delivered](VISUAL_QA.md) in the 12.00 slot. Hand basket, rack transfers and ticket-driven checkout tested. Awaiting visual review. |
| 0.4.24 | [Review the interior](VISUAL_QA.md). Ten ground finishes, illustrated shelf signs, four distinct cooler crowns, loading plates and checkout numbers. Awaiting visual review. |
| 0.4.25 | [Review the lighting cycle](VISUAL_QA.md). Exterior window beams, glass reflections, cabinet glow, pendant lights and soft shadows. Track [cold-start memory pressure](QA.md) separately. |
| 0.4.26 | [Review the compact HUD](VISUAL_QA.md). Expand the goal, jump to the journal and tap an order during a notice. Check the gift count and fixed event timer. Awaiting visual review. |
| 0.4.27 | [Review the Blender checkout reel](visual/blender-0427/checkout.mp4). Ten modeled expressions and timed leans, same AI and ticket rules. |
| 0.4.28 | [Review the Blender architecture](VISUAL_QA.md). Shopfront, interior, receiving carts, doors, wind and delivery shutter. Retain existing traffic, pedestrian routes and shopping population. |
| 0.4.29 | [Review the Blender fittings](VISUAL_QA.md). Live product displays, cabinet lights, register scan and low-memory measurements. Camera and celebration work remains deferred for review. |
| 0.4.30 | Visual and memory review. Recheck animation transitions, contrast and low-memory behavior at each stage. Complete the series and stop. |

## v0.4.21-beta · Review the neighborhood board

Returning customers, the neighborhood rating and low-memory rendering changes are ready for owner review. Check the [board and return greetings](VISUAL_QA.md), especially how two regulars with the same portrait are distinguished. Before broader distribution, check cold starts and longer sessions on a low-memory device when authorized, verify screen-reader announcements and run the iOS build and suspension checks on macOS. Keep publishing and merging into main on hold.

## v0.4.20-beta · Free store layout

Review the [layout controls](visual/layout-0420/layout.webp) and [emulator session](visual/layout-0420/android.mp4). Check small-screen placement and long sessions on a physical low-memory device when authorized. iOS validation is pending.

The following release added returning customers and neighborhood reputation without changing customer limits, prices or rewards.

## v0.4.19-beta · Review the order flow

Check the [special order and daily close](visual/orders-0419/shift.webp) and [emulator recording](visual/orders-0419/android.mp4). Physical low-memory testing and iOS validation remain open. The owner requested emulator-only validation.

The next proposed slice is free store layout in 0.4.20. Protect navigation, fixture reach, saved inventory and the five expansion gates. Returning customers and neighborhood reputation remain planned for 0.4.21. No release publication or main merge.

## v0.4.18-beta · Time of day and street life

Check the [day, sunset and night sequence](visual/street-0418/cycle.webp) and review the lighting and speed of traffic on a phone. A long physical 2–3 GB phone session and iOS validation are still outstanding. No publication or main merge.

The proposed following steps are special orders, sales streaks and the end-of-day report in 0.4.19, free store layout in 0.4.20 and neighborhood reputation with returning customers in 0.4.21. They have not been implemented here.

## v0.4.17-beta · Customer feedback review

Review [the new stock hint and receipt timing](visual/live-0417/android.mp4) and [crowding at five departments](visual/live-0417/rush.webp). Before continuing, check longer sessions, background recovery and repeated menu visits on a physical 2–3 GB Android phone. Keep the next design pass, main merge and public distribution pending review.

## v0.4.16-beta · Gameplay screen review

Review the [shop-floor comparison](visual/hud-0416/compare-opening.webp) and [offline Android walk-through](visual/hud-0416/android.mp4). Next, test sustained play and app switching on a physical budget Android phone, including a busy five-department store and repeated journal visits. Check the sign and timer spacing at extreme camera zoom and confirm iOS safe areas. Keep merge and release pending owner approval.

## v0.4.15-beta · Owner review

Review [the updated gameplay menus](VISUAL_QA.md) on a phone, especially the two-column prices, response to a second tap and live team assignments. Verify text size, heat and memory over longer shifts on a physical low-memory device. Test the iOS safe area and back navigation. Keep publication and merge pending review.

## v0.4.13-beta · Playability review

Try a first sale using only the three contextual actions, walk between the service banks, then check a queue and the [garden in the evening](visual/promenade-0413/evening.webp). Review the [comparison frames](VISUAL_QA.md) before merging. Next technical priorities are lowering overview draw calls, repeating constrained-device memory and thermal measurements and verifying physical touch targets. Keep pricing, staff costs and customer caps fixed during review.

## v0.4.12-beta · Owner visual gate

Review the [interior comparisons and Android clip](VISUAL_QA.md) for cabinet scale, sign legibility, bakery upgrade and stock visibility at a crowded checkout. Decide how closely the longer reference wall runs and signage should be reproduced. Before a release decision, isolate the [Android PSS increase](MEMORY_OPTIMIZATION.md), repeat long menu and background cycles on constrained hardware, investigate the intermittent engine exit warning and check the SwiftShader uniform limit. Physical Android, iOS and thermal testing remain pending. Hold the feature branch for review.

## v0.4.11-beta · Owner review

Review hiring, training, upgrades, the department map and the return receipt in both languages. Confirm portrait detail, text density, button legibility and scrolling on a physical phone. The 2 GiB emulator recorded a low-memory termination during smoke testing. Reproduce under repeated open/background/return cycles and profile peak memory on target hardware before release.

## v0.4.10-beta review

Review the facade during normal follow play, its cutaway when a shopper passes behind it, and the loading/parking layout at the five-department stage. The next decision is owner visual approval. A dedicated management-menu art pack, bespoke storefront corner/door art and physical-device performance validation remain open. [Visual review](VISUAL_QA.md)

| Milestone | Status | Outcome |
| --- | --- | --- |
| 1 · Prototype | Delivered | Portable store scene, original art, touch and keyboard movement, bread and milk, reservations and paid checkout |
| 2 · Management | Delivered | Four trainable staff roles, eight upgrade tracks, five physical wings, eleven unlockable products, versioned saves, balancing driver and Android debug build |
| 3 · Retention | Delivered for alpha | 20 missions, 48 stamps, 10 personalities, 10 events, reputation, statistics, single-claim offline earnings and illustrated story cards |
| 4 · Presentation | Android beta delivered | Painted store and cast, studio, score, accessibility settings, v3 migration, device captures and verified local debug APK |
| 5 · Release | Planned | Physical Android and iOS profiling, debug tools, device and lifecycle matrix, signing, store listings and release checklist |

Before store release, validate sustained physical Android performance, audio and haptics, verify iOS export, safe areas and sharing on macOS with Xcode, and track the GLES SwiftShader issue. The beta measurements and reproduction steps are in [QA](QA.md).

## Owner visual review · v0.4.9-beta

Full-screen rendering, floating HUD, four illustrated menus and two-axis physical expansion are available on the feature branch. The fifth stage measures 2,040 × 1,648 world units. Review the two camera modes and the department routes on a phone using the local debug APK. The owner approval gate is open. Physical Android and iOS validation and store-release work remain outstanding.

[Comparison](visual/ui-map-049/compare-overview.webp) · [Build and test record](PROGRESS.md)
