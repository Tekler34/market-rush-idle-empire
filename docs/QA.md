# QA

Run the two headless scripts in README.md after importing assets. The scene test drives the actual player with actions, pushes touch events through the GUI, runs pooled shoppers, and counts simulated physics frames. It uses a fresh scene each time.

| Manual check | Procedure | Expected result |
| --- | --- | --- |
| First shift | Start the project, follow the highlighted bread crates, bakery shelf and checkout | Four loaves cost 8 and one bread receipt pays 5 |
| Physical touch | Drag with either thumb. Hold a second finger, slide outside the shop, release, then background the app | Responsive eight-direction movement, no latched input on return |
| Portrait layouts | Test 16:9, a tall notched phone and a tablet. Switch languages | Shop and controls remain inside the safe area, all captions fit |
| Airplane mode | Cold launch offline and complete ten sales | All purchases and receipts work |
| Suspension | Background and resume during a hold and during scanning | No duplicated payment. A terminated M1 process starts a fresh shift |
| Congestion | Fill both shelves repeatedly, wait at checkout, then leave the till unattended. Play for 30 minutes | FIFO service, timeouts, reusable customers and accessible aisles |
| Android gate | Install matching export templates and SDK, set a local package ID and export a debug APK to build/. Install on a test device | Verify portrait launch, gestures, suspension, cold start and frame times |
| iOS gate | Use macOS, matching templates and Xcode, supply team and bundle IDs, export the Xcode project and run on device | Verify gestures, safe area, offline launch and lifecycle |

Record device, OS, Godot version, build type and measured frame times with every hardware result. Milestone 2 adds disk persistence and its interruption matrix.
