# Department geometry

## v0.4.20-beta · Placement within a department

Keys use `rack/<product>`, `dock/<product>` and `lane/<index>`. Store only changed pairs of local integer coordinates. Return to the exact original position by snapping near its anchor or resetting that department. Departments keep their original 756 by 936 bounds, including negative world Y positions. Neither the entrance nor the decorative perimeter can be moved.

The UI previews art and shadows. Before writing the layout, validate against present and future license positions, projected separation, counter clearance and queue space. Bake a candidate with the original wall and fixture clearance. Check paths from the entrance to all active service positions, both offset shelf approaches, each cashier and all thirteen queue positions per checkout. Rejection restores the previous graph. Acceptance updates physics, stock anchors, guides, queue runners, night lights, depth and actor routes. The expansion thumbnail samples the first product pair and till per department.

The A* grid uses 18-unit cells, original exact endpoints and blocked rectangles clipped to the grid. A same-size edit clears solid flags before repainting obstacles. World units, collision sizes and the projection matrix stay fixed. See [memory checks](MEMORY_OPTIMIZATION.md).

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
