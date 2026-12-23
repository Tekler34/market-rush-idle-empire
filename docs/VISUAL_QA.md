# Shop fittings · 0.4.29 · Owner review pending

[Compare 0.4.28 on the left with 0.4.29 on the right](visual/fittings-0429/compare.png). Identical crops from the running game. [Blender assembly](visual/fittings-0429/models.png) shows the source models only.

**Review passes.** The first offline bake showed previous model children through the next cabinet. Isolating all children corrected the overlap. The first playable pass showed bread and bottles intersecting the top emblems. Raised the crests and moved facings nearer the lip. On the second pass, raised the count plate clear of the top produce and frozen bins and placed soft light beneath each row of dark headphones. Checked rail alignment, the empty case, spacing on stepped decks and the three-product ticket. At overview scale small package detail is still hard to see.

**Godot, 720 × 1280.** Run tools/fittings_capture.gd with MARKET_CAPTURE_DIR set to a scratch path using Compatibility and fixed 60 FPS. Controlled stock, progression, camera and shop time. No player save writes.

[Empty](visual/fittings-0429/empty.png) · [Partial](visual/fittings-0429/partial.png) · [Full](visual/fittings-0429/bakery.png) · [Night](visual/fittings-0429/night.png) · [Register](visual/fittings-0429/checkout.png)

[Upgraded bakery](visual/fittings-0429/wing0.png) · [Fruit and eggs](visual/fittings-0429/wing1.png) · [Produce, water and chocolate](visual/fittings-0429/wing2.png) · [Juice and coffee](visual/fittings-0429/wing3.png) · [Frozen and electronics](visual/fittings-0429/wing4.png)

[Eight seconds of gameplay](visual/fittings-0429/shift.mp4) from tools/parcel_capture.gd. Five 48-frame clips at 30 fps with staged transitions. [Staff restock](visual/fittings-0429/unload.png) and [scanner](visual/fittings-0429/belt.png). Two milk units and one bread sold for 23 through the existing cashier logic.

**Android touch run.** [Continue](visual/fittings-0429/android-entry.png) · [Pickup](visual/fittings-0429/android-pickup.png) · [Milk shelf](visual/fittings-0429/android-shelf.png) · [Sale](visual/fittings-0429/android-sale.png) · [Settled](visual/fittings-0429/android-settled.png) · [Restart](visual/fittings-0429/android-resume.png) · [After trim request](visual/fittings-0429/android-after-trim.png)

# Architecture · 0.4.28

**Android touch run, 720 × 1280.** [Continue](visual/architecture-0428/android-entry.png) · [Four loaves](visual/architecture-0428/android-pickup.png) · [Restock](visual/architecture-0428/android-shelf.png) · [Sale](visual/architecture-0428/android-sale.png) · [Open doors](visual/architecture-0428/android-passage.png) · [Closed](visual/architecture-0428/android-return.png) · [Restart](visual/architecture-0428/android-resume.png)

These emulator frames use the existing shop save and its real trading clock.

[Blender layout study](visual/architecture-0428/blender-study.png) · [Game atlas](../assets/premium/environment/architecture.png). The study shows the opening building and the planned fixture footprints. The gallery below uses real Godot frames captured at 720 × 1280 with a staged shop, fixed camera, product quantities and clock.

| View | 0.4.27 | 0.4.28 |
| --- | --- | --- |
| Entrance | ![Before](visual/architecture-0428/before-entry.png) | ![After](visual/architecture-0428/entry.png) |
| Interior | ![Before](visual/architecture-0428/before-interior.png) | ![After](visual/architecture-0428/interior.png) |
| Street | ![Before](visual/architecture-0428/before-street.png) | ![After](visual/architecture-0428/street.png) |

**Pass one.** Replaced the strip canopy and flat label with alternating scallops, a raised cart seal and extruded lettering. Checked that the [sliding glass](visual/architecture-0428/open.png) retracts behind both pockets, the player stays visible and shutters keep the existing [night lighting](visual/architecture-0428/night.png).

**Pass two.** Separated the two words on the sign, added copper lamps and a floor border that follows exposed walls. The back wall looked as if crates were stuck on it. Moved freight to the loading apron and checked the [closed bay](visual/architecture-0428/back.png) against [delivery](visual/architecture-0428/delivery.png). [All five departments](visual/architecture-0428/full.png) after the final reveal settles. The assembly stays open for owner review.

# 0.4.27 · Ten Blender reactions

![Ten checkout reactions](visual/blender-0427/cast.png)

[12-second checkout reel](visual/blender-0427/checkout.mp4). Ten cropped Godot captures arranged in roster order. The [capture harness](../tools/expression_capture.gd) stages one existing shopper at a time, reserves and collects a loaf, starts the scan and commits a real ticket. It steps the exit at 30 Hz with two fixed 60 Hz engine ticks per video frame. The shop clock and normal arrivals are paused. The reel shows 36 frames per exit. No persistent player save was used.

The first Blender pass lost the white stars on the golden face and the bulk shopper's bow covered the mouth. Added dark sockets and lowered the bow. At gameplay scale the side-by-side comparison needed wider crops to include all three Turkish quips. These are reactions in the overhead bubble. The existing customer sheets retain their original faces and walk cycles. The body leans around the foot pivot. The low preset retains two bubble slots, overview hides them and reduced motion keeps the illustration still. Waiting, anger and disappointment keep their previous symbols. Awaiting visual review.

# v0.4.26-beta · Order and event focus

## MRCompare Android · 720 × 1280

These are real airplane-mode touches in the upgraded 0.4.25 shop, independent of the staged comparison below.

| Continue | Expanded objective | Tap event | Order during notice |
| --- | --- | --- | --- |
| ![Entry](visual/hud-0426/android.webp) | ![Detail](visual/hud-0426/android-detail.webp) | ![Instruction](visual/hud-0426/android-notice.webp) | ![Receiving](visual/hud-0426/android-route.webp) |

[Milk on shelf](visual/hud-0426/rack.webp) · [Checkout](visual/hud-0426/till.webp) · [Journal](visual/hud-0426/journal.webp) · [English](visual/hud-0426/english.webp) · [Before force-stop](visual/hud-0426/before-stop.webp) · [After restart](visual/hud-0426/resume.webp)

## Desktop · same scene across releases

The busiest case has an order, an event, a reward and a notification together. These pairs show the running game at 1080 × 1920. The capture script stages the same guest, camera, clock and inventory on cfdf004 and this build. It does not use a player save.

| Situation | 0.4.25 | 0.4.26 |
| --- | --- | --- |
| Bread order and Black Friday | ![Old order](visual/hud-0426/before-busy.webp) | ![New order](visual/hud-0426/busy.webp) |
| Mission notice | ![Old notice hides the order](visual/hud-0426/before-notice.webp) | ![Order remains actionable](visual/hud-0426/notice.webp) |

**Pass 1.** On the first Turkish frame the instruction appeared over the floor. The label had calculated a tall minimum while its width was still near zero. Constrained wrapping inside the tutorial and drawer labels, then checked [the first instruction](visual/hud-0426/start.webp). The tutorial has two lines of space until the first sale. The [compact view](visual/hud-0426/quiet.webp) keeps the progress fraction legible next to the bar.

**Pass 2.** The full Turkish receipt notification left one word on a second line when the gift counter was visible. The order layout now pairs the completion heading with the short mission title on its own line. The active order ends at y 267 instead of 313 in 720-unit coordinates. The timer stays in the same slot as rewards change. The day-close report remains a distinct action.

[Full Turkish objective](visual/hud-0426/detail.webp) · [English objective](visual/hud-0426/english-detail.webp) · [English follow view](visual/hud-0426/tall.webp). The last two captures use 1080 × 2400. The detail panel sits below the order. It closes after six seconds unless pressed or focused, on Back, a second tap, a goal change, a notice, overview or management. The drawer links to Missions. All images are lossless WebP checked against the original RGBA frames. Owner review remains open.

# v0.4.25-beta · Light across a trading day

[Eight-second lighting cycle](visual/light-0425/day.mp4) · [Noon](visual/light-0425/noon.webp) · [Sunset](visual/light-0425/sunset.webp) · [Power outage](visual/light-0425/outage.webp) · [Low quality, final wing](visual/light-0425/frozen.webp) · [Low quality, all wings](visual/light-0425/overview.webp)

| Time | 0.4.24 | 0.4.25 |
| --- | --- | --- |
| 07:00 | ![Previous morning](visual/light-0425/before-morning.webp) | ![Soft window light](visual/light-0425/morning.webp) |
| 01:00 | ![Previous night](visual/light-0425/before-night.webp) | ![Cabinet and pendant lighting](visual/light-0425/night.webp) |

**First pass.** Under the existing clock the road changed color but the cases stayed equally bright. Tracing the real windows along the north and east edges added depth. The first beams looked hard at 07:00. Long contact shadows covered the patterns below the milk and bread shelves. Night cabinet light was readable but the pendant still looked unlit.

