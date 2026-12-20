# Architecture

## v0.4.25-beta · Local lighting

`MarketDistrict` drives fixtures from the same 240-second clock and discount blend that light the street. Each outer rear or right window maps two strips of a shared 32 × 64 mask to the projected ground. Rebuilding the perimeter redraws these strips. Shifting the sun changes the tint and contact shadows. Reduced motion fixes the shadow offset. A pendant shares the street gradient and inherits its existing support's visibility.

`ShopWorld` attaches a fixture after assigning its contact shadow. An illuminated cabinet owns a `CabinetLight` under its housing and a projected spill under its upright visual. The existing room projection, layout editor and actor depth order apply. The housing texture change signal realigns the lamps on a bakery upgrade. Labels, merchandise and carried units stay outside the casing tint. Powered glows switch off in outages. The existing exterior lights remain independent.

No new save fields, render targets, shader programs or continuous animation callbacks. The storefront defers the shadow and hand-basket textures. The desktop test harness uses a temporary in-memory store and never writes to the player's ledger.

## v0.4.21-beta · Local visit history

`StoreLedger.visits` owns a `VisitBook`. Each of the ten existing personalities has two stable local identity slots, such as `regular/1` and `regular/2`. The slots are independent of pooled actor indices and transient ticket numbers. They carry no device, account or player identifiers. This is a limit on saved profiles only. Live shopper limits remain 5, 7, 9, 11 and 13.

Schema 4 omits the optional `visits` field until the first attributed sale. A row contains `[visit_count, last_sale, last_product_id]`. A later payment replaces the last two values and increments the first. Pass the lifetime sale ordinal and the store's licensed products to `VisitBook.record`. Identical and older ordinals are rejected, even for a different identity. Anonymous and offline sales can leave gaps. Only the checkout caller can determine which real sale belongs to a visitor.

`ShopSave` validates each candidate slot before changing the ledger. It checks canonical identities, products against that slot's licenses, integer bounds, distinct final receipt numbers and the cumulative number of visits possible by each final receipt. JSON numbers are normalized back to integers. An absent field restores an empty book on all supported versions. A malformed field disqualifies that generation so the ordinary backup reader can recover.

### Arrival, payment and departure

`MarketShopper.enter` follows the existing spawn, event, personality, preference and budget rules. Once a ticket opens, `VisitBook.arrive` looks for a free identity of that personality. It chooses the earliest last payment among known visitors, then an unused slot. If both slots are occupied, the shopper completes a normal anonymous trip. Matching consumes no random numbers. The actor holds the count at arrival in `previous_visits` until it leaves. The ticket holds the same `visitor_id` even if another shopper exits during the trip.

Manual and staffed lanes settle through `StoreLedger.checkout`. After removing the ticket from the queue and ledger, the transaction records one visit with the last actual basket item and the new lifetime sale number. Synchronous observers see the committed visit and cannot settle that ticket again. Reservations, abandoned baskets, anonymous sales and offline totals add no identity history.

The temporary presence index maps at most 20 identities to their active ticket numbers. A shopper walking to the exit still occupies a slot. `deactivate` cancels any outstanding order, releases only its own slot and clears the pooled actor's local fields. A restart restores only paid history. The old trip's unpaid goods follow the usual refund path, and new tickets can safely reuse session serials.

### Neighborhood reputation

`VisitBook.regular_count()` counts identities with two or more paid visits. `repeat_visits()` counts all their receipts after the first for each identity. The model updates these totals only after accepting a sale. It rebuilds them in the existing validation pass on restore, using the sum of paid visits less the number of rows for the repeat count. The two integer counters take constant space and each read takes constant time. Neither adds bytes to the save.

`StoreLedger.neighborhood_reputation()` sums `neighborhood_service()` and `return_points()`. Recent service is the existing persistent `ShiftBook.reputation` scaled to 80 points and rounded once. The remaining 20 points come from the first 20 paid returns. Actual repeat counts keep growing. The existing service formula continues to score delays, substitutions, queue length, efficiency and abandonment. Its smoothing lets good service restore the score. The temporary influencer bonus stays outside the calculation.

Only the original inputs are saved. A restart recalculates the score from one validated generation. Legacy saves use their service rating with zero attributed returns. Offline settlement preserves both inputs. Demand, shopper probabilities, star ratings, reward thresholds and the offline planner still use their original rules. Read the score on the ledger's `changed` or `receipt` signal after service scoring has finished.

## v0.4.20-beta · Layout and lifetime

`ShopLayout` overlays existing department anchors with sparse local offsets. `ShopSave` validates an optional layout field inside the existing schema 4 digest. Missing data selects the old layout. Unknown, unlicensed or unpurchased IDs, overlapping positions and invalid coordinates invalidate that slot. The backup reader remains in charge. `ShopWorld.commit_layout` checks the candidate on the existing graph, writes the ledger before changing bodies and restores the live graph on any rejection. The shop reconnects active routes with the original tickets, queue slots and employee task keys. [Map details](MAP_EXPANSION_ARCHITECTURE.md).

