## Scala — collections and evaluation
[Medium] ECO-SCALA-01 Chained transformations materialised at each step — Use .iterator or .view for the chain and materialise only the final result. On a small collection the strict version stays clearer. [RGESN 2.6]
[Medium] ECO-SCALA-02 Parallel collection without measurement — Stay sequential by default. Parallelise only after a benchmark, on a pool you sized yourself. [RGESN 2.6]
[High] ECO-SCALA-03 Future built eagerly in a loop — Bound the concurrency explicitly, with a throttled traverse or a semaphore, so the number in flight stays a decision rather than a consequence of the list length. [RGESN 2.6]
