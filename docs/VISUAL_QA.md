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