The floor editor is loaded when requested. It keeps at most 20 sparse undo snapshots. Pausing cancels the pointer and saves committed data only. A pending offline claim waits until the editor closes. Force-stop discards an unsaved draft. The storefront can open a temporary settings and cosmetics sheet without booting live gameplay or allocating a shop-sized viewport.

## 0.4.19-beta orders and reporting

`StoreLedger` owns a bounded `TradeDay` aggregate. A shopper offers an existing ticket after the first sale. Only the first reserved product can replace that ticket's request. The order shortcut uses the shopper's home lane and `ShopWorld.walk_to_station`. The original NPC state machine, reservations, money, item collection and lane-head checks remain in charge. Checkout drops the ticket before recording the basket, quoted total and acquisition cost. Offline earnings, refunds and wallet changes bypass this path.

`MarketDistrict.DAY` and the report use `TradeDay.LENGTH` and the same playtime counter. The clock advances with simulation, including while reading management pages. The report refreshes in place if a sale or rollover occurs. The previous day replaces the one older archive. Storage is bounded by twice the number of licensed products and fixed-size counters.

The schema 4 envelope carries an optional top-level `trade` block. Both slot writes include it in the same digest as the ledger. Validate day numbers, product membership, bounded integer amounts, item sums, streak and order counts before accepting a slot. Convert decoded JSON numbers back to integers. Older slots open with an empty partial report when already mid-day. In-flight visitors clear on restore, with their unpaid goods returned through the existing snapshot path. Completed orders, current streak and cooldown persist.

## v0.4.9 world and control layers

DepartmentLayout maps the five permanent purchase indices into physical cells. Both wall colliders and the navigation bake consume its boundary rectangles. PremiumRoom fits projected cell corners to the viewport. PremiumUI provides localized HUD component skins, sheet motion and status meters. The store ledger remains the sole owner of prices, inventory, staff and reward state.

[Map geometry](MAP_EXPANSION_ARCHITECTURE.md) · [Camera and input](CAMERA_ARCHITECTURE.md) · [UI components](UI_DESIGN_SYSTEM.md)

## Presentation and save schema 4

The exported entry point is `scenes/main/start.tscn`. It inherits the shop scene and enables the storefront. The menu suspends world simulation until the player enters. The shop scene remains directly instantiable for tests. Pending offline receipts survive the menu and restore path.

`MarketPresentation` owns the validated theme, outfit, counter decoration, quality and mixer settings. Its unlock count follows the highest number of locally earned achievement stamps. Version 3 loads with the default studio settings, then synchronizes its unlocks from the saved stamp book. Purchases, missions, event state, reputation and pending offline receipts use the existing alternating-slot transaction protocol.

Painted room plates use the same 680 × 740 physics coordinates as the existing shop. Every wing owns a floor sprite. Changing the interior selects the corresponding baked texture. Decorative sprites carry no physics bodies. The product catalog points at shared atlas regions. Visible shelf facings follow the ratio of stock to actual shelf capacity. The classic keeper uses eight painted poses. Movement selects four aligned gait frames per silhouette. Action and idle poses use the original art. A distance-driven camera smooths horizontal travel.

`MarketAudio` mixes a looping Vorbis score and up to three concurrent effects. Mixer gains multiply the channel value by the master gain. Short cue and vibration cooldowns suppress repeated feedback. Low quality caps rendering at 30 FPS and lowers effect counts. Standard and High target 60 FPS. Physics and accounting use the same simulation rules on each preset.

Cards render in an isolated SubViewport. The renderer retains picture resources through GPU readback. Android sharing uses the existing local export service. Both render and share paths remain independent of the economy.

## Session and rendering

The main scene restores the ledger in its parent's enter-tree callback, before the child world builds its fixtures, registers, employees or shopper pool. Tests inject a separate save prefix or disable persistence. The HUD, office and stick share a safe-area-aware portrait Control. A 680 × 740 2D SubViewport displays the scrollable shop. The physics world retains fixed dimensions as the outer viewport stretches. Opening the office suspends shop rendering while simulation continues. Application suspension saves the session and pauses the tree until resume.

## Goods, money and jobs

StoreLedger owns all money, carried items, depot buffers, returns, shelf units, holds and shopping tickets. A worker can prepay an integer quantity up to warehouse capacity. Manual or staff pickup consumes returned or prepaid goods first. Both carriers count toward the space available on the destination shelf. A reservation protects one shelf unit. A basket holds collected goods until its own lane's FIFO head pays. The register checks its ticket and accepts one scan advance per physics frame, even if both a cashier and the keeper are present.