**Second pass.** Softened the edges from sill to floor, reduced the shadow reach and opacity and placed a small warm halo at each exposed pendant. Removed fixed floor highlights that survived interior wall removal. Checked the register, shelf counters and the third-person view at phone width. During the outage active lighting goes out and stock remains readable. Some painted highlights remain in the original textures, including the bakery bulbs. These are stylized reflections and directional contact shadows. They do not simulate reflections of moving shoppers or per-pixel obstruction by furniture.

**Capture method.** The [harness](../tools/light_capture.gd) uses a fixed seed and an empty save prefix. It sets example balances, fills stock and samples the same shop and clock positions in both builds. All nine 1080 × 1920 lossless WebPs matched the original RGBA hashes. The 720 × 1280 H.264 video advances only the shop clock by one in-game tick per output frame, from 06:00 to 05:54, while the simulation takes two 60 Hz steps. The 240-frame, 30 fps clip decoded successfully. The usual four-minute day remains intact in the game. Owner review is pending.

# v0.4.24-beta · Visual review of the supermarket floor

| Same opening shop, 0.4.23 | 0.4.24 |
| --- | --- |
| ![Old floors](visual/bays-0424/before.webp) | ![Current floor and cooler](visual/bays-0424/opening.webp) |

[1 · Bakery and dairy](visual/bays-0424/bay-1.webp) · [2 · Produce and eggs](visual/bays-0424/bay-2.webp) · [3 · Vegetables, water and chocolate](visual/bays-0424/bay-3.webp) · [4 · Juice and coffee](visual/bays-0424/bay-4.webp) · [5 · Frozen and electronics](visual/bays-0424/bay-5.webp) · [English](visual/bays-0424/produce-en.webp) · [Overview](visual/bays-0424/overview.webp)

First pass. The old warm and cool floor rectangles made milk, eggs, juice and water hard to tell apart. The first cut added illustrated product strips, ten materials and a separate mat at each receiving station. A 214 × 140 mat at the third till overlapped the chocolate display. The four refrigerator tops still shared a snowflake.

Second pass. The third checkout and chocolate mats now have 9.5 ground units of clearance. Narrower receiving plates stay clear of the wall edge. The four refrigerator tops show their own enamel symbols. Number plaques and a small carton motif distinguish checkout and receiving. A final spacing check moved the cooler stock warning beyond the emblem, including when two-digit counts appear. Overview hides the printed signs and keeps the floor patterns. The long Turkish frozen-food name fits but reads small at overview distances.

These are 1080 × 1920 Compatibility captures, with the same initial seed and camera on both opening frames. The [capture script](../tools/bay_capture.gd) uses no save file. After opening, it supplies test funds and experience, buys licenses, fills stock and moves the camera through the five departments. The last overview includes employees. All nine lossless WebP conversions matched their source RGBA hashes. Owner review remains open.

# v0.4.23-beta · Product handling

[Gameplay film](visual/parcels-0423/transfer.mp4) · [Pickup](visual/parcels-0423/pickup.webp) · [Owner stocking](visual/parcels-0423/shelf.webp) · [Employee unloading](visual/parcels-0423/unload.webp)

| Moment | 0.4.22 | 0.4.23 |
| --- | --- | --- |
| Carrying four units | ![Old stack](visual/parcels-0423/before-carry.webp) | ![Hand basket](visual/parcels-0423/carry.webp) |
| Two milk cartons and bread | ![Earlier checkout](visual/parcels-0423/before-belt.webp) | ![Scanner](visual/parcels-0423/belt.webp) |

1. In the baseline the packages floated outside the wrist. The new basket draws the back and lip separately so real units can sit inside it. A review at gameplay size confirmed the handle stays with the carrier in profile. Front poses use the two hand transforms, including during a pickup.
2. Stepping through the first pass showed cartons crossing the stocker's face and an order bubble obscuring the scanner. The arc now curves around the shoulder. Units arrive in a staggered sequence. The buyer unloads the whole basket on the left, then units cross the scanner in ticket order. The order stays in the HUD while its duplicate bubble is suppressed during payment.
3. The final checkout clip uses a real three-item ticket worth 23 coins. The receipt advances the sale count once. The gameplay runner uses a temporary, unsaved shop, seed 23, timed positions, extra funds, a staff purchase and a bulk visitor. Each of five segments has 48 sampled frames. The 720 × 1280 video lasts 8 seconds at 30 fps. The lossless WebP stills were compared to the original PNGs by decoded RGBA digest.

[Android gameplay](visual/parcels-0423/android-sale.mp4) shows a separate MRCompare session in Turkish using the existing save. Review the milk cartons and the scanner between seconds 5 and 9. A 720 × 1280 ADB recording was trimmed and encoded to 30 fps for playback. This frame rate describes the video file. The [last frame before backgrounding](visual/parcels-0423/android-before.webp), [restored floor](visual/parcels-0423/android-resume.webp) and [records](visual/parcels-0423/android-records.webp) show the basket and shop state. The queue restarts at the entrance as in 0.4.22.

Dense baskets overlap individual packages at the 12-unit limit. The HUD still shows the precise count. Rear views, shoppers and alternate outfits rely on fixed grip offsets where the supplied art has no separate hands. During fast upgrades a short scan can be hard to see. Visual approval remains with the owner.

# v0.4.22-beta · Crew animation

[Watch the 12.8-second gameplay reel](visual/motion-0422/crew.mp4) · [Character tests](../tests/crew_motion.gd) · [Performance](MEMORY_OPTIMIZATION.md)

| Owner crossing the aisle | Stocker reaching | Cashier scanning |
| --- | --- | --- |
| ![Walk](visual/motion-0422/walking.webp) | ![Reach](visual/motion-0422/stocker.webp) | ![Scan](visual/motion-0422/cashier.webp) |

The [capture script](../tools/character_capture.gd) runs an isolated Windows shop in Godot 4.5.1 Compatibility with seed 47. It moves the player to test positions, injects movement, uses actual stock and customer tasks, funds staff and expansions and triggers the robot event. Each segment contains 48 game frames sampled every two simulation ticks. The cuts show walking, carrying, stocking, scanning, delivery, inspection, robot assistance and a five-department overview. No promotional frames. The three lossless WebP stills match the corresponding game PNGs after RGBA decoding.

1. At enlarged scale the first joint study showed floor pixels rising with the boots and gaps at the sleeves. Tighter boot contours and overlapping shoulders reduced the seams. The profile reuses the clear leg on the far side of the body. The [inspection tool](../tools/crew_study.gd) isolates these poses for checking. It is separate from the gameplay reel.
2. In the shop the reach pointed away from the milk cabinet. The hand now reaches up-left toward the projected shelf. The scanner points down toward the conveyor. A brief nod follows a paid ticket. Starting the walking capture behind the fridge obscured the owner. The revised test starts in the open aisle. The warehouse capture originally timed out because it waited for the old generic work pose. It now checks the task-specific pose.
3. On the Android emulator the [receipt](visual/motion-0422/android-play.webp) showed +5 after clearing the queue. [Four milk units](visual/motion-0422/android-stack.webp) and the [updated board](visual/motion-0422/android-restored.webp) appeared after restarting. These are 720 × 1280 lossless AVD captures with the decoded RGBA pixels checked against the original screencaps.

These movements use the existing cast. The profile reuses mirrored art and the rear views still depend on the supplied frames. This does not add eight fully drawn directions to the crew. Enlarged poses can show cut edges at elbows and glasses. Earned outfits retain their own legacy strips. The gap between the carried goods and the hand is visible in the reel and remains the first task for 0.4.23. Owner visual approval is pending.

# v0.4.21-beta · Neighborhood and regulars

## Android emulator checks

| Returning customer | Two regulars who share a portrait | Same list in English |
| --- | --- | --- |
| ![Turkish greeting at the entrance](visual/neighborhood-0421/android-greeting.webp) | ![Two Turkish shopper cards with stable numbers](visual/neighborhood-0421/android-tr.webp) | ![English Records with matching visit counts](visual/neighborhood-0421/android-en.webp) |

These lossless captures come from the second emulator build of 0.4.21, before the touch navigation fixes. The [live order](visual/neighborhood-0421/android-floor.webp) and [first page of four regulars](visual/neighborhood-0421/android-regulars.webp) use the existing saved shop. Each WebP was checked against the decoded RGBA of the corresponding ADB screenshot.

1. A first run showed two different shoppers with the same portrait, last item and number of visits. Both matched the regular personality. Their cards looked identical. The revised board shows a stable number only when another regular uses the same portrait. The accessible label includes it. The UI suite checks all twenty IDs across pages in both languages.
2. Tapping the five service stars after restocking and checkout showed four regulars and five repeat visits. A later receipt moved local shopper #1 to the front page with three visits and bread as the last item. The second local shopper retained #2 on the following page. The score can fall when stock runs out even while loyalty rises. During this run service fell from 66 to 59 while loyalty rose from 2 to 5.

3. On the fourth candidate a [third visit at checkout](visual/neighborhood-0421/android-checkout.webp) showed a visit number next to the actual product. Six taps on the contextual action took the shop from four regulars and five returns to five regulars and nine returns. The two local shoppers had five and three visits respectively. A swipe from a card failed to move the page, although a swipe from the page counter did. The daily report button also removed its own touch target too early. The panel now passes drags through the portrait, card and banner. Navigation waits for touch dispatch to finish.

