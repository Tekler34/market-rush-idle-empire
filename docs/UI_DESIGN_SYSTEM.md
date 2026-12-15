# Market interface

## v0.4.21-beta · Neighborhood

Keep passive panel containers on the Records page set to pass input so that a drag over a portrait, basket or banner scrolls the journal. Use `ManagementSheet.bind_navigation` for tabs and links that rebuild the page. It waits until the current press has reached its target and ignores stale taps. The editor also defers removing its overlay until the close button or Android Back finishes dispatching.

The existing five stars open Records through a 173 × 60 target. The stars continue to show service. A chevron, keyboard focus ring and localized accessible name identify the action and expose both ratings. Journal → Records and the clock's daily report also lead here. On the Records page the illustrated storefront heads a card with a score out of 100. Service and loyalty have separate labels, meters and numeric totals. A guide explains the second purchase when there are no regulars.

The most recent paid visits appear first. Each row pairs a character portrait with their last purchased product, its name and an exact paid visit count. Separate totals count people and repeat purchases. If two regulars share a personality illustration, both names include a stable number in the visual and spoken labels. It stays with the person when a new sale changes the list order or page. A single regular with that portrait needs no suffix. The pager reuses three cards. The daily report and lifetime totals remain below the neighborhood section.

Returning shoppers can greet the player in one of the existing speech bubbles. Only one greeting appears at a time. Product requests, reactions and urgent stock information have priority in crowded aisles. The checkout bubble can show the new visit number after payment. Overview hides bubbles. Reduced motion retains the text without the pop effect. A returning customer's special order uses the same route and tap action as before.

## v0.4.20-beta · Editing on the actual floor

The Market sheet has a third tab for Layout. The editor fits the current department between a safe-area header and footer. The header names the department and position in the purchased list. Arrow keys on screen wrap at the ends. The footer switches from instructions to an illustrated fixture name and placement feedback. A check mark, a cross and localized explanations complement the teal and coral accents. The grid and footprint sit below the art. An invalid release returns the preview to its last accepted location. Undo clears a warning first.

The sheet keeps the existing shop viewport. Selecting a fixture uses its actual canvas transform and depth. The movable floor uses one GUI pointer through project mouse emulation. The walk stick and live simulation are disabled. Back offers to discard an edited plan. Reduced motion skips button scaling. The title's settings use the existing office components over the dimmed shop illustration. Closing them releases the temporary sheet.

## Order strip and trading report · 0.4.19-beta

The 506 × 75 order strip is one focusable button below the current objective. It uses the existing product artwork, an amber action label and the same type family as the HUD. It yields to announcements, expanded mission text, overview and management. Only a paid streak displays the time bar. The shared reaction layer reserves space for the strip, marks the tracked shopper with an atlas star, and fades flying coins as they cross it. Reduced motion skips the entry pulse and coin flights.

The shop clock opens the illustrated report. While an event occupies the clock slot, use Missions → Records → Daily report. The closing notice links to the previous day. The tabs share the journal scroll container. Profit, six compact metric cards and up to three ranked products are rebuilt only on page entry. Values update when a new sale or shop day arrives. The first partial day of an older save is labeled in both languages.

## Market clock · 0.4.18-beta

The clock is a non-interactive child of the reputation card. The sky icon reads a 72 px cell of a shared atlas. Time follows the play counter on the six-minute grid. The accessible label is localized. Active event actions take precedence and the gift button returns to its original row during events. The signed zoom controls keep their existing touch areas and translated names. Two baked Nunito symbols replace the two dedicated 38 px font pages.

The front screen creates the floor controls on the first Play, Continue or Settings request. When opening a sheet, the controller records the active font sizes and outline widths. Temporary sizes are released once both management panels close. Text is shaped at its original size on the next visit.

## Customer and register cues · 0.4.17-beta

`ShopFeedback` maps the game viewport to the displayed world rectangle and ignores touch. Its single drawing surface reserves the center of the floor for speech, shifting a bubble sideways or hiding it near faces and other bubbles. Requests are sampled at 10 Hz and follow the projected head between reads. Three bubbles are available, two on Low. Overview suppresses speech. The cream and gold stock hint is a separate localized button, routed through the same action as the green destination button.

Only wallet-bound coins draw over the HUD. Three receipt slots listen to committed payments. Nearby payments inside 280 ms can share the displayed amount without merging ledger transactions. Low, Standard and High use one, three and five coins respectively. Reduced motion skips the flight, bounce, lift and sparkles. See the [Android sequence](visual/live-0417/sale.webp).

