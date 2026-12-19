## C++ — copies and allocations
[Medium] ECO-CPP-01 Non-trivial object passed by value — Pass by const&; std::move to transfer ownership; non-owning views (std::string_view, std::span) to read without copying. [RGESN 2.6]
[Low] ECO-CPP-02 vector without reserve() or emplace — reserve() when the size is predictable, emplace_back rather than push_back of a temporary; reuse buffers (clear() keeps the capacity). [RGESN 2.6]
[Low] ECO-CPP-03 shared_ptr by default — unique_ptr by default, shared_ptr only when ownership is genuinely shared; RAII throughout. [RGESN 2.6]
## C++ — containers and algorithms
[Medium] ECO-CPP-04 Repeated linear search — unordered_map/unordered_set for frequent lookups; STL and ranges algorithms rather than successive copies. [RGESN 2.6]
## C++ — I/O and waiting
[Medium] ECO-CPP-05 File loaded entirely into memory — Buffered, block-based I/O, and streaming for large volumes. [RGESN 2.6]
[High] ECO-CPP-06 Busy waiting — condition_variable, poll/epoll or async primitives; build production with optimisations and profile before any manual optimisation. [RGESN 2.6]
