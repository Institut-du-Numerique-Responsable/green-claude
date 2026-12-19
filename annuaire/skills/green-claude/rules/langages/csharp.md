## C# — data access (EF Core / ADO.NET)
[High] ECO-CS-01 Premature materialisation of an IQueryable — Filter, project and aggregate on the IQueryable before any materialisation; paginate (Skip/Take, or keyset: Where(x => x.Id > lastId).Take(n)). [RGESN 2.6]
[Medium] ECO-CS-02 Read-only query without AsNoTracking or projection — AsNoTracking() as a matter of course on read-only queries, and a targeted Select(x => new Dto { ... }) rather than cascading Include. [RGESN 2.6]
[Low] ECO-CS-03 Count() where Any() is enough — Any() for an existence test; avoid enumerating the same IEnumerable several times (materialise once when reused). [RGESN 2.6]
## C# — asynchrony and network
[High] ECO-CS-04 Blocking wait on a task — async/await end to end for every I/O. [RGESN 2.6]
[Medium] ECO-CS-05 HttpClient instantiated per request — IHttpClientFactory (connections reused); enable response compression and cache headers (ResponseCache, ETag). [RGESN 2.6]
[Medium] ECO-CS-06 Background service that polls — Event-driven triggering (message, webhook); failing that, widen the interval substantially. [RGESN 2.6]
## C# — memory and logging
[Medium] ECO-CS-07 Unbounded static cache — IMemoryCache with SizeLimit/AbsoluteExpiration, or a distributed cache with a TTL. [RGESN 7.1]
[Low] ECO-CS-08 String concatenation in a loop — StringBuilder for repeated concatenation; Span<T>/Memory<T> for heavy parsing; parameterised structured logging (_logger.LogDebug("x={X}", x)). [RGESN 2.6]
