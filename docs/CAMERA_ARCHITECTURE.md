# Camera and input

PremiumRoom projects world X onto (0.72, −0.35) and world Y onto (0.37, 0.62). Character and fixture art counter-rotate at the foot anchor. Walking, collisions and queues operate in world units. FloorStick movement is converted through the inverse camera basis, so a rightward drag moves right on screen.

ShopView renders to the complete portrait surface. The image and touch surface share the same rectangle, including areas beyond the HUD safe region. The controls use the intersection of the display safe area and the root viewport. The navigation anchors to the safe bottom edge. Management panels freeze the last rendered world image while they are open.

Follow mode frames the keeper at 52% of the viewport height, clamps projected focus near the exterior and applies exponential smoothing. Magnification is bounded to 0.65–1.55 times the local scale. Overview fits the projected corners of all purchased cells with headroom for wall art and HUD controls. Its numbered controls return to the selected department. Reduced motion applies the destination transform immediately.

The first department uses 86% of the nominal zoom and biases the horizontal focus toward the store center. In follow mode, a release within 12 UI units of the start in under 450 ms can target a projected shelf, counter, delivery rack or floor. Dragging past the threshold or taking a second contact cancels tap recognition. A tap in overview selects a purchased department. The new route uses the keeper's regular movement speed and respects the actual collision grid.

The first floor contact owns movement. A second floor contact suspends movement and controls zoom. Godot's native Android scale detector supplies magnification for pinch gestures whose center remains nearly stationary. The root routes touch events through the inverse UI transform and leaves panel and button input to the GUI. Pointer cancellation, panel entry and suspension release movement.

Tests cover real viewport contact routing, takeover and release, transformed directions, map fit and department visits. Android evidence includes the portrait display at its native 1080 × 2400 size and a two-pointer gesture on the installed game.
