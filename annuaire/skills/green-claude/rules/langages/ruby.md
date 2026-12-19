## Ruby — data access (ActiveRecord)
[High] ECO-RB-01 Whole table walked in memory — find_each/in_batches for large volumes; paginate every exposed list (pagy, kaminari). [RGESN 2.6]
[Medium] ECO-RB-02 Full objects loaded for a single column — pluck(:col) or select(:col1, :col2); includes/preload/eager_load on the associations you walk, to avoid the N+1. [RGESN 2.6]
[Low] ECO-RB-03 Counting where an existence test is enough — exists? for an existence test; update_all/insert_all for bulk writes, never save inside a loop. [RGESN 2.6]
## Ruby — memory and CPU
[Medium] ECO-RB-04 Linear search on a large array — Index into a Set or a Hash before the loop. [RGESN 2.6]
[Low] ECO-RB-05 String concatenation in a loop — Build with << (mutation); lazy enumerators (.lazy) and each_slice for long transformation chains. [RGESN 2.6]
## Ruby — cache, jobs and I/O
[Medium] ECO-RB-06 Cache entry with no expiry — Always pass expires_in; never a constant or class variable that accumulates without limit. [RGESN 7.1]
[Medium] ECO-RB-07 High-frequency scheduled job — Idempotent, batched jobs; event-driven triggering rather than polling; outbound HTTP connections and the database pool reused. [RGESN 2.6]
