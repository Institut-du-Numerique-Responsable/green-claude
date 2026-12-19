## JS/TS — dependencies and weight
[High] ECO-JS-01 Whole-library import — Targeted imports (import { x } from 'lib/x'); native APIs first (fetch, Intl, URL, structuredClone, Date/Temporal) before adding a dependency. [RGESN 6.1, 6.5]
## JS/TS — execution
[High] ECO-JS-02 Blocking synchronous API — Use the asynchronous variants; move heavy computation off (worker_threads, Web Worker). [RGESN 2.6]
[High] ECO-JS-03 Periodic polling — SSE or WebSocket when the refresh is genuinely needed, otherwise refresh on user action; suspend when the document is hidden. [RGESN 2.6]
[Medium] ECO-JS-04 High-frequency event without debouncing — Debounce or throttle the handler, or use IntersectionObserver / ResizeObserver as appropriate. [RGESN 2.6]
[Medium] ECO-JS-05 Repeated linear search inside a loop — Index into a Map or a Set before the loop. [RGESN 2.6]
## JS/TS — data, streams and memory
[Medium] ECO-JS-06 File or payload loaded entirely into memory — stream/pipeline on Node, ReadableStream in the browser; process in chunks. [RGESN 2.6]
[Medium] ECO-JS-07 HTTP client instantiated per call — A shared HTTP client with a keep-alive agent; a reused database connection pool. [RGESN 2.6]
[Medium] ECO-JS-08 Listener never detached — Detach the listener on unmount (effect cleanup, AbortController through the signal option); WeakMap for associations to objects. [RGESN 2.6]
[Medium] ECO-JS-09 Cache with no bound and no policy — Bound (maximum size) and expire (TTL) every cache; state the invalidation strategy; paginate API responses. [RGESN 7.1]