### Delivered build

| [Editor](visual/neighborhood-0421/apk-editor.webp) | [Records after restart](visual/neighborhood-0421/apk-records.webp) | [Next page](visual/neighborhood-0421/apk-page2.webp) |
| --- | --- | --- |
| ![Saved bread aisle in the layout editor](visual/neighborhood-0421/apk-editor.webp) | ![Saved customers after relaunch](visual/neighborhood-0421/apk-records.webp) | ![Other customers on page two](visual/neighborhood-0421/apk-page2.webp) |

Dragging on a visitor card now scrolls to the [report shortcut](visual/neighborhood-0421/apk-scroll.webp). The [daily report](visual/neighborhood-0421/apk-report.webp) opened in Turkish. In the [checkout run](visual/neighborhood-0421/apk-floor.webp) the shop advanced to level 3 and recorded two more returns. The two shoppers changed places as new receipts arrived. Compare [English](visual/neighborhood-0421/apk-english.webp), [Turkish before stopping](visual/neighborhood-0421/apk-before.webp) and the Turkish page above after restart. Both local numbers stayed with the same visit counts and baskets. All APK captures above were taken at 720 × 1280 on the MRCompare emulator in airplane mode.

Owner review and native screen reader listening remain open.

## Windows simulation and memory comparisons

At 06.00 the eight seeded shop probe images and nine neighborhood images matched the 05.00 final PNG hashes, including both languages and the second page in reduced motion. Four additional graphical checks compared bounded and full street markings at the forecourt, receiving road and both side roads. Each pair matched pixel-for-pixel. Removing all stripes changed each image, confirming that all four tests exercised visible markings. The low-memory comparison also checked the opening shop and Team screen in the 720 × 1280 emulator. These were profiling builds with the previous version number. [Measurements and limitations](MEMORY_OPTIMIZATION.md).

| Turkish, 720 × 1280 | English, 720 × 1600 |
| --- | --- |
| [First visit help](visual/neighborhood-0421/empty.webp) · [Returning customer order](visual/neighborhood-0421/order.webp) | [Reduced-motion greeting](visual/neighborhood-0421/welcome-en.webp) |
| [Second checkout](visual/neighborhood-0421/paid.webp) · [Three customer records](visual/neighborhood-0421/regulars.webp) | [Fourth regular and paging](visual/neighborhood-0421/page-en.webp) |

Windows, Godot 4.5.1 Compatibility, RTX 4060 Ti, fixed 60 simulation. [Capture script](../tools/neighborhood_capture.gd) with seed 17, a staffed shop and 60 prior anonymous sales. The script controls arrival order, advances the simulation, restocks bread through the ledger, switches language and taps the stars. The same regular, VIP and bargain hunter each completed two cashier purchases. Their three returns raised the loyalty component to 3. The combined score was 73. The fourth return in English opened a second page at 78. All six lossless WebPs decoded to the same RGB hashes as the corresponding game PNGs.

1. The first pass exposed an oversized daily report row that pushed its action below the visible area. The second pass fit the shortcut beside the Records heading, clarified the empty state and added a post-payment visit number.
2. Two shoppers in the same aisle could speak the same greeting at once. The revised bubble selector shows one greeting at a time, reserves extra space by the featured order star and falls back to the product in tight spaces. A second language and longer list run showed the original English checkout text losing its arrow. The compact “Till 1” label and fitted action text keep the arrow visible.
3. The final review covered the first-visit state, order, receipt, portrait list, live language change and both paging directions. The automated input run covers the 20-profile limit, both languages and four portrait sizes. Accessible names and reduced motion were checked in Godot. Device screen readers and physical touch remain unverified. Owner review is pending.

# v0.4.20-beta · Moving a working store

[Android recording, 20 s](visual/layout-0420/android.mp4) · [Market tab](visual/layout-0420/early.webp) · [Android drag](visual/layout-0420/draft.webp) · [Checkout after moving](visual/layout-0420/checkout.webp) · [Tall fifth department](visual/layout-0420/fifth.webp)

![Real Godot captures of a shelf preview, a rejected overlap and saved positions](visual/layout-0420/layout.webp)

**Pass one.** The 720 × 1280 desktop run revealed that perspective guide lines crossed the shelves. A rapid multi-department unlock in the tall test also left a frozen ribbon above the editor. See [earlier and refined drag captures](visual/layout-0420/compare.webp).

**Pass two.** Guides now render on a temporary ground layer. Only the check or cross remains above the artwork. The preview hides transient floor effects and actors. Replayed the Turkish move, conflict, undo and checkout placement, then the English cold department with reduced motion and Low selected at 720 × 1600. The cold department uses an isolated progressed test ledger. No new art, lower texture sizes or resolution scaling were introduced. The fixed-seed Team capture was byte-identical to the previous release. Other captures can differ as routes and the layout tab changed.

**Start screen.** [0.4.19 and 0.4.20 Android settings](visual/layout-0420/settings.webp). The new settings page uses the dimmed title poster behind the controls and allows more vertical space for preferences. Entering it no longer constructs the supermarket.

**Android.** MRCompare on API 37, x86_64, 720 × 1280, host graphics, airplane mode. Installed over 0.4.19 with a 282 balance. Opened Team and Market. From the [original layout](visual/layout-0420/original.webp), moved the bread display, attempted to overlap milk with bread and cleared the warning. Moved checkout 1 and saved during Black Friday. The player picked up four bread units, restocked and served customers. The first bread sale raised 274 to 279. Four editor cycles, a default reset, Home, RUNNING_CRITICAL request, resume with the same PID, [discard prompt](visual/layout-0420/discard.webp), force-stop and restart were exercised. The [reopened shop](visual/layout-0420/reopen.webp) had 291 and the [committed arrangement](visual/layout-0420/restart.webp) was intact. Android emulator screenshots include the actual mobile safe area.

![Android restock, payment and reopening](visual/layout-0420/shift.webp)

The recording shows the editor and return to gameplay. The subsequent sale and restart are documented by the separate screenshots above. Owner review, extended low-memory device testing and iOS checks are still open.

# v0.4.19-beta · Orders and day close

[Android recording, 27.6 seconds](visual/orders-0419/android.mp4) · [Customer request](visual/orders-0419/android-start.webp) · [Carrying](visual/orders-0419/android-step0.webp) · [Restocked](visual/orders-0419/android-step1.webp) · [Paid](visual/orders-0419/android-sell.webp) · [Report](visual/orders-0419/android-clocktest.webp)

![Order, streak and closed day in Turkish](visual/orders-0419/shift.webp)

**Desktop.** Godot 4.5.1 Compatibility, 720 × 1280 and 720 × 1600. The isolated `tools/order_capture.gd` replay uses station controls and six actual transactions. It advances the playtime counter to the closing boundary for the last shots. The basket totals were three breads and four milk, revenue 51 and product cost 22. [Order](visual/orders-0419/order.webp) · [Streak](visual/orders-0419/streak.webp) · [Closing notification](visual/orders-0419/closed.webp) · [Closed day](visual/orders-0419/report.webp) · [Tall English layout](visual/orders-0419/tall.webp)

**Pass one.** The profit title wrapped to a single letter per line in the initial report. We removed automatic wrapping on fixed metric labels and kept it on the explanatory sentence. The ranked product list now fits below the metric grid. A coin crossed the new button, so flights fade at the order strip.

**Pass two.** Added a small star to the tracked shopper's existing bubble so the customer remains identifiable in a crowd. The order and clock keep separate touch targets, the overlay yields to the mission ticker and the timer uses local units. Repeated screenshots from the memory replay matched 0.4.18 byte for byte at opening, team, achievements, return, expansion, products and play. The title version changed. The comparison uses original PNGs before WebP encoding.

**Android.** MRCompare, API 37, airplane mode. Updated over 0.4.18 with 266 coins. The order strip guided pickup of four breads, shelf delivery and checkout. The till paid 20 across four receipts after 8 in stock purchases. The balance reached 278. After Home, a critical trim request and a force-stop/relaunch the report retained four sales, one order, a streak of four and gross profit of 12. A live 06:00 rollover reset Today and preserved those figures in Last day. The record and captures are from the emulator. [After relaunch](visual/orders-0419/android-restoreReport.webp) · [New day](visual/orders-0419/android-rolled.webp) · [Previous day](visual/orders-0419/android-last.webp) · [1080 × 2400](visual/orders-0419/android-tall.webp)

The event banner temporarily takes the clock position. The reward button there opens Missions during the event. The report remains accessible through Records. Phone and iOS review remain open.

# v0.4.18-beta · Market clock and passing traffic

[Android recording](visual/street-0418/android.mp4) · [Morning](visual/street-0418/morning.webp) · [Day](visual/street-0418/day.webp) · [Sunset](visual/street-0418/sunset.webp) · [Night](visual/street-0418/night.webp) · [Forecourt](visual/street-0418/crossing.webp) · [Five departments](visual/street-0418/expanded.webp) · [Reduced motion](visual/street-0418/calm.webp)

