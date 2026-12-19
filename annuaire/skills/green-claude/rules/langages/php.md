## PHP — data access
[High] ECO-PHP-01 Unbounded collection loaded — Paginate every exposed list; walk large volumes in batches with chunk()/cursor() (Eloquent) or toIterable() (Doctrine). [RGESN 2.6]
[High] ECO-PHP-02 Association walked in a loop (N+1) — Eager loading: with() (Eloquent) or a fetch join / DQL join (Doctrine); project the useful columns rather than full entities. [RGESN 2.6]
[Medium] ECO-PHP-03 Row-by-row writes — Multi-row insert(), upsert() or batches; exists() rather than count() > 0. [RGESN 2.6]
## PHP — memory and streams
[Medium] ECO-PHP-04 File loaded entirely into memory — Read as a stream (fopen plus block reads), fputcsv and streams for exports; generators (yield) to produce long sequences. [RGESN 2.6]
[Medium] ECO-PHP-05 Linear search in a large array — Index by key and test with isset($index[$k]) (constant time). [RGESN 2.6]
## PHP — execution and infrastructure
[Medium] ECO-PHP-06 One HTTP connection per call — A shared, injected HTTP client (Guzzle); persistent PDO connections or a pool, depending on the platform. [RGESN 2.6]
[Medium] ECO-PHP-07 File cache with no purge — A bounded, expiring cache (APCu, Redis with a TTL); OPcache enabled in production, optimised autoload (composer dump-autoload -o). [RGESN 7.1]
