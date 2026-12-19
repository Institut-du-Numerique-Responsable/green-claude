## Go — concurrency
[High] ECO-GO-01 Goroutine with no way to stop — Give every goroutine a termination path: a context you propagate, a bounded worker pool, or an errgroup you wait on. Bound the queue that feeds it as well. [RGESN 2.6]
[Medium] ECO-GO-02 Blocking sleep used as a scheduler — Drive the work from an event: a channel, a ticker you can stop, a webhook, a queue. Where polling is unavoidable, widen the interval and document the stop condition. [RGESN 2.6]
## Go — resources and I/O
[High] ECO-GO-03 Response body never closed — defer resp.Body.Close() right after checking the error, on every path including the ones that return early. [RGESN 2.6]
[Medium] ECO-GO-04 Whole body read into memory — Decode straight from the reader (json.NewDecoder(resp.Body)), copy with io.Copy, or bound the read with io.LimitReader. [RGESN 2.6]
[Medium] ECO-GO-05 HTTP client built per call — Build one client at package or service level, with timeouts and transport limits, and share it. It is safe for concurrent use. [RGESN 2.6]
[Medium] ECO-GO-06 Outbound request with no deadline — Use http.NewRequestWithContext with a context.WithTimeout, and set the client's own Timeout as a backstop. [RGESN 2.6]
