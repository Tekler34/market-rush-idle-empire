# QA

Run the three suites and economy simulation in the README after importing the project. Use fixed 60 Hz for elapsed-time comparisons. The scene suite drives the keeper through the real stock and checkout interactions. The management suite seeds money and XP to exercise the purchase gates, actor behavior and restoration independently of early-game pacing.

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
