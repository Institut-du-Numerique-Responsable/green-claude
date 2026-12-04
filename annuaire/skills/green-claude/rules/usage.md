## Manage the context
[High] USAGE-CTX-01 Context minimalism — Write a short brief with the goal and the constraints. Do not paste whole files when the model can read them itself if needed.
[High] USAGE-CTX-02 Rewind rather than patch — Double-tap Esc or /rewind to return before the mistake, then restate the request with what you learned.
[High] USAGE-CTX-03 /clear for a new task, /compact for a related one — Before each new task, ask whether you need that history. No: /clear. Partly: /compact <instruction>.
[Medium] USAGE-CTX-04 Shrink the context once it stops helping — At a stable point, keep the goal, the decisions and the verified state; drop only the threads that no longer serve.
[Medium] USAGE-CTX-05 Map the code instead of re-reading it — Generate an index file (for example CODEMAP.md) or a repository knowledge graph with a dedicated tool, such as the open-source graphify skill (MIT, github.com/Graphify-Labs/graphify) which turns a code folder into a queryable graph. Read it first rather than exploring blind.
## Prepare the task
[High] USAGE-BRIEF-01 Full context in the first message — For example: "Goal: rate limiting on /api/login. Constraints: no DB schema change, use Redis. Acceptance: 5 req/min per IP returns 429, existing tests still green."
[Medium] USAGE-BRIEF-02 Delegate instead of micromanaging — Write the full brief (see USAGE-BRIEF-01), then step in when a decision, an authorisation or a correction is genuinely required.
[High] USAGE-BRIEF-03 Ask before you build — Before a task of any size, name the assumption that would change the shape of the work if it were wrong. If it is genuinely ambiguous, ask that one question and wait. If it is not, state the assumption in one line and proceed. Do not stack questions: one blocking question beats four that could have been answered by reading the repository.
## Capture durable conventions
[High] USAGE-MEM-01 Write the rule instead of correcting again — When a correction reveals a durable convention, propose a concise rule in CLAUDE.md and have it reviewed before adopting it.
[Medium] USAGE-MEM-02 A skill for whatever repeats — Create commands in .claude/commands/ and skills shared through git for the whole team.
[Medium] USAGE-MEM-03 Write commit messages and PR descriptions for the next reader — One clear sentence for what changed, one or two for why if it is not obvious from the diff. Name the specific fix or feature, not "various improvements". Keep it short: state the point once, plainly, without an admin explaining how thorough they were.
## Verify so you don't redo
[High] USAGE-VERIF-01 Give Claude a way to check its own work — Put the test command, the URL to check or the measurable criterion in the brief. Require the verification before anything is called done.
## Size the compute to the task
[Medium] USAGE-CPU-03 Minimal mode for scripts that tolerate it — In scripts and cron jobs: claude -p --bare "...", naming explicitly the only context that is required.
