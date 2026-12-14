# The neighborhood clock and traffic · v0.4.18-beta

`ShopWorld` passes cumulative play seconds plus the fractional event clock to `MarketDistrict`. Ambient changes are sampled every 100 ms. A 240-second color curve loops smoothly through morning, noon, evening, night and dawn. The back wall catches a moving window reflection. Shop floors, shutters, outdoor materials and lamps respond separately. Power loss disables reflected indoor pools and wall lights. The discount event overrides sky brightness without editing the clock.

`StreetLife` is a decorative canvas under Actors with an inverse projection like the upright cast. Its ring follows the current dock and purchased bounds. Each lane repeats over the distance between the two intersections. Cross traffic is offset by 4.5 seconds in a nine-second cycle. Only positions inside the padded camera rectangle are drawn. Sidewalk walkers use two-way paths on the west side, across from receiving and south of the parking court. Their depth follows projected foot position. They never join the store actor lists, create tickets or affect navigation.

Movement stops on the frozen management backdrop. Low samples motion at up to 30 Hz, Standard and High at up to 60 Hz. These are update limits. Reduced motion removes travelers while retaining the gradual lighting changes. Hidden traffic art is released after two seconds or on a memory warning. The same three walkers serve all five layouts.

# The Market Rush building and its street

## Garden promenade · v0.4.13

A paved garden terrace follows the south row's exposed east edge. Its parasols, bicycle parking, flower boxes and cherry trees move away from purchased space on expansion. The road crossing leads to the fixed glass entrance. Lights on the public paths and the shop facade respond to the existing night discount. Reduced motion switches them immediately. Exterior props remain scenery. The [floor plan](MAP_EXPANSION_ARCHITECTURE.md) defines actual shopping, service and walking positions.

## Interior connection · v0.4.12

[Interior design system](INTERIOR_DESIGN_SYSTEM.md) · [Five-stage evidence](VISUAL_QA.md)

The sales floor, receiving strip and checkout runners use the DepartmentLayout origins. PremiumRoom redraws these finishes beneath the projected actors and keeps pendant supports only on exposed north walls. The v6 facade, loading court, doors, sidewalks, parking and landscaping still derive from the purchased perimeter. Cabinet fading runs separately from the facade cutaway. The model, routing grid, fixture approaches and department purchase order retain their original coordinates. The management map uses the new gondola and till thumbnails.

The fixture art sits under the existing ground-anchored visual nodes. Quantity badges and localized title strips move with those nodes. For the eleven product assignments, deck coordinates, scale and depth rules, see the [fixture specification](INTERIOR_DESIGN_SYSTEM.md).

## Layout

The purchased indices still refer to the same five DepartmentLayout grid cells. Each cell is 756 × 936 ground units. The bounding rectangle of the final L-shaped block measures 2,268 × 1,872 (1.212 width/depth). The exterior rebuilds from the union of the purchased cells after each purchase and at startup. A department side with a purchased neighbor emits zero facade bays. A facade run ends at the exact next corner. ShopWorld separately rebuilds its collision bodies and aisle grid from the same department topology.

PremiumRoom owns the ground pass. MarketDistrict owns the outdoor set and facade instances under Actors so they can sort against moving characters. A rebuild removes the previous set from the tree before inserting the next. The permanent main entrance spans x=109…265 on the initial south wall at y=936. The physical apron extends to y=976. Customers enter and leave at (187,944). Their chosen department still determines their shopping list and checkout lane. The route watchdog resets when a customer reaches a waypoint. A stationary customer still times out, while a moving customer can traverse a long cross-store route.

## Facades, receiving and the forecourt

Each MarketFacadeBay has a ground start/end pair and an upright elevation axis derived from the inverse camera basis. The bays draw glass or plaster, masonry piers and coping. Street-facing bays carry a projecting striped fabric canopy. The entrance bay carries the brand sign and two separately animated sliding leaves. Rear clerestories, department nameplates and lamps share the wall transform. The dock occupies the north face of the west receiving bank. It moves to department 2 when that bank expands north.

Store departments keep their existing fixtures, fixtures' ground collision, checkout approaches and real stock displays. A recessed timber receiving strip and a separate shelf floor band distinguish deliveries from shopping. Fixture quantity plates appear on approach or at a tutorial target. The overview retains its department pins.

The forecourt groups the shopping carts beside the public entry, provides a striped crossing, transfer aisle, wheel stops and planted traffic islands. Paved sidewalks extend around the perimeter. The truck, pallets, cars, planters, benches, trees and lamps draw outside the active floor. Vehicles are static. The truck and rear shutter identify receiving, while the existing interactive receiving stations remain inside the warehouse strip.

## Camera, visibility and saves

The gameplay follow and overview cameras keep their existing projected basis. A foreground bay checks the projected ground line against the horizontal position and height of visible walkers. It fades to 25% opacity when it would hide a walker. The entrance sensor operates independently from that visibility test. Reduced motion snaps to the target opacity and door opening. The opaque road, sidewalk and grass textures repeat. Upright art shares an atlas where feasible. Rebuilding occurs on stage changes. CanvasItem handles visibility culling for individual props and bays.

Schema 4 already stores department purchases and inventory independently of transient actor positions. The world rebuilds from those purchases on restore. Paused, unpaid shopping remains under the existing save rules. The change introduces no persisted environment state.

## Reproduction

Run the twelve established suites and `godot --headless --fixed-fps 60 --script res://tests/environment.gd`. Set `MARKET_CAPTURE_DIR` and run the graphical `tools/environment_capture.gd` for the stage and detail gallery. The detail captures temporarily point the real view at the exterior so the service court and parking layout can be inspected. Use `-- --profile` for five-stage timing or `-- --profile --low` for the low preset. Set `MARKET_FILM_DIR` and run `tools/ui_map_film.gd` with `--fixed-fps 48 -- --forecourt` to record numbered live frames at 24 fps. These tools use isolated demonstration progress.

[Owner review gallery and QA](VISUAL_QA.md) · [Source art validation](ASSET_VALIDATION.md)
