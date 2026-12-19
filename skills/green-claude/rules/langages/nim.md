## Nim — memory and build
[Medium] ECO-NIM-01 Sequence copied instead of borrowed — Take openArray[T] or a var/lent parameter so the caller's memory is used in place, and reserve with newSeqOfCap when the size is known. [RGESN 2.6]
[Medium] ECO-NIM-02 Resource closed only on the happy path — Wrap the acquisition in a defer or a try/finally so the close runs on every exit path. [RGESN 2.6]
[Low] ECO-NIM-03 Unbounded compile-time generation — Keep generated code bounded and inspect it when it affects build time or binary size. A template is often enough where a macro was reached for. [RGESN 2.6]