## Shop-floor controls · 0.4.16

`PlayHud` supplies illustrated atlas regions and uses the management typography, gold and sky rims, navy plates, cream cards and colored nine-patch actions. `Shop` keeps the same safe-area anchored layout and routes each press to an existing operation. The portrait and green meter belong to the current mission. A tap expands the reward and a second tap opens the journal. A gift and the purple timer appear only with corresponding rewards or events. The map swaps the basket, queue and next action for purchased departments. The close-up returns to the movement controls.

Keep combined button icons at the leading edge with explicit left and right insets. Centering an icon under a localized button label causes overlap. The five illustrated stars also have a numeric accessibility label. Reduced motion keeps the arrow stationary and bypasses the press animation. Change the locale while playing to check shelf names, painted wall signs, the dock, camera and action labels.

Individual fixtures own their contact indicator and sign. Shelf counts read the ledger and hide on the overview. The guidance sprite moves independently of the ground interaction ring. The control hierarchy stays outside the world projection.

## In-game menus · 0.4.15

ManagementSheet reserves the existing safe 720-unit canvas and sizes each panel to its content up to the available height. A 162-unit illustrated header, optional tab row and scrollable list share the same frame. Four separately loaded header strips leave the left side clear for localized headings and real counts. A success label temporarily replaces the subtitle without pushing the purchase target under a finger. Reduced motion bypasses the card fade, button pulse, sheet entrance and reward coins.

MarketOffice lays out two illustrated tiles per row for team members, upgrade items and product licenses. Employee art keeps its aspect ratio. Rank labels have a single line independent of the portrait height. Equipment shows one segment per possible rank. The price comes from the ledger, including the existing delivery reserve in the shortfall calculation. Available offers are green, confirmation is amber, and locked offers use a dark button with a reason. Hiring and expansion keep the original confirmation. Duty and stock readouts refresh with the simulation. The department diagram and settings retain full-width controls.

MarketJournal puts ready missions and stamps first on entry, then keeps the ordering stable while the player taps. Newly earned entries advance on the next opening. The two tab counts sum to the dock count. The gift opens stamps when only stamps remain. Six objective links lead to the corresponding purchase screens. Only a successful ledger claim emits the coin animation. The animation never modifies cash.

Tap an active dock section, the close button or system Back to return to play. The offline receipt still requires its claim. The floor stays visible and ignores movement under management panels.

## Management sheet · v0.4.11-beta

`management_sheet.gd` provides the shared illustrated header, scrollable body, sliced frame surfaces and close/action controls. Staff uses blue, equipment uses gold, Market uses green and the journal uses purple. Rank sits on the portrait, prices occupy one line, and the button label communicates availability. Purchase confirmation displays the actual transaction price. The journal and return receipt use model values. Motion follows the existing reduced-motion setting.

`office.gd` builds staff, equipment, product, settings and cosmetic cards. `department_plan.gd` projects DepartmentLayout for department selection. `journal.gd` supplies mission, achievement and receipt views. Localized strings live in `localization/shop.csv`. The desktop capture harness uses seeded example shop balances and ordinary scenes; the Android gallery records touchscreen interactions with a restored shop.

PremiumUI owns cached StyleBoxTexture surfaces, button state skins, entrance motion and the artwork path. Sliced corners retain their source dimensions. Buttons layer illustrated icons and localized text over green, blue, orange and purple surfaces. The selected management tab also has a distinct fill. Godot's keyboard focus remains visible. The type stack prefers Nunito, Segoe UI, Avenir Next and Roboto and falls back to the platform font.

The four equal navigation targets measure 172 × 119 in the 720-unit portrait design. The level and wallet sit above a two-line mission prompt. Reputation has its own capsule. The mission expands for the reward and journal link. The gift badge checks real unclaimed rewards. The event control shows the real timer and opens its localized instruction. Zoom buttons and the store map share the lower-right camera area. Text and number formatting read from the ledger.

Office and journal share the illustrated frame, raised action buttons and a short sheet transition. Office rows combine a product or staff portrait, description and purchase action. Expansion includes a numbered floor plan with the upcoming purchase marked by a plus sign. The offline receipt uses dark numerals on cream. Reduced motion skips sheet and camera transitions.

The source pack uses simple vector-style icon silhouettes. The illustrated shop art is more detailed. The separate approved v5 composition was unavailable for a direct overlay comparison. The owner can assess that difference in the [gameplay capture](visual/ui-map-049/after/stage-1.webp).
