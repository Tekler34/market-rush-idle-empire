# Visual approval · v0.4.5-beta

The first capture revealed a blank street edge, staggered wall joints and a fridge label behind the register. The second layout broadened the paved surround, repositioned the camera and separated the labels. The final pass joined the window and wall faces along a continuous sill, anchored the floor to repeatable texture coordinates and aligned the receipt animation with the screen. Comparing the empty, partial and full captures shows individual loaves and bottles appearing on the same fixtures. The next-wing capture deliberately shows the boundary with the existing painted wing. [All eight scenes in both sizes](PREMIUM_ASSET_INTEGRATION.md) · [v0.4.0 and v0.4.5 opening](visual/preview-045/01-opening-comparison.jpg)

The 720 × 1280 and 1080 × 1920 gallery images are Godot desktop frames. They use the ordinary gameplay viewport embedded in the mobile layout. The world SubViewport renders at its existing 680 × 740 budget in both cases. The English Android captures below came directly from the emulator framebuffer.

| Android check | Observation |
| --- | --- |
| Upgrade from v0.4.0 | The previous APK saved 242 coins and four loaves. Installing the preview over the same package restored the wallet and cargo. [Restored cargo](visual/preview-045/android/restored-cargo.png) |
| Touch shopping loop | With airplane mode enabled, directional drags delivered four loaves. One customer collected a loaf and paid 5 coins. The durable save contained 247 coins, one sale, three loaves on the shelf and zero carried items. [Restocking](visual/preview-045/android/restocking.png) · [Checkout](visual/preview-045/android/checkout.png) |
| Employee automation | A separate test save started at 80 receipts with a cashier and stocker. Bread and milk moved onto the shelves. The save reached 82 receipts unattended. After backgrounding, force-stop and relaunch the ledger showed 84. [Staff at work](visual/preview-045/android/automation.png) |
| Mobile sample | Pixel 7 profile, Android API 37 x86_64, fresh 8 GB data partition, 2 GB guest RAM, host RTX 4060 Ti graphics, 720 × 1280. For the staffed opening store, 62 SurfaceFlinger presentation intervals gave a median of 17.39 ms and p95 of 34.58 ms. Process PSS was 176,408 kB. |
| Desktop sample | Windows, RTX 4060 Ti, Compatibility, five wings, four staff, 13 shoppers and the Friday event. Across 240 frame intervals the median was 16.66 ms and p95 was 17.66 ms. The same pre-change scenario measured 16.66 ms and 17.40 ms. |

An initial installation on an existing read-only AVD failed with insufficient internal storage. The Android checks used a fresh isolated AVD. Physical-device frame pacing, touch ergonomics and iOS validation remain open. The previously documented SwiftShader limitation remains relevant.

# Visual QA · 0.4.0 beta

## Capture conditions

The pre-change shop at commit `fed9888` and the beta ran in Godot 4.5.1 Compatibility on Windows with an RTX 4060 Ti. The graphical capture driver used a 720 × 1280 viewport, seed 71 and isolated in-memory progress. Early, middle and final stores were rendered with the actual gameplay scenes. The staff, inventory and expansion setup for the later-stage photographs was scripted. The first-launch and touch-sales device captures came from a fresh emulator shift.

![Four matched before-and-after views](../marketing/before-after.jpg)

[Opening store](visual/after/neighborhood.png) · [Third wing](visual/after/supermarket.png) · [Fifth wing](visual/after/empire.png) · [Original captures](visual/before/)

## Review and corrections

| Review | Observed in play or in rendered frames | Change and recheck |
| --- | --- | --- |
| Casting and stock | The original racks and tinted shoppers were hard to distinguish at phone size. The reference shelves group products by packaging shape and the character references emphasize occupation and expression. | Replaced fixtures and portraits with separate painted silhouettes. Grounded feet and shelf rows, kept stock counts visible and checked the product transfer and receipt in a fresh Android shift. |
| Room progression | Bare beige space dominated the original three sampled stages. The first painted pass had recognizable rooms but little detail at the entrance. | Added hanging fixtures, baskets, delivery dolly, office and flower display in the perimeter. Reviewed doors, queues and starter routes in the second capture. |
| Motion | A single mirrored portrait did not describe lifting, turning or walking. | Introduced directional and action poses for the classic keeper, baked four stride phases for the cast and retained paper, stock and coin motion as separate, capped effects. Other outfits retain their own silhouette through lateral facing and gait animation. |
| Interface | The first painted team and stamp rows still looked alike. The longest Turkish stage title, level, stars and five-digit cash competed for header space. | Added illustrated department seals, a striped fascia, larger portraits, metal tier edges and progress meters. Separated reputation from level and fitted the cash type to its value. Reviewed full-resolution header and card crops as well as handset-scale previews. |
| Front door and rewards | The tall emulator initially showed bands against the menu illustration. Device postcard readback sometimes lost the shop texture behind the stamp. | Extended the illustration beyond the safe content frame. Held card textures until GPU readback and added a pixel-variation regression. The in-app preview and the Android system chooser were exercised. |
| Accessibility | Tiny caption detail tends to disappear before the painted silhouettes. | Kept text labels for tiers, locks, prices, stock and selection. Motion reduction disables idle sway, walking deformation, flying stock and currency bursts. Direct controls expose language, vibration, audio and quality. |

The reward references concentrate attention on a single prize. The offline report places the earned stamp above its itemized totals. Compare the actual [welcome-back report](visual/after/overnight.png), [stamp collection](visual/after/stamps.png), [studio](visual/after/studio.png) and [generated story](visual/after/comparison-story.png). The store reference scenes are denser along the perimeter. The opening shop keeps open floor between receiving, bakery and checkout for the first-sale route. Character facial detail is clearest in the menu and management portraits.

## Android inspection

Pixel 7 emulator, Android API 37 x86_64, 2048 MB guest RAM, host NVIDIA graphics. Screens were inspected at native 1080 × 2400 and a 720 × 1280 display override. Touch, language selection, startup, first stock transfer, checkout, settings scrolling, staff training, an equipment purchase, the journal and the illustrated comparison were exercised. A five-wing QA snapshot supplied four workers and an active event for crowded-store checks. The APK starts new shops at level one.

[Main menu](../marketing/screens/android-storefront.webp) · [Opening shift](../marketing/screens/android-tutorial.webp) · [First receipt](../marketing/screens/android-first-receipt.webp) · [Team](../marketing/screens/android-team.webp) · [Chicken](../marketing/screens/android-chicken.webp) · [Shop studio](../marketing/screens/android-studio.webp) · [English story card](../marketing/screens/android-card.webp)

A second 2 GB emulator using SwiftShader rendered one cream-colored region in the center of the captured frame and logged shader link failures. See the [software-renderer capture](visual/swiftshader.png). The engine's GLES canvas declares a fixed 256-entry global shader-uniform array. Its separate configurable storage buffer does not directly change this declaration. The release keeps the Compatibility backend. Physical display quality, audio loudness, vibration strength, heat and an iOS build still require devices. [Godot canvas source](https://github.com/godotengine/godot/blob/4.5.1-stable/drivers/gles3/rasterizer_canvas_gles3.cpp#L2561-L2565)
