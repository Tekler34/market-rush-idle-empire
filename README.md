# Market Rush: Idle Empire

An offline portrait supermarket game built with Godot 4.5.1 and typed GDScript. Open project.godot and press F5. The first launch starts a Neighborhood Grocery with 250 coins. Subsequent launches restore the most recent local shift.

Drag on the floor or use WASD or arrow keys. Pick up bread at receiving, deliver it to the bakery shelf and stand at the checkout. Tap the green task banner to open missions, stamps, records and postcards. The office also has a Journal tab. Open **Store office** at the bottom of the screen to hire or train staff, buy equipment, visit another department, license products and change language or motion settings. Staff continue working while the office is open.

The cashier and shelf stocker can run the shop together. The warehouse worker prepays small deliveries and the manager's rounds temporarily speed up work. Each new wing includes a department, its own register and room for two more shoppers. All eleven products become available across five stages. Investment purchases keep 16 coins available for supplies.

[Hiring in Turkish](docs/m2-team-tr.png) · [Equipment in English](docs/m2-upgrades-en.png) · [Expanded shop on Android](docs/m2-east-wing.png)

## The shift journal

Collect coins from 20 missions and earn 48 bronze, silver and gold stamps. Daily lists follow the local calendar. Sound, vibration and optional tutorial guidance can be changed in the office. Ten shopper personalities use the register and ten timed events run during shifts. Walk up to the escaped chicken, power switch or delivery parcel to interact.

A cashier and stocker can sell available goods while you are away for up to eight hours. A warehouse worker can buy replacements using the store's working capital. The welcome-back slip shows the money available to collect. Postcards render locally at 1080 × 1920. On Android 10+ you can share from the preview. Desktop exports save to Pictures/Market Rush. The fallback displays the saved path.

[First receipt](docs/m3-first-sale.png) · [Missions](docs/m3-missions.png) · [Stamps](docs/m3-stamps.png) · [Chicken event](docs/m3-chicken.png) · [Welcome back](docs/m3-welcome.png) · [Postcard](docs/m3-postcard.png)

## Run the checks

Run these commands inside the project directory. The playable tests use an isolated session or temporary save slots. On Windows use the Godot console executable.

```sh
godot --headless --import
godot --headless --script res://tests/run.gd
godot --headless --fixed-fps 60 --script res://tests/shift.gd
godot --headless --fixed-fps 60 --script res://tests/management.gd
godot --headless --fixed-fps 60 --script res://tests/retention.gd
godot --headless --fixed-fps 60 --script res://tests/visits.gd
godot --rendering-method gl_compatibility --script res://tests/render.gd
godot --headless --fixed-fps 60 --script res://tools/simulate.gd -- --seed=17 --pace=1.0 --seconds=1500 --rewards
```

## Android debug build

The local Milestone 3 APK is `build/market-rush-v0.3.0-alpha.apk`, version 0.3.0 (3), for arm64-v8a and x86_64. Install the matching Godot export templates, configure the SDK, JDK and local debug keystore in Godot, then create the build directory and run the following command.

```sh
godot --headless --export-debug Android build/market-rush-v0.3.0-alpha.apk
```

Builds and signing material stay outside Git. See [progress](docs/PROGRESS.md) for observed results, [architecture](docs/ARCHITECTURE.md) for the save format, [QA](docs/QA.md) for device procedures and [roadmap](docs/ROADMAP.md) for the next milestone.