![Same market from daylight to closing light](visual/street-0418/cycle.webp)

The contact sheet above combines real Godot frames. `tools/street_capture.gd` uses an isolated game and advances the existing playtime field to sample each phase, then purchases the departments in a test fixture. Run with `MARKET_CAPTURE_DIR` set outside the project and `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/street_capture.gd`. It does not touch player saves.

1. The initial night view left a dark service walk. Added light pools and lamps to the tree verge, lit the opposite pavement and softened the heavy orange tint on grass and roads. The bakery, price tags, door and queue remained visible.
2. Added an illustrated clock below reputation and reclaimed that space for events. A first harness pass showed noon at night because directly setting the test counter skipped the model's change signal. Updated the harness to send that signal. Rechecked morning, noon, sunset, night and a live Android cycle. The HUD avoids a collision between the event and reward buttons.
3. Repeated Team → Achievements → floor four times. The interior rectangle from (20,270) to (700,1030) matched pixel for pixel between first and fourth visits for both cards. It also matched 0.4.17 in the separate Team probe. In the paired title images, differences were confined to the version digits.

## Android

The 46-second silent [recording](visual/street-0418/android.mp4) joins two real-time emulator clips with a cut between dusk and the night sale. The 720 × 1280, 30 fps output is an encoding choice. The emulator used API 37 x86_64 with host graphics, airplane mode and approximately 2 GiB of RAM. Actual game captures show [day](visual/street-0418/android-midday.webp), [dusk](visual/street-0418/android-twilight.webp), [checkout](visual/street-0418/android-trade2.webp), [employees](visual/street-0418/android-repeatTeam3.webp), [missions](visual/street-0418/android-repeatJournal3.webp) and [1080 × 2400 with an event](visual/street-0418/android-tall.webp).

The 0.4.17 save continued after an in-place APK update. Zoom buttons, the passing vehicles and the first three contextual actions worked. The basket picked up four loaves for 8, restocked the shelf and made the first sale for 5. The balance went from 250 to 242 to 247. Further sales took it to 262. The same process survived a critical trim request and [Home and return](visual/street-0418/android-resumed.webp). On [cold restore](visual/street-0418/android-restored.webp) the chicken event completed and paid its existing 4. A [second force-stop and restart](visual/street-0418/restart.webp) retained 266 and the four unclaimed rewards, with the clock continuing across the save. Visitors re-enter at the door as before.

[Memory observations and limitations](MEMORY_OPTIMIZATION.md) include a low-memory exit in the previous build. No physical device test or visual sign-off for this beta.

# v0.4.17-beta · Customer requests and payments

[Before and after on Android](visual/live-0417/compare.webp) · [Emulator video](visual/live-0417/android.mp4) · [Tall English layout](visual/live-0417/android-tall.webp)

The comparison uses 0.4.16 on the left and 0.4.17 on the right. Both show live sessions, so visitors and elapsed time differ. The Android video is a silent recording of the game on an API 37 emulator at 720 × 1280, encoded at 540 × 960. It is separate from the physical phone test.

![A request, a restock trip and a sale](visual/live-0417/sale.webp)

In airplane mode the [Turkish hint](visual/live-0417/android-ask.webp) showed three waiting for milk. Tapping the hint took the keeper to receiving. [Four units in the basket](visual/live-0417/android-carry.webp) cost 16, reducing cash from 279 to 263. Restocking and processing three [sales at 9](visual/live-0417/android-sale.webp) brought cash to 290. Later the emulator accepted a critical trim request. The same process resumed from Home. After a subsequent force-stop and relaunch, [the store](visual/live-0417/android-resumed.webp) restored the later balance of 270 and four milk units. The tall 1080 × 2400 run also switched languages in both directions.

## Refinement

1. The first +5 tag overlapped the checkout number. A shopper passing the keeper lost the reaction cue. Shifted the receipt left of the lane and allowed a 44-unit lateral offset before suppressing a blocked bubble. Checked the [request](visual/live-0417/request.webp), [successful exit](visual/live-0417/happy.webp) and [waiting state](visual/live-0417/waiting.webp).
2. Coins disappeared behind the mission strip. Separated the flight drawing from the speech layer and kept only the coin path above the HUD. Checked the trajectory on the graphical run and on Android. The harness now fails if background focus interrupts its first restock or sale.

With a writable `MARKET_CAPTURE_DIR`, run `godot --rendering-method gl_compatibility --fixed-fps 60 --script res://tools/live_capture.gd` in the foreground. It uses an isolated game, then a seeded [five-department rush](visual/live-0417/rush.webp) with four employees and thirteen shoppers. [Overview](visual/live-0417/overview.webp) hides reactions. The stress scene is a test fixture, not a customer cap change.

## Galaxy A36

Fresh install on SM-A366B, 1080 × 2340, Android API 37. The Turkish floor appeared and a touch at the checkout action led to the first sale. The balance changed from 228 to 233 and the tutorial advanced to a reward. Checked the positive reaction, stock warning, carrying and waiting queue. The owner also interacted with the game during the session. No repeatable tap benchmark is inferred from the session. Device screenshots remain local. See the [memory record](MEMORY_OPTIMIZATION.md). Owner visual approval is pending.

# v0.4.16-beta · HUD review

[Opening comparison](visual/hud-0416/compare-opening.webp) · [Expanded comparison](visual/hud-0416/compare-expanded.webp) · [Original-size opening](visual/hud-0416/opening.webp) · [Five departments](visual/hud-0416/expanded.webp)

The left frames show 0.4.15. The right frames show 0.4.16. Both are rendered by the same fixed-step probe. The expanded view uses an isolated store with purchased departments, stocked fixtures and four employees. Source frames are 720 × 1280. The comparison pairs use smaller previews.

1. The first pass replaced plain cream text controls with a cream objective, an illustrated guide, enamel counters and blue, green and purple actions. Centered icons covered labels in the map, gift and station buttons. Leading alignment, fixed padding and nine-patch margins separated the text and preserved the corners.
2. Moved receiving labels above the interaction site and put real shelf counts at the upper right. The map now suppresses guidance arrows and proximity labels. Switched from darkened stars to translucent unfilled stars. At 720 × 1280 the player, bakery, refrigerator and van sample rectangles matched the baseline at every one of 32,361 RGB pixels. The rectangles use exclusive right and bottom edges at (219,577,304,689), (383,384,492,485), (460,558,566,630) and (0,350,60,420). This checks selected world details only. The illustrated HUD, wall lettering, signs and markers intentionally differ.
3. Switching the live Android floor between [English](visual/hud-0416/android-english.webp) and [Turkish](visual/hud-0416/android-turkish.webp) identified a wall sign that retained the previous language. It now redraws on translation changes with the same heavy face as the menus. Both locales and 720 × 1280 and 1080 × 2400 layouts passed the HUD checks.

**Android evidence.** [Gameplay recording](visual/hud-0416/android.mp4) · [Carry](visual/hud-0416/android-carry.webp) · [Restock](visual/hud-0416/android-restock.webp) · [Checkout](visual/hud-0416/android-checkout.webp) · [Team](visual/hud-0416/android-crew.webp) · [Map](visual/hud-0416/android-map.webp) · [Resume](visual/hud-0416/android-resume.webp) · [Restart](visual/hud-0416/android-restored.webp) · [After trim](visual/hud-0416/android-trim.webp) · [Tall layout](visual/hud-0416/android-tall.webp)

The 23.7-second recording uses Android screenrecord on the API 37 emulator, encoded at 540 × 960 and 30 fps for sharing. The video rate is an encoding setting. The game ran with airplane mode enabled. Continue restored the existing save. The wallet moved from 263 to 255 on pickup of four bread and reached 275 after checkout. The app resumed in the same process both on the floor and in the team sheet. A force-stop and restart changed process ID and restored 275 and Turkish. Android logged shader cache misses and -19 surface disconnect messages during lifecycle checks. No script or fatal exception appeared in the captured log. [Memory observations](MEMORY_OPTIMIZATION.md) include run-to-run variability. Physical phones and iOS remain untested. Owner review is pending.

# v0.4.15-beta · Gameplay menus

[Android walkthrough](visual/menus-0415/android.mp4) · [Team before and after](visual/menus-0415/compare-hiring.webp) · [Equipment before and after](visual/menus-0415/compare-upgrade.webp) · [Journal before and after](visual/menus-0415/compare-missions.webp)

The comparisons pair the 0.4.14 checkout on the left with 0.4.15 on the right. Each frame came from the same Godot capture scenario. Fixtures, staff and wallet values in the desktop scenario are seeded for review. The Android frames came from playing the installed local build. The video is the first 20 seconds of an emulator screen recording, encoded at 540 × 960 for review.

**Iteration.** The first pass exposed labels expanding vertically over faces and an XP bar covering the Turkish store level. A fixed single-line rank badge and shorter localized level string separate the two regions. The second pass moved available rewards to the beginning of the journal and raised the illustrated dock above its button surfaces. A further pass reduced the empty sheet area on tall screens, separated mission and stamp counts, fixed a duplicate translation key and added tests for raw price placeholders. A clipped pair of tiles at the bottom signals that the list scrolls. On short screens, long staff assignments can require scrolling to the last row.

