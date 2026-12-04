## Python — data access
[High] ECO-PY-01 N+1 query on a walked queryset — Load the associations you walk with select_related/prefetch_related (Django) or joinedload/selectinload (SQLAlchemy).
[High] ECO-PY-02 Unbounded queryset materialised — Paginate every exposed list; stream large volumes with iterator() (Django) or yield_per() (SQLAlchemy).
[Medium] ECO-PY-03 Project the fields you need — Use only()/defer()/values()/values_list() (Django) or load_only() (SQLAlchemy) to fetch just the columns you use.
[Medium] ECO-PY-04 Group bulk writes — bulk_create/bulk_update (Django), executemany or batched insert() (SQLAlchemy); bound the batch size.
## Python — memory and streams
[Medium] ECO-PY-05 File read entirely into memory — Iterate the file line by line, or read in blocks (read(size), iter_content) for large volumes.
[High] ECO-PY-06 pandas: row-by-row loop instead of vectorising — Vectorise with numpy and pandas operations; cut memory with suitable dtypes (category, short integers).
[Low] ECO-PY-07 String concatenation in a loop — Accumulate in a list then ''.join(...), or write straight to a stream.
[Medium] ECO-PY-08 Membership test on a large list — Index into a set or a dict before the loop (constant-time lookup).
## Python — I/O, network and cache
[Medium] ECO-PY-09 Unbounded cache — Bound and expire every cache: lru_cache(maxsize=N), a TTL on the Redis or Memcached side.
[Medium] ECO-PY-10 HTTP connections not reused — Reuse a requests.Session (or a shared httpx client); go async for concurrent I/O.
[Medium] ECO-PY-11 Polling loop — Prefer event-driven triggering (webhook, message, notification); failing that, widen the interval substantially.
