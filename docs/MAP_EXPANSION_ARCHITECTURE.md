# Department geometry

A purchase index addresses a 756 × 936 world-unit department. World Y decreases toward the back. Five occupied cells form a continuous supermarket around the south entrance. The northeast department houses the freezers and electronics counter.

| Purchase stage | Origin (X, Y) | Retail fixtures |
| --- | --- | --- |
| 1 | 0, 0 | Bakery and dairy |
| 2 | 756, 0 | Fruit and eggs |
| 3 | 0, −936 | Vegetables, water and chocolate |
| 4 | 756, −936 | Juice and coffee |
| 5 | 1512, −936 | Frozen goods and electronics |

The resulting bounding box is 2,268 × 1,872, a width-to-depth ratio of 1.212. The southeast corner remains outside the store. Each department has receiving positions, retail shelves, a checkout lane and its own queue approach. Each license activates its existing inventory display.

DepartmentLayout owns the grid, neighbor lookup, bounds and solid wall rectangles. ShopWorld uses the rectangles for static collision. ShopAisles uses the same rectangles with clearance, the purchased cell union and each fixture's ground footprint to build the 12-unit navigation grid. Horizontal neighbors share an open aisle. Vertical neighbors share a 416-unit passage between the service banks. Navigation is rebuilt on construction or a new license. Customer doors, queue anchors, event positions, employee destinations and camera markers resolve through the same purchase index.

The retail anchors in DepartmentLayout.RETAIL stagger the bays. The receiving rack shares the corresponding Y coordinate along the left service bank. Each lane reserves the first customer position and two return lines of six spots. The cashier stands behind the belt, separate from the manual station. The queue positions include room for the existing 13-shopper maximum.

FloorStick forwards a short, stationary release to ShopWorld. Screen points use the actual SubViewport and projected art transforms. WalkRoute consumes the same ShopAisles paths used by staff and customers. It steers the player's physics body and cancels on manual movement, blocked travel or panel opening. A passing rack cannot take payment during an active route to another fixture. Paths and suggested destinations are transient.

Expansion purchases retain the existing confirmation, XP, cost and save ID. The purchase panel shows the next highlighted cell and the running game reveals its floor and fixtures. A restored store initializes all owned cells directly. Schema 4 stores the department count and stock IDs. Actor coordinates and transient paths are reconstructed on launch.

The department regression suite physically sends a stocker and cashier to the last department, checks every queue position and exercises real reservations and shelf displays. The UI/map suite additionally walks the navigation graph from every purchased checkout to every active product after each purchase.
