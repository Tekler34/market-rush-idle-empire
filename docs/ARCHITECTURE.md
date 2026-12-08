# Architecture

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
