## SQL — sober reads
[High] ECO-SQL-01 SELECT * exposed — List explicitly the columns the need requires. [RGESN 2.6]
[Medium] ECO-SQL-02 OFFSET pagination — Cursor or keyset pagination: WHERE id > :last_id ORDER BY id LIMIT n. [RGESN 2.6]
[High] ECO-SQL-03 Non-sargable predicate — Rewrite the predicate against the raw column (a date range, a direct comparison) or create a dedicated functional index. [RGESN 2.6]
[Medium] ECO-SQL-04 SELECT DISTINCT hiding a join — Check the cardinality of the joins; prefer EXISTS over IN (subquery) on large volumes. [RGESN 2.6]
[High] ECO-SQL-05 Missing index on filtered columns — Check the execution plan; index the frequently filtered columns, without duplicating an existing index (each one costs on every write). [RGESN 2.6]
## SQL — writes and processing
[High] ECO-SQL-06 Row-by-row processing (cursor or loop) — UPDATE ... WHERE, INSERT ... SELECT or MERGE in one statement; failing that, BULK COLLECT (with LIMIT) and FORALL in PL/SQL. [RGESN 2.6]
[Medium] ECO-SQL-07 COMMIT per row — COMMIT in sized batches (a few thousand rows), with bounded transactions. [RGESN 2.6]
[Medium] ECO-SQL-08 Mass delete or purge in a single statement — Purge in chunks with pauses; consider TRUNCATE or partitioning where the semantics allow. [RGESN 2.6]
[Low] ECO-SQL-09 Row-by-row logging in production — Log in batches or at the end of the job; keep production levels sober. [RGESN 2.6]
## SQL — data lifecycle
[Low] ECO-SQL-10 Oversized types by default — Size the types to the real need (no BIGINT when INT is enough, no TEXT by default). [RGESN 2.6]
[High] ECO-SQL-11 No retention policy — Define retention and purge at creation time; plan partitioning or archiving for fast-growing tables. [RGESN 7.2]