| Desktop render | Views |
|---|---|
| 1080 × 1920, Turkish | [Team](visual/menus-0415/tr-hiring.webp), [training](visual/menus-0415/tr-training.webp), [equipment](visual/menus-0415/tr-upgrade.webp), [market](visual/menus-0415/tr-wing.webp), [products](visual/menus-0415/tr-product.webp) |
| 1080 × 1920, Turkish | [Missions](visual/menus-0415/tr-missions.webp), [badges](visual/menus-0415/tr-badges.webp), [offline](visual/menus-0415/tr-offline.webp), [settings](visual/menus-0415/tr-settings.webp), [studio](visual/menus-0415/tr-customize.webp) |
| 1080 × 2400, English | [Team](visual/menus-0415/en-hiring-tall.webp), [missions](visual/menus-0415/en-missions-tall.webp), [equipment](visual/menus-0415/en-upgrade-tall.webp) |

Run `tools/management_capture.gd` with the Compatibility renderer, `--fixed-fps 60` and a fresh `MARKET_CAPTURE_DIR` output directory. Repeat with `-- --tall`. Both runs cover Turkish and English. The automated management checks also cover 720 × 1280, 1179 × 2556 and 1440 × 3200.

**Android.** MarketRushQA x86_64 AVD, API 37, host GPU (RTX 4060 Ti), reported MemTotal 2,013,508 kB. Airplane mode on. Display override 720 × 1280. Opened the [shop](visual/menus-0415/android-floor.webp), [team](visual/menus-0415/android-team.webp) and upgrades. Tested Android Back, repeated dock tap, [collecting four units](visual/menus-0415/android-pickup.webp), [stocking](visual/menus-0415/android-stocked.webp) and checkout. The wallet moved from 250 to 242 to 247. The [journal](visual/menus-0415/android-claims.webp) and [first reward](visual/menus-0415/android-reward.webp) showed a single increase to 248. A second tap on the collected entry paid nothing. Additional customers checked out while the player remained at the till. After force-stop and restart the wallet held 263, Turkish persisted and [the claimed entry stayed out of the ready group](visual/menus-0415/android-restart-list.webp). Switched to English and checked the [products](visual/menus-0415/android-goods.webp) and [settings](visual/menus-0415/android-settings.webp). Hiring, training and successful equipment purchases used the desktop suites. The emulator run stayed at store level 1.

**Memory.** Windows Godot 4.5.1 Compatibility, RTX 4060 Ti, `tools/memory_probe.gd` fixed-step 720 × 1280. Values are texture MiB, not process totals.

| Scene | 0.4.14 | 0.4.15 |
|---|---:|---:|
| Title | 21.89 | 21.72 |
| Opening | 33.73 | 33.92 |
| Staff | 36.38 | 38.10 |
| Stamps | 37.42 | 39.04 |
| Return | 35.73 | 36.51 |
| Fully expanded | 45.28 | 46.33 |
| All products | 45.28 | 47.17 |

The illustrated menus and font add up to 1.89 MiB over the prior build in these samples. The intermediate staff frame used 39.97 MiB before consolidating type sizes. Android dumpsys meminfo PSS snapshots were 156.5 MiB at title, 159.1 on the floor, 163.7 on staff, 166.7 on equipment and 172.6 in the journal. These single samples give no physical-device frame-rate or sustained-memory guarantee. Owner review, physical Android and iOS remain open.

# v0.4.14-beta · Full-resolution memory review

The same seeded desktop scene was captured at 720 × 1280 with both revisions. The product view matched pixel for pixel. In the expanded overview, 389 of 921,600 RGB pixels differed, by at most four levels per channel. Atlas sampling coordinates changed. The [source-pixel test](ASSET_VALIDATION.md) independently verifies every visible frame pixel before rendering. Title version text and initial camera settling differ between the two revisions because the new floor first initializes at the real viewport size.

| Desktop view | 0.4.13 | 0.4.14 |
| --- | --- | --- |
| Five departments | [Original PNG](visual/memory-0414/expanded-0413.png) | [Optimized PNG](visual/memory-0414/expanded-0414.png) |
| Product cards | [Original PNG](visual/memory-0414/products-0413.png) | [Optimized PNG](visual/memory-0414/products-0414.png) |

Android screenshots below come from the actual local beta on MarketRushQA. The expanded store uses a five-section QA save. [Memory results](MEMORY_OPTIMIZATION.md)

- [Title](visual/memory-0414/android-menu.webp) · [Opening](visual/memory-0414/android-open.webp) · [Store plan](visual/memory-0414/android-market.webp)
- [Pickup](visual/memory-0414/android-pickup.webp) · [Bread rack](visual/memory-0414/android-shelf.webp) · [Payment](visual/memory-0414/android-sale.webp) · [Restart](visual/memory-0414/android-recover.webp)
- [Offline receipt](visual/memory-0414/android-offline.webp) · [Overview](visual/memory-0414/android-full.webp) · [Staffed store](visual/memory-0414/android-live.webp)
- [Live staff](visual/memory-0414/android-team.webp) · [Upgrades](visual/memory-0414/android-upgrades.webp) · [Journal](visual/memory-0414/android-missions.webp)

# v0.4.13-beta · The garden promenade

[First sale on Android, 19.8 s](visual/promenade-0413/android.mp4) · [Opening comparison](visual/promenade-0413/compare-opening.webp) · [Fully expanded comparison](visual/promenade-0413/compare-stage-5.webp)

The left half is the previous 0.4.12 release. The right half is this build. The comparisons scale actual running game frames equally. The scene, lighting and user interface all come from Godot.

## Reference review and iterations

