# Interior system · 0.4.12

[Opening comparison](visual/interior-0412/compare-opening.webp) · [Full shift](visual/interior-0412/overview.webp) · [Art evidence](ASSET_VALIDATION.md)

## Aisle kit

The hall uses the existing five purchased cells. Public-facing displays sit across from their matching receiving racks. Restrict merchandise to licensed, reachable fixtures. Keep labels on each cabinet lip and inventory on its own layer. The service rack has an identifying carton above an empty deck. A tray appears there only when the depot contains units.

| Shop category | Cabinet | Material and handling |
|---|---|---|
| Bread | bakery, vitrine | Curved timber canopy, warm highlights and shallow baskets. Capacity above eight selects the low glazed case on the same footprint. |
| Milk, eggs, water, juice | cooler | Glazed metal cabinet with pale inner light. The printed strip and product sprite distinguish the four bays. |
| Fruit, vegetables | produce | Awning over inclined timber compartments. Each row advances toward the viewer. |
| Chocolate | endcap | Short red uprights with stepped front rows. |
| Coffee | gondola | Two-sided island silhouette. Only the customer-facing decks show the actual units. |
| Frozen food | freezer | Low blue chest with an inclined opening. |
| Electronics | electronics | Low divided promotional table with no decorative stock. |
| Payment | checkout | Dark belt, monitor, scanner, terminal, bagging end, basket and short rope. Lane numbers derive from the department. |
| Receiving | receiving | Steel frame and timber pallet. Existing carton, product tray and translated caption. |

## Scale and layout

Use straight-alpha art with the light arriving from above. Cabinet, checkout and receiving widths are 142, 143 and 127 projected units. Divide this width by the original texture width and apply a uniform scale. Align the bottom center to the feet, with a four-source-pixel overlap for contact. The body keeps the 160 × 72 ground footprint. The shelf approach remains at (0, 39), the cashier at (−62, 39), and the lane head at (0, 39) relative to the fixture. Props in this kit do not create extra blockers.

The shopping floor uses the player's finish. From 0.4.24 each working fixture carries its own [inset and sign](../scripts/gameplay/bay_finish.gd). The room still owns the threshold, ceramic floor and queue runner. Bread and coffee use different wood stains. Produce has green tiles, chocolate has scored squares and drinks have waves. Look for pale diamonds under dairy, ice under frozen goods, circuit traces under electronics, steel slats at receiving and a green runner at checkout.

The parent visual cancels the projection so cabinets stay upright. Each inset restores the ground basis and draws at absolute depth −27 below its −25 contact shadow. This lets the same node follow previews, undo and saved positions without another copy on the floor. The longest mat spans 208 × 132 ground units. The editor already checks a 216 × 162 minimum separation on the two axes. The original third lane sits closer to the chocolate rack, so those two mats use shorter depths. [Bay tests](../tests/bays.gd) check every default pair. The shop's stock counters and occlusion rules still control the live display.

## Data and draw order

1. `StoreLedger` records inventory, including units reserved but still on the shelf. A completed collection removes the visible unit. The stocker and keeper reuse the same transaction path.
2. `StockDisplay.DECKS` stores normalized left and right lip anchors plus row spacing. The display lays out three rows with ceil(capacity / 3) columns. Low bins advance along their short axis. Unit scale is bounded by both deck width and available height.
3. Capacity changes invalidate deck placement and kill old slot tweens. Count changes reuse the sprites. A newly occupied slot grows over 160 ms unless reduced motion is on. The transfer destination is the same global slot position.
4. `ShopFixture` prints names through existing `p_*` translation keys, measuring the localized line before setting the font size. Proximity within 155 ground units or a tutorial highlight reveals the quantity. Overview hides the contextual plates and department strips.
5. `PremiumRoom` sorts by projected ground anchor. Every 120 ms it checks visible actors behind cabinets. A cabinet that covers an actor fades towards 50% opacity. Reduced motion applies the state immediately. A purchased neighbor hides a pendant whose support wall has disappeared.
6. The introductory view uses 93% of the usual follow zoom and pulls horizontal focus 34% toward the store center. Camera projection, pinch controls, overview fit, department gates, pricing and the schema-4 ledger are unchanged.

## Review constraints

Use the [capture tool](../tools/interior_capture.gd) with a scratch `MARKET_CAPTURE_DIR` and a graphical Godot 4.5.1 build. It runs the shop with an isolated ledger, buys licenses, visits the bays, waits for a real stock increase and records a Friday shift. The output includes temporary schema-4 saves for emulator tests. Keep those saves outside Git.

The reference uses much longer runs, tall bespoke signs and dense stocked backgrounds. The game maintains one actionable face per licensed category. It has no independent back-side inventory, continuous wall shelving, individually opening cooler doors or full wraparound bakery counter. Keep these distinctions explicit at review.
