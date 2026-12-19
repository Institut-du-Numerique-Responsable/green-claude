## C — memory
[Medium] ECO-C-01 Dynamic allocation to check — One identified free for every allocation, error paths included; reuse buffers inside loops instead of reallocating. [RGESN 2.6]
[Low] ECO-C-02 Large memory area copied — Pass a pointer or an index; keep structures compact (types sized to the need, watch padding on massively instantiated structs). [RGESN 2.6]
## C — CPU and algorithms
[High] ECO-C-03 strlen() in a loop condition — Compute the length once before the loop. [RGESN 2.6]
[Medium] ECO-C-04 Repeated strcat() — Keep an end pointer or use memcpy with an offset; pick structures suited to the volume (hashing, binary search) rather than repeated linear scans. [RGESN 2.6]
## C — I/O and waiting
[Medium] ECO-C-05 Byte-by-byte I/O — Use buffered, block-based I/O (fread/fwrite, writev); always close and release resources. [RGESN 2.6]
[High] ECO-C-06 Busy waiting — Block on poll/epoll/select or a condition variable; build production with -O2 and measure before hand-optimising. [RGESN 2.6]
