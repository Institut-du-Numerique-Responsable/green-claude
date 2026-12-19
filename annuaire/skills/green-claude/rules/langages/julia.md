## Julia — allocations and types
[High] ECO-JULIA-01 Global variable read from a hot function — Pass the value as an argument, or declare it const when it genuinely never changes. Check with @code_warntype before optimising anything else. [RGESN 2.6]
[Medium] ECO-JULIA-02 Array grown by push! in a loop — Preallocate with sizehint! or Vector{T}(undef, n) when the size is known, and mutate in place. Reuse the buffer across iterations. [RGESN 2.6]
[Medium] ECO-JULIA-03 Threading without a bound — Measure the sequential version first, then size the parallelism to the work per item and to what the machine can spare. Compile and warm up before comparing steady-state timings. [RGESN 2.6]