The public Google Play screenshots for [My Mini Mart](https://play.google.com/store/apps/details?id=com.KisekiGames.smart) informed the open paths and quick reading of stock. [Supermarket Village](https://play.google.com/store/apps/details?id=com.codigames.supermarket.village.farm.craft.tycoon) informed the illustrated menu hierarchy and product cues. [Idle Supermarket Tycoon](https://play.google.com/store/apps/details?id=com.codigames.market.idle.tycoon) informed the visual separation of service stations and shoppers. The comparison covers listing images only. Gameplay checks cover Market Rush itself.

1. The old opening framed narrow crossings between similarly spaced fixtures. We widened each cell, staggered cases and put illustrations on the supply racks. An emerald header, short cream objective and new illustrated controls leave the central aisle open. Cherry trees and a parasol terrace frame the store from the outside.
2. The first route test exposed a notice intercepting the tap on bread. The ticker now ignores touch. The waiting line had a position beside the keeper, so we moved the cashier behind the scanner and separated the queue into return lanes. Employee cards report live assignments and product cards show actual shelf fill. The glass frontage and promenade light up during the existing night discount.
3. The final Android run verified the three green actions, the paid sale, language switch, team and upgrades, five saved shop sizes, a return from overview and the product gauges. The manager card on short phones needs a vertical scroll. The courtyard remains decorative. The final overview prioritizes the five department locations over reading individual product counts. Owner review remains open.

## Gameplay gallery

| View | Captures |
| --- | --- |
| Android tutorial | [Title](visual/promenade-0413/android-front.webp) · [Start](visual/promenade-0413/android-open.webp) · [Pickup](visual/promenade-0413/android-pickup.webp) · [Fill](visual/promenade-0413/android-shelf.webp) · [Payment](visual/promenade-0413/android-paid.webp) · [Restart](visual/promenade-0413/android-recover.webp) |
| Android overview | [1](visual/promenade-0413/android-stage1.webp) · [2](visual/promenade-0413/android-stage2.webp) · [3](visual/promenade-0413/android-stage3.webp) · [4](visual/promenade-0413/android-stage4.webp) · [5](visual/promenade-0413/android-stage5.webp) · [Follow](visual/promenade-0413/android-floor5.webp) |
| Android management | [New team](visual/promenade-0413/android-staff.webp) · [Live staff](visual/promenade-0413/android-hired.webp) · [Upgrades](visual/promenade-0413/android-upgrade.webp) · [Stock](visual/promenade-0413/android-products.webp) · [Offline](visual/promenade-0413/android-start2.webp) |
| 1080 × 1920 desktop | [Opening](visual/promenade-0413/opening.webp) · [Stocked](visual/promenade-0413/stocked.webp) · [Team](visual/promenade-0413/staff-tr.webp) · [Restock](visual/promenade-0413/restock.webp) · [Queue](visual/promenade-0413/rush-queue.webp) |
| Site | [Terrace](visual/promenade-0413/terrace.webp) · [Crossing](visual/promenade-0413/parking.webp) · [Night](visual/promenade-0413/evening.webp) · [Night overview](visual/promenade-0413/evening-map.webp) |
| 1080 × 2400 desktop | [Training](visual/promenade-0413/tr-training.webp) · [Upgrades](visual/promenade-0413/en-upgrade.webp) · [Products](visual/promenade-0413/tr-product.webp) · [Missions](visual/promenade-0413/tr-missions.webp) |

For desktop captures set `MARKET_CAPTURE_DIR` outside the project. Run `tools/environment_capture.gd -- --profile`, `tools/interior_capture.gd -- --evening` and `tools/management_capture.gd -- --tall` via Godot's script flag. The tools use isolated progress, forced event selection and controlled camera positions for inspection, including exterior close-ups. The Android video follows the existing initial save. Android stages 1–5 below the tutorial use the isolated desktop saves to inspect department layouts.

# v0.4.12-beta · Interior review

**Awaiting owner review.** The left half of each comparison shows v0.4.11, the right half v0.4.12. Both sides come from the interactive shop. No concept pixels or mock panels have been composited over gameplay.

[Opening comparison](visual/interior-0412/compare-opening.webp) · [Expanded comparison](visual/interior-0412/compare-stage-5.webp) · [Android gameplay, 18 seconds](visual/interior-0412/android.mp4) · [Memory results](MEMORY_OPTIMIZATION.md)

![Opening shop before and after](visual/interior-0412/compare-opening.webp)

## Iterations

[Three consecutive in-engine passes, left to right](visual/interior-0412/refinement.webp)

1. The initial lit cabinets were easier to distinguish from the original empty shelving, but product spacing was uneven, receiving still resembled loose boxes and the first follow view cropped the new checkout. Introduced steel receiving stands with a carton marker, a conditional tray and warm service flooring. Pulled the opening camera inward and reduced its zoom.
2. At phone width the painted cabinet silhouettes alone failed to distinguish all four chilled products. Attached live product names to the leading lips and kept quantities contextual. Adjusted rows for tilted produce, freezer and electronics trays. An expanded-capacity bakery now uses its own glazed display. Checked occlusion on occupied approaches, the overhead view, the normal and reduced-motion states, and checkout markers in both close and distant views.

The v8 reference has a denser store, taller branded signs and long contiguous wall runs. The current floor retains the existing walkable approaches and one active selling point per licensed category. It has more open floor, short cabinet runs, shared cooler bodies, painted reflections and a smaller bakery. There is no long wall-mounted shelving set or second interactive gondola face. Shoppers can briefly overlap small product labels and counts in a crowded queue. Close-up camera edges can crop part of a neighboring checkout. Separate architectural artwork is still desirable. No extra customer skins, filler goods or permanent fake stock were introduced.

## Evidence

Desktop captures use the Compatibility renderer at 1080 × 1920. The capture tools start an isolated ledger, seed progress and available inventory, move the keeper to departments and run the actual simulation. The stocker frame follows a detected stock increase. The Friday scene uses the existing event and capped customer pool. These images show controlled test scenarios, not real player balances.

| Subject | Screenshots |
|---|---|
| Opening and lighting | [Opening](visual/interior-0412/opening.webp) · [Empty](visual/interior-0412/empty.webp) · [Stocked](visual/interior-0412/stocked.webp) |
| Bakery | [Timber cabinet](visual/interior-0412/bread.webp) · [Glazed upgrade](visual/interior-0412/bakery-case.webp) |
| Refrigeration | [Milk](visual/interior-0412/milk.webp) · [Eggs](visual/interior-0412/eggs.webp) · [Freezer](visual/interior-0412/frozen.webp) |
| Produce | [Fruit](visual/interior-0412/fruit.webp) · [Vegetables](visual/interior-0412/vegetables.webp) |
| Beverages | [Water](visual/interior-0412/water.webp) · [Juice](visual/interior-0412/juice.webp) |
| Island, endcap and table | [Coffee gondola](visual/interior-0412/coffee.webp) · [Chocolate](visual/interior-0412/chocolate.webp) · [Electronics](visual/interior-0412/electronics.webp) |
| Live staff and checkout | [Restock](visual/interior-0412/restock.webp) · [Checkout lanes](visual/interior-0412/checkouts.webp) · [Friday queue](visual/interior-0412/rush-queue.webp) · [Friday overview](visual/interior-0412/overview.webp) |
| Existing management screens | [English](visual/interior-0412/hiring-en.webp) · [Turkish](visual/interior-0412/staff-tr.webp) |
| Purchased layout, desktop | [1](visual/interior-0412/stage-1.webp) · [2](visual/interior-0412/stage-2.webp) · [3](visual/interior-0412/stage-3.webp) · [4](visual/interior-0412/stage-4.webp) · [5](visual/interior-0412/stage-5.webp) |
| Android emulator, 720 × 1280 | [1](visual/interior-0412/android-stage1.webp) · [2](visual/interior-0412/android-stage2.webp) · [3](visual/interior-0412/android-stage3.webp) · [4](visual/interior-0412/android-stage4.webp) · [5](visual/interior-0412/android-stage5.webp) |
| Android lifecycle | [Game in progress](visual/interior-0412/android-active0.webp) · [648 sales after restart](visual/interior-0412/android-restart.webp) |

The 540 × 960 H.264 video is a direct ADB screen recording with Android metadata tracks removed. The AVD used 2 GiB of RAM and host graphics in airplane mode. It does not establish physical-device image quality, touch latency or thermal performance.

# v0.4.11-beta · Management review

[Concept, v0.4.10 and v0.4.11 hiring screen](visual/management-0411/comparison.webp) · [Three implementation captures](visual/management-0411/refinement.webp)

First pass revealed price digits wrapping vertically and the shop disappearing behind the sheet. The next pass kept prices together, restored the world backdrop and increased portrait and text size. The final pass moved the rank onto the portrait, strengthened selected surfaces and slider contrast, shortened the Turkish license state and increased receipt padding.

| Screen | Turkish | English |
|---|---|---|
| Hiring | [TR](visual/management-0411/tr-hiring.webp) | [EN](visual/management-0411/en-hiring.webp) |
| Training | [TR](visual/management-0411/tr-training.webp) | [EN](visual/management-0411/en-training.webp) |
| Equipment | [TR](visual/management-0411/tr-upgrade.webp) | [EN](visual/management-0411/en-upgrade.webp) |
| Expansion | [TR](visual/management-0411/tr-wing.webp) | [EN](visual/management-0411/en-wing.webp) |
| Licenses | [TR](visual/management-0411/tr-product.webp) | [EN](visual/management-0411/en-product.webp) |
| Missions | [TR](visual/management-0411/tr-missions.webp) | [EN](visual/management-0411/en-missions.webp) |
| Achievements | [TR](visual/management-0411/tr-badges.webp) | [EN](visual/management-0411/en-badges.webp) |
| Settings | [TR](visual/management-0411/tr-settings.webp) | [EN](visual/management-0411/en-settings.webp) |
| Welcome back | [TR](visual/management-0411/tr-offline.webp) | [EN](visual/management-0411/en-offline.webp) |
| Cosmetics | [TR](visual/management-0411/tr-customize.webp) | [EN](visual/management-0411/en-customize.webp) |

The gallery uses the running Godot scene at 1080 × 1920. [Tall training](visual/management-0411/tall-tr-training.webp) and [tall receipt](visual/management-0411/tall-tr-offline.webp) show 1080 × 2400. Layout checks covered 720 × 1280, 1080 × 1920, 1080 × 2400, 1179 × 2556 and 1440 × 3200.

**Android smoke test.** Preview45 emulator, Android 37, x86_64, host graphics, 2 GiB RAM, 720 × 1280, airplane mode. Installed the debug APK over an existing five-department save. Claimed 18,174 net coins for 430 minutes away. One process exited with Android LOW_MEMORY. After a cold launch the training purchase for 570 coins advanced the cashier from rank 1 to 2. Tested upgrades, badges, product scrolling, settings and force-stop/restart. The store retained five wings and the cashier's new rank. The foreground Settings sample measured median 17.12 ms, p95 35.36 ms over 63 intervals and PSS 220,623 KiB. Physical Android and iOS checks and owner visual approval remain open.

[Android receipt](visual/management-0411/android-return.webp) · [Purchase confirmation](visual/management-0411/android-confirm.webp) · [Trained cashier](visual/management-0411/android-trained.webp) · [Android settings](visual/management-0411/android-settings.webp)

# v0.4.10-beta · Owner visual review

The leftmost image in the first comparison is the supplied illustration. All gameplay images are Godot viewport captures or Android screen captures. The reference has denser merchandise, more landscaping and more detailed corner and roof finishes than the running game. The playing floor retains its real stock, navigable aisles and existing population limits. Owner approval is pending.

[Concept and opening scene comparison](visual/environment-0410/review.webp) · [Previous and current expanded buildings](visual/environment-0410/overview-comparison.webp) · [First and final storefront passes](visual/environment-0410/refinement.webp)

## Scene gallery

| Subject | Actual captures |
| --- | --- |
| Building and entry | [Opening](visual/environment-0410/opening.webp) · [Facade](visual/environment-0410/storefront.webp) · [Door open](visual/environment-0410/glass-entrance.webp) |
| Exterior inspection camera | [Parking](visual/environment-0410/parking.webp) · [Receiving court](visual/environment-0410/delivery.webp) · [Landscaping](visual/environment-0410/landscaping.webp) |
| Purchased footprint | [1](visual/environment-0410/stage-1.webp) · [2](visual/environment-0410/stage-2.webp) · [3](visual/environment-0410/stage-3.webp) · [4](visual/environment-0410/stage-4.webp) · [5](visual/environment-0410/stage-5.webp) |
| Management text and prices | [Turkish hiring](visual/environment-0410/hiring-tr.webp) · [English hiring](visual/environment-0410/hiring-en.webp) · [Turkish training](visual/environment-0410/staff-tr.webp) · [English training](visual/environment-0410/staff-en.webp) |
| Mission notice | [Turkish](visual/environment-0410/notification-tr.webp) · [English](visual/environment-0410/notification-en.webp) |
| Android | [Follow camera](visual/environment-0410/android-play.webp) · [Overview](visual/environment-0410/android-overview.webp) · [Employees](visual/environment-0410/android-staff.webp) · [Reopened game](visual/environment-0410/android-restart.webp) |

The desktop gallery is 1080 × 1920. The gameplay recording contains 551 live viewport frames at 24 fps, 540 × 960, lasting 22.96 seconds. The evidence harness moves the player and seeds demonstration funds, purchases the departments through game rules and runs the actual shoppers and employees. The last sequence recorded one new receipt. [Gameplay video](visual/environment-0410/gameplay.mp4)

## Visual passes and regression findings

1. At phone size the first storefront had a thin stripe in place of an awning and violet asphalt. Increased the canopy depth and valance, gave the entrance a larger letterboard and remapped the pavement sample to neutral asphalt. Separated the exterior inspection camera from the player-follow update for genuine close views.
2. The western walk and parking approach looked bare. Added edged planting beds, street trees, wheel stops, a transfer aisle, cart-corral rails, contact shadows and wall piers. Softened the change between receiving and the main tile floor. Rechecked every stage for exterior props inside purchased departments.
3. Tested long Turkish mission copy, hiring prices, training cards and disabled actions. The first disabled text treatment was too dark on the supplied button. Changed it to bright cream over a shaded backing and added a minimum 4.5:1 contrast test against the brightest tinted backing. Reviewed the corrected Turkish hiring capture at phone size.

The five-department checkout regression initially exposed a ten-second total route timeout. The shopper now resets its stalled-travel watchdog on waypoint progress. The department test runs the actual cashier and stocker at the far end of the building. A save fixture with inconsistent XP and sales was corrected to satisfy the existing save validator.

## Measurements and limits

Godot 4.5.1 Compatibility, Windows, RTX 4060 Ti. Each desktop stage included four employees, the Friday event and the stage's capped customer count. The sample used 30 warm-up frames and 180 measured frames in the overview. Texture memory is the viewport process's engine-reported texture memory. Timing includes the configured frame cap.

| Stage | Customers | Standard median / p95 (ms) | Low median / p95 (ms) | Standard median world draw calls |
| --- | ---: | ---: | ---: | ---: |
| 1 | 5 | 16.66 / 16.83 | 33.33 / 33.84 | 170 |
| 2 | 7 | 16.66 / 17.04 | 33.34 / 33.87 | 252 |
| 3 | 9 | 16.66 / 16.96 | 33.34 / 33.91 | 326 |
| 4 | 11 | 16.66 / 17.01 | 33.33 / 33.99 | 355 |
| 5 | 13 | 16.67 / 17.09 | 33.31 / 34.20 | 427 |

[Standard profiler data](visual/environment-0410/desktop-profile.csv) · [Low profiler data](visual/environment-0410/desktop-profile-low.csv)

Installed the final debug APK on the API 37 x86_64 emulator, host graphics, 2 GiB guest RAM, 720 × 1280. With airplane mode active, resumed the five-department save, collected offline earnings, moved by touch, opened the overview and team, sent the application to the background, force-stopped and cold-reopened it. The final lifecycle test preserved the four staff records, language, upgrades, five departments, 2,315 sales, 2,315 XP and 114,811 coins. Android SurfaceFlinger reported 62 overview presentation intervals, median 16.31 ms and p95 27.34 ms. Total PSS was 199,080 KiB. This short emulator sample does not measure physical-device FPS. Physical Android, iOS and SwiftShader rendering were not retested in this pass. The emulator used host graphics.

The rear loading shutter and delivery truck are decorative. The employee's actual task still ends at the corresponding indoor receiving fixture. Overview detail is necessarily smaller than the reference illustration and the complete facade does not fit at follow zoom in the final stage. The next review decision is the visual treatment of the building and street.

# v0.4.9-beta visual review

The baseline captures are from the v0.4.8 code before the world or interface was modified. The new desktop captures come from running Godot with isolated game state and real purchases, actors and checkout. The first five department views are also available at 1080 × 2400. [1080 × 1920 gallery](visual/ui-map-049/after/) · [1080 × 2400 gallery](visual/ui-map-049/tall/) · [Android screenshots](visual/ui-map-049/android/)

| Review | Observation and change | Evidence |
| --- | --- | --- |
| Opening composition | Removed the embedded world rectangle. During the first implementation the reputation stars collided with the level label, the instruction ended in an ellipsis and menu icons touched their upper edges. Added a separate reputation capsule, space for two mission lines and menu padding. | [Baseline and final](visual/ui-map-049/compare-stage-1.webp) · [First iteration](visual/ui-map-049/pass1/stage-1.webp) |
| Map and camera | The five departments share a compact physical footprint. Removed redundant street furniture on interior joins and limited follow drift near the exterior. The overview marks the purchased departments, while local zoom keeps individual shelf items visible. | [Overview comparison](visual/ui-map-049/compare-overview.webp) · [Expansion preview](visual/ui-map-049/after/expansion-preview.webp) |
| Management and accessibility | Added textured sheet surfaces and actions. A second pass replaced low-contrast disabled-button numerals on the offline receipt with dark read-only values. Split the low graphics preset from the empty-stock translation. | [Team comparison](visual/ui-map-049/compare-staff.webp) · [Offline receipt](visual/ui-map-049/after/offline.webp) |
| Input | The first real Android two-pointer check exposed a difference between direct joystick tests and native dispatch. Enabled Android scale recognition, routed floor touch ownership at the root and added viewport-level regression checks. | [Pinch start](visual/ui-map-049/android/pinch-before.webp) · [Pinch result](visual/ui-map-049/android/pinch-after.webp) |

The film contains 448 real rendered frames at 24 fps, 540 × 960. The keeper moves, the office opens, departments are purchased along both axes, overview and zoom change and the closing sequence records an additional paid receipt. [Gameplay video](visual/ui-map-049/gameplay.mp4)

## Performance and compatibility

Godot Compatibility on Windows with an RTX 4060 Ti sampled 180 frames per stage after warmup at 1080 × 1920. All four employees and the existing customer cap were active during a Black Friday event. Median frame times were 16.66–16.67 ms, with p95 between 16.80 and 17.25 ms. World draw calls ranged from 99 to 158 and reported texture memory from 121.5 to 128.4 MB. [Stage-by-stage measurements](visual/ui-map-049/desktop-profile.csv)

Android API 37, x86_64, 2 GB guest RAM, host GLES, five departments and four employees. In a 62-interval SurfaceFlinger sample under the standard preset, median presentation interval was 16.63 ms and p95 18.33 ms. Total PSS was 204,429 KiB. A low-preset sample measured 33.48 ms median, 35.59 ms p95 and 203,370 KiB PSS. These are short emulator samples. Native-resolution capture also exercised 1080 × 2400. Touch navigation, live automation, offline receipt, airplane mode, backgrounding and force-stop restoration were exercised. The final APK also bought four expansions through their confirmation buttons using an isolated funded one-department QA save. Each purchase persisted the expected department count. The emulator’s prior slots were restored byte for byte afterward. [Purchase preview](visual/ui-map-049/android/purchase-preview.webp) · [Fifth purchased department](visual/ui-map-049/android/bought-5.webp) · [Product licenses](visual/ui-map-049/android/product-licenses.webp) · [Cosmetics](visual/ui-map-049/android/customization.webp) · [Statistics](visual/ui-map-049/android/statistics.webp)

The same APK on a software-only SwiftShader API 37 emulator failed to link GLES fragment shaders. Logcat reported active uniforms exceeding GL_MAX_FRAGMENT_UNIFORM_VECTORS (261). Physical Android performance, iOS notch and gesture behavior, iOS export/signing, haptics and sustained thermal behavior still require devices. Player and employee directional limits from pack v3 still apply. Customer art and eight headings use pack v4. A separate full-resolution approved v5 mockup was not available for direct comparison.

# Customer art approval · v0.4.8-beta

![Previous and current customer artwork in the shop](visual/customers-048/comparison.jpg)

The comparison uses a single pooled shopper in the running shop, dressed in each existing personality in turn. The two crops for each type share the same camera, position and floor. The first uses the previous portrait, the second uses the v4 look. A separate pass drove all eight projected directions on the shop floor. The runtime hold around octant boundaries reduces changes of facing during small path corrections. [Eighty directional views](visual/customers-048/directions.jpg)

| Customer | Customer |
| --- | --- |
| [Regular](visual/customers-048/regular.png) | [Influencer](visual/customers-048/influencer.png) |
| [Impatient](visual/customers-048/impatient.png) | [Bulk shopper](visual/customers-048/bulk.png) |
| [Bargain hunter](visual/customers-048/bargain.png) | [Mischievous](visual/customers-048/mischief.png) |
| [VIP](visual/customers-048/vip.png) | [Confused](visual/customers-048/confused.png) |
| [Millionaire](visual/customers-048/millionaire.png) | [Golden](visual/customers-048/golden.png) |

The 11.75-second gameplay video follows one continuous visit from the entrance through the bakery and checkout. The unsaved QA shift supplies bread and hires a cashier. The normal reservation, collection, queue and payment systems produced one receipt. The 141 frames were sampled from the actual 720 × 1280 framebuffer. At this scale the customer headings read clearly, especially the hats and backpacks. Shoe heights stay stable across the cycle. The supplied walk moves the body as a unit and still has limited leg articulation when viewed closely. [Watch the visit](visual/customers-048/visit.mp4) · [Capture driver](../tools/customer_capture.gd)

## Android and frame measurements

An Android API 37 x86_64 emulator with host GPU rendering, 2 GB configured RAM and a 720 × 1280 viewport accepted an in-place upgrade from 0.4.7 to 0.4.8. With airplane mode enabled, Continue opened the existing five-wing, four-employee save. Claiming the overnight reward brought sales from 959 to 1,690. A touch drag and a background, force-stop and relaunch exercise retained all five wings and 1,690 sales. [Offline resume](visual/customers-048/android/resume.png) · [Live shift](visual/customers-048/android/shift.png) · [Reopened shop](visual/customers-048/android/reopened.png)

The Android sample had 62 SurfaceFlinger presentation intervals, median 16.53 ms and P95 19.90 ms. App PSS was 192,665 kB. In a separate Windows Godot 4.5.1 Compatibility run on an RTX 4060 Ti, the fully expanded Black Friday scene with 13 shoppers and four employees measured 16.66 ms median and 17.40 ms P95 across 240 frames. Physical Android and iOS performance remain unverified for this build.

# Character approval · v0.4.7-beta

![Six characters in the same store positions](visual/characters-047/cast-comparison.jpg)

The upper row uses the previous roster art. The lower row uses v3. The comparison driver pauses the world and switches the renderer on each actor at the same foot position. These are crops from the running shop viewport. The robot appears during its existing automation event.

[Watch the eight sequences, 720 × 1280 MP4](visual/characters-047/in-game.mp4). The 13.33-second recording contains 160 real framebuffer samples. Each 20-frame sequence is presented at 12 fps. The capture uses an isolated, funded shift. The driver uses movement input, collects groceries, waits for real employee assignments and then unlocks the five-wing overview. See the full-resolution frames below.

| Video start | Action | Still frame |
| ---: | --- | --- |
| 0.00 s | Keeper walking in the opening shop | [Walking](visual/characters-047/walking.png) |
| 1.67 s | Keeper carrying bread from receiving | [Carrying](visual/characters-047/carrying.png) |
| 3.33 s | Cashier serving the front shopper | [Cashier](visual/characters-047/cashier.png) |
| 5.00 s | Stocker at the shelf with real inventory | [Restocking](visual/characters-047/stocker.png) |
| 6.67 s | Warehouse worker at receiving | [Delivery](visual/characters-047/warehouse.png) |
| 8.33 s | Manager inspecting the store | [Inspection](visual/characters-047/manager.png) |
| 10.00 s | Robot worker boost | [Robot](visual/characters-047/robot.png) |
| 11.67 s | Fully expanded store | [Market Empire](visual/characters-047/empire.png) |

The first review exposed two overlaps. A register label covered the cashier's eyes and a stocker's upper bottle crossed the face. Attaching labels to fixture depth and moving the pack's product grip outward resolved both in the revised captures. The employee and customer outfits retain distinct silhouettes. The source walking pairs have limited leg variation and some baked contact shadows remain visible on pale tiles. [Original keeper in context](visual/characters-047/old-keeper.png) · [New keeper in context](visual/characters-047/new-keeper.png) · [Source decisions](ASSET_VALIDATION.md)

## Android and frame times

Debug APK tested on the host-GPU Android API 37 x86_64 emulator with 2 GB configured RAM at 720 × 1280. The app installed over the existing v0.4.6 data and continued the five-wing, four-employee, schema-4 store in airplane mode. The overnight report showed 426 sales and 11,534 net coins. After collecting it, the HUD reported 952 sales. A subsequent sale brought the total to 953. Backgrounding, force-stop and relaunch retained all five wings and 953 sales. Exercised the touch joystick and store overview. [Versioned menu](visual/characters-047/android/menu.png) · [Resumed reward](visual/characters-047/android/resume.png) · [Running shop](visual/characters-047/android/shift.png) · [Android map](visual/characters-047/android/overview.png)

A sample of 62 emulator SurfaceFlinger presentation intervals had a median of 16.85 ms and P95 of 21.73 ms. Process PSS was 193,013 kB. On Windows with the RTX 4060 Ti, Godot 4.5.1 Compatibility rendered the five-wing Black Friday test with 13 shoppers and four staff over 240 measured frames at 16.67 ms median and 17.42 ms P95. Physical Android hardware and iOS remain untested for this build.

Run `tools/character_capture.gd` in the graphical Godot editor binary with `--fixed-fps 60` and a writable `MARKET_CAPTURE_DIR` to reproduce the source recordings. The JPG sequence in each action directory is already ordered for encoding at 12 fps.

# Five-department visual QA · v0.4.6-beta

The 1080 × 1920 Windows captures show the live Godot game with Turkish text. The QA driver funds expansions, stages inventory and positions the keeper for reproducible viewpoints. The game world renders in its 680 × 740 viewport inside the portrait UI. The Android captures below are 720 × 1280 English-language device readbacks. [Five-stage comparison and all full-size frames](PREMIUM_ASSET_INTEGRATION.md)

## Visual review

The initial overview made individual shelf labels too small, while event and stamp announcements covered the map controls. The final overview uses numbered department markers and puts the controls at the foot of the view. Follow mode retains detailed labels. Caption plates measure the translated string, including the longer Turkish frozen-food delivery label. The entrance gained a lamp sourced from the approved facade and a contact shadow. The final review compared the stocked and crowded views against the opening room, checked register clearance and followed the projected floor during a touch drag. The widest overview is for choosing a department. Product counts are easiest to read in follow mode.

## Expanded-store profile

Godot 4.5.1, Windows, GL Compatibility, NVIDIA RTX 4060 Ti. Five connected rooms, eleven licensed products, four employees, thirteen active shoppers and Black Friday. The driver immediately recycles departing shoppers to sustain the cap. Each sample covers 240 frames after 30 warm-up frames. Draw calls count the store viewport's 2D canvas. Texture memory is the renderer-wide counter. [Raw readings](visual/expansion-046/performance.txt)

| View and quality | Median frame ms | P95 ms | Median 2D draw calls | Texture bytes |
| --- | ---: | ---: | ---: | ---: |
| Standard overview | 16.67 | 17.09 | 376 | 64,159,234 |
| Standard local zoom | 16.67 | 16.84 | 128 | 64,159,234 |
| Low local zoom | 33.34 | 34.16 | 140 | 64,159,234 |
| High local zoom | 16.66 | 16.88 | 146 | 64,201,906 |

## Android upgrade and play

Android API 37, x86_64 emulator, 2 GB guest RAM, host GPU rendering, 720 × 1280. Airplane mode was enabled during the in-place upgrade from 0.4.5. The retained one-wing save had 1,336 coins, 130 receipts and two employees. The welcome-back report showed 17 units, 117 revenue, 17 costs and 100 net. Collected the reward, bought the second wing for 500 using its confirmation dialog, opened the map and selected department two. A one-finger drag moved the followed scenery by approximately 45 horizontal pixels. The game preserved both departments and staff after backgrounding, force-stop and relaunch. [Overnight receipt](visual/expansion-046/android/restored-overnight.png) · [Expansion confirmation](visual/expansion-046/android/expansion-purchase.png) · [Two departments](visual/expansion-046/android/two-wing-map.png) · [Before drag](visual/expansion-046/android/farm-before-drag.png) · [After drag](visual/expansion-046/android/farm-after-drag.png)

A separate five-wing QA save exercised all four employees and Black Friday on the same APK. The receipt total advanced from 500 to 503 under automation. A short SurfaceFlinger sample yielded 62 presentation intervals, median 15.88 ms and P95 30.91 ms. Process PSS was 190,969 kB. Hardware touchscreen pinch ergonomics, physical mobile GPU frame rates, iOS and SwiftShader rendering remain unverified in this pass. Multitouch pinch was exercised with Godot input events. [Maximum expansion](visual/expansion-046/android/empire-overview.png) · [Black Friday](visual/expansion-046/android/black-friday.png) · [Staffed shop](visual/expansion-046/android/staffed-empire.png) · [Three automated receipts](visual/expansion-046/android/automated-receipts.png)

## Historical preview results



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