ShopRules defines prices, gates, per-rank limits, XP thresholds and wing departments. Purchase commands include the displayed rank. They recheck balance, store level, floor availability and rank before spending. Purchases keep a working float of 16 coins. Each receipt awards one XP. Employee improvements affect trip speed and working time. Equipment has eight independently priced upgrade tracks.

StaffTasks keeps one owner per task key and one outstanding task per worker. A cashier reserves a ticket and travels to its till. The stocker picks a department with free shelf space, obtains goods at receiving and carries them to the shelf. The warehouse worker fills the least stocked receiving buffer. Management rounds grant a timed work-speed bonus. Abandoned jobs release their claims.

## Floor and paths

Five contiguous 680-unit wings share one navigation grid. Expansion opens the next wing, builds one shelf/delivery pair and register, and raises the customer ceiling. Further product licenses add fixture pairs on that floor. The world rebuilds its geometry and paths after these purchases and moves actors clear of newly occupied cells. The player can walk between wings or visit an open department through the office. Customers use an entrance, affordable shopping list and queue local to their wing.

Customer nodes are allocated on demand and reused. AI decisions are staggered. Static fixtures share textures. Actor parcels load on demand and idle characters avoid unnecessary draw calls. The world uses the Compatibility renderer, 2D-only viewports and a base-resolution outer render target.

## Local storage

ShopSave writes a versioned JSON body with an integer generation and SHA-256 checksum covering both generation and body. It writes, flushes, closes and validates a temporary file beside the inactive slot, then renames it into place. The previous committed slot stays readable throughout replacement. Both slots live in user storage as market.0 and market.1. Load checks size, structure, checksum, bounded numbers, known IDs, capacity limits, settings, stage and level. The highest valid generation wins. Orphaned temporary files are ignored. Two invalid slots result in a fresh shift. An intact unsupported future version disables writes by this client.

The schema stores cash, sales, units sold, XP, level, opened wings, unlocked product IDs (the shelf keys), shelf inventory, receiving and returned stock, player cargo, employee and equipment ranks, locale, reduced motion and last-active UTC. Capacity and the physical store are rebuilt from these values. Unpaid baskets and employee cargo are credited to receiving in the snapshot only. The player keeps purchased goods while customer visits restart at the entrance. No receipt is awarded for unpaid goods. The schema 1 migration accepts a basic shift snapshot and initializes management data. The original public Milestone 1 build kept its shift in memory.

Dirty sessions save every five seconds. Purchases, settings changes and application backgrounding also save. A hard kill between autosaves can roll back recent ordinary sales. Offline earnings belong to Milestone 3.

## Retention and durable claims

Save version 3 adds ShiftBook to StoreLedger. Mission and stamp tables map metrics to thresholds and rewards. Successful stock movement, investment and checkout update their counters. Tickets fix the price at reservation. Checkout removes the ticket before announcing completion. Daily baselines and claims use the greatest local ISO date seen. Only a later valid date opens a new list.

ShopSave migrates versions 1 and 2 on read. Migration reconstructs receipts, units, hires, equipment, wings and product counts. Historical revenue, profit, rare visits and playtime start at zero where older files lack those values. Each durable claim publishes the wallet and claim flag in one checksummed generation. Write failure restores the live accounting state. Reward announcements follow a successful commit.

OfflineShift models up to eight hours in service slots of at least 14 seconds. Demand weights choose among licensed goods. Staff throughput, checkout lanes, shelf handling and available units bound sales. Live reservations and carried goods are protected. Shelf, returns and prepaid depot units are consumed first. Only a warehouse worker buys replacements, with enough cash for the purchase, labor and working float. Each item sold costs one additional coin to handle. The slip reports cash revenue less new spending and labor. Lifetime trading profit uses product cost and labor, including the cost basis of prepaid goods.

Preparing the slip commits inventory, UTC and a pending receivable together. The welcome screen pauses the world. Collection publishes payment, XP, statistics and removal of the receivable together. A restart before collection shows the same outstanding slip. Active-event sales targets retain their pre-absence progress. Negative elapsed time produces no earnings. A fully offline game cannot verify the device clock. Advancing it can manufacture elapsed time. A far-future clock can also delay subsequent rewards until the clock catches up.

ShiftEvents ticks once per foreground simulation second. One event slot enforces conflicts. The remaining duration, cooldowns and designated visitor state survive a restart. Visitors re-enter through the door with a persisted flag protecting encounter credit. Event-driven spawns use the normal capped pool. Cash bursts use three short-lived sprites.

MarketStory allocates a 2D SubViewport on demand and releases it after readback. CardExport saves a PNG before any native operation. Android 10+ uses a MediaStore content URI with a temporary read grant. Other platforms can provide a MarketShare singleton implementing share_png. Sound effects use original synthesized mono clips. Sound, haptics, reduced motion and guidance are independent preferences. [Godot Android runtime APIs](https://docs.godotengine.org/en/4.5/tutorials/platform/android/javaclasswrapper_and_androidruntimeplugin.html)
