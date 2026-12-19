## Shell — processes
[High] ECO-SH-01 Command substitution inside a loop — Do the work in one pass: awk, sed or a single pipeline. Where the loop must stay, hoist whatever does not depend on the iteration out of it. [RGESN 2.6]
[Low] ECO-SH-02 Useless use of cat — Redirect instead: command < file, or pass the filename as an argument. [RGESN 2.6]
[Low] ECO-SH-03 Chained greps and cuts — Collapse the chain into one awk or sed pass, as long as it stays readable. Readability wins over a saved fork. [RGESN 2.6]
## Shell — waiting and I/O
[Medium] ECO-SH-04 Polling loop — Block on the event instead: wait for the PID, inotifywait, a queue, or a signal. Where polling is the only option, widen the interval and give the loop a bound. [RGESN 2.6]
[Medium] ECO-SH-05 Temporary file with no cleanup — Pair every mktemp with a trap that removes it on EXIT, so the cleanup happens on the error paths too. [RGESN 2.6]
[Low] ECO-SH-06 Unbounded output to a log or a file — Bound what you write: a log level, rotation, or a retention job. A script that writes a log should also say who deletes it. [RGESN 7.2]
