# Market Rush: Idle Empire

Open project.godot in Godot 4.5.1 stable and press F6 on the shop scene or F5 to start the game. This milestone opens directly into a fresh Neighborhood Grocery shift. All content runs locally.

Drag on the shop floor, or use WASD or arrow keys. Walk near the bread crates, carry loaves to the matching shelf and stand at the checkout to ring up your first shopper. The highlighted floor marker and order card track the next step. Use the language button to switch between English and Turkish.

[Desktop gameplay](docs/first-shift.png) · [Android first sale in Turkish](docs/android-first-sale.png)

The local Android debug build is in `build/market-rush.apk`. It includes arm64-v8a and x86_64. To rebuild, install the 4.5.1 Android export template, configure the Android SDK, JDK and your local debug keystore in Godot, create `build/`, then run `godot --headless --export-debug Android build/market-rush.apk` from this directory. The iOS preset is a starting point for the macOS release gate.

## Run from the project directory

```sh
godot --headless --import
godot --headless --script res://tests/run.gd
godot --headless --fixed-fps 60 --script res://tests/shift.gd
godot
```

Use the console executable on Windows to see test output. The development target is 60 FPS. See docs/PROGRESS.md for executed checks, docs/QA.md for manual testing, and docs/ROADMAP.md for later milestones.
