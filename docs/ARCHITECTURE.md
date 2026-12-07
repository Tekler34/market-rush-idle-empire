# Architecture

The main scene owns one store session, an isolated 680 × 740 shop viewport, and a safe-area-aware Control interface. Scaling the shop image preserves stable world coordinates, collision dimensions and actor speed across aspect ratios.

The store model owns integer balances, carried units, shelf stock, returned deliveries, reservations, baskets and a FIFO checkout. Each active shopper has a unique ticket. Collecting consumes a reservation, checkout removes a ticket before emitting the receipt, and abandonment releases holds and returns unpaid goods to deliveries. All mutations occur synchronously on the main thread.

The world composes fixture scenes and a CharacterBody2D player. Customer agents reuse a bounded pool and share one AStarGrid2D built from inflated physical fixture footprints. Agents request paths when their goal changes. The world staggers shopping decisions and drives contextual work on a timer. Art and localization can be replaced independently of the model.

The project currently keeps shift state in memory. Milestone 2 introduces a versioned save boundary, atomic temporary writes, a known-good backup and validation. Milestone 3 will calculate offline net income from saved stock and automation, consume the interval once, and cap it at eight hours. A fully offline device cannot reliably distinguish a manipulated clock from elapsed time.

Future optional monetization must retain an unavailable mock by default, gate all real integrations on authorization and applicable consent, use platform billing and support restoration. Sharing will be user-initiated with a local image fallback.
