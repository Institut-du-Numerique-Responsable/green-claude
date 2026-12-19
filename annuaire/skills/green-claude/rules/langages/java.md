## Java — data access (JPA / Hibernate / JDBC)
[High] ECO-JAVA-01 findAll() on an unbounded table — Paginate as a matter of course (Pageable, setMaxResults); process large volumes in chunks. [RGESN 2.6]
[High] ECO-JAVA-02 Lazy association walked in a loop (N+1) — Load the associations you walk explicitly with JOIN FETCH or @EntityGraph; project into a DTO for read-only access. [RGESN 2.6]
[Medium] ECO-JAVA-03 Writes one entity at a time — JDBC batching (hibernate.jdbc.batch_size, saveAll in slices), Spring Batch for long jobs; size the HikariCP pool to the real need. [RGESN 2.6]
## Java — memory and CPU
[Medium] ECO-JAVA-04 parallelStream() by default — Stay on a sequential stream by default; parallelise only after measurement, on a dedicated pool. [RGESN 2.6]
[Low] ECO-JAVA-05 String concatenation in a loop — StringBuilder for repeated concatenation; avoid boxing in pipelines (IntStream rather than Stream<Integer>). [RGESN 2.6]
[Medium] ECO-JAVA-06 Unbounded static cache — Caffeine with maximumSize plus expireAfterWrite, or an external cache with a TTL. [RGESN 7.1]
## Java — APIs, logging and scheduled tasks
[Low] ECO-JAVA-07 Concatenated log instead of a parameterised one — Parameterised logging (log.debug("x={}", x)); no logging inside tight loops; sober production levels. [RGESN 2.6]
[Medium] ECO-JAVA-08 High-frequency scheduled task — Event-driven triggering (listener, message) where possible; failing that, widen the interval and serialise the runs. [RGESN 2.6]
