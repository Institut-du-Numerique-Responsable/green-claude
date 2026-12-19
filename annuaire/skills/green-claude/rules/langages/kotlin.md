## Kotlin — coroutines and threads
[High] ECO-KT-01 GlobalScope coroutine — Launch from a scope with a lifetime: viewModelScope, lifecycleScope, or a CoroutineScope you cancel yourself. Cancellation then propagates to the children. [RGESN 2.6]
[High] ECO-KT-02 Blocking call inside a coroutine — Use delay() in suspending code, and move genuinely blocking work to Dispatchers.IO with withContext. Keep runBlocking for main() and tests. [RGESN 2.6]
[Medium] ECO-KT-03 Unbounded channel — Size the channel to what the consumer can absorb, and choose the overflow behaviour deliberately (SUSPEND, DROP_OLDEST). [RGESN 2.6]
## Kotlin — collections and allocations
[Medium] ECO-KT-04 Intermediate collection in a chain — Switch the chain to asSequence() when the collection is large, and materialise only the final result. On small collections the plain list stays clearer and cheaper. [RGESN 2.6]
[Medium] ECO-KT-05 Linear search inside a loop — Index into a Set or a Map before the loop, and look up in constant time. [RGESN 2.6]
