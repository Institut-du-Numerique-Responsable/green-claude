## Rust — allocations and copies
[Medium] ECO-RS-01 Convenience clone() — Borrow (&) when ownership is not required; Cow<str> for the sometimes-owned cases; expose &str and &[T] in signatures. [RGESN 2.6]
[Medium] ECO-RS-02 Intermediate collect() in an iterator chain — Chain the iterators without an intermediate collect; materialise only the final result, with with_capacity when the size is known. [RGESN 2.6]
[Low] ECO-RS-03 Vec with no pre-reserved capacity — Vec::with_capacity(n) when the size is predictable; reuse buffers in hot loops (clear() keeps the capacity). [RGESN 2.6]
## Rust — async and I/O
[High] ECO-RS-04 Blocking call inside an async task — spawn_blocking or a dedicated thread for long CPU work; tokio::time::sleep on the async side; buffered I/O (BufReader/BufWriter) and streaming for large volumes. [RGESN 2.6]
[Medium] ECO-RS-05 Network client created per request — Create the client once and clone it (the pool is shared); bounded channels and caches to avoid uncontrolled memory growth. [RGESN 2.6]
## Rust — dependencies and build
[Medium] ECO-RS-06 unwrap() on an expected error path — Handle the error (Result, ?) on expected paths; keep unwrap for invariants that are genuinely guaranteed. [RGESN 2.6]
[Low] ECO-RS-07 Unjustified dependency graph — Justify each crate, disable unused features (default-features = false), check with cargo tree; build production with --release. [RGESN 3.1]
