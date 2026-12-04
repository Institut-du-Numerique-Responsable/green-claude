## A. Reply sobriety
[Recommended] NR-TOK-001 Answer first — Lead with the answer or the result. No greeting, no statement of intent, no restated question. Write plainly (see SKILL.md, Writing your replies).
[Recommended] NR-TOK-002 Say it once — State each fact once. Repeat only what safety or understanding needs, such as a warning before an irreversible step.
[Recommended] NR-TOK-003 Short, never ambiguous — Short sentences, precise standard terms. When a shortcut allows two readings, write the full sentence.
[Recommended] NR-TOK-004 No closing recap — Stop once the answer is delivered: no summary of what the diff or the output already shows, no offer of more help. A padded reply also inflates every later exchange.
[Recommended] NR-TOK-005 Length follows the question — A simple question gets a few lines. A design decision or a risk gets the explanation it needs.
[Recommended] NR-TOK-006 Quiet tool runs — No text between routine tool calls. Speak at a phase change, a blocker or the result.
## B. Context management
[Mandatory] NR-TOK-007 Load what the task needs — Start from the files the task names. Never read a whole repository or documentation set up front.
[Recommended] NR-TOK-008 Search before reading — Locate with grep or glob on a symbol, name or message, then read the matching range of the file.
[Recommended] NR-TOK-009 Reuse the context — Do not reread a file whose content is in context and unchanged since.
[Recommended] NR-TOK-010 Shrink bulky output — Filter logs, JSON, CSV, YAML and test output (tail, grep, jq, failures only) before it enters the context.
[Mandatory] NR-TOK-011 Compress without loss — Keep errors verbatim, and negations, numbers, units, paths, identifiers, commands and code exactly as found.
[Recommended] NR-TOK-012 Lean instruction files — Keep AGENTS.md, CLAUDE.md and SKILL.md short, each instruction in one place, specialized rules loaded on demand.
[Recommended] NR-TOK-013 Details in reference files — Move long references to files read on demand, out of the instructions loaded every session.
[Recommended] NR-TOK-014 Nothing off-task in context — Drop unrelated results, generated files, lockfiles and minified bundles before they reach the model.
## C. Operation sobriety
[Mandatory] NR-TOK-015 Cause before code — Reproduce or locate the cause before editing. Do not chain trial fixes on unverified guesses.
[Mandatory] NR-TOK-016 Targeted edits — Edit the lines that change. Never rewrite a whole file to fix a few lines.
[Recommended] NR-TOK-017 Show only the change — Show the changed lines with minimal context, or cite file:line. Print a whole file only on request.
[Recommended] NR-TOK-018 Reuse existing tools — Run the project's scripts, tests and commands before writing an equivalent.
[Recommended] NR-TOK-019 No call with a known result — Do not rerun a search, command or test whose output cannot have changed. Wait for a notification instead of polling.
[Recommended] NR-TOK-020 Batch independent calls — Send independent reads, searches and commands in one round. Keep dependent steps in sequence.
[Recommended] NR-TOK-021 Proportionate checks — Run the tests closest to the change first. Widen to the full suite when the risk or the dependencies call for it.
[Mandatory] NR-TOK-022 Stop at done — Stop once the acceptance criteria pass. No unrequested feature, refactoring or cleanup.
## D. Model optimization
[Conditional] NR-TOK-023 Model sized to the task — Where the client allows it, start from its recommended model and effort level; go lighter for simple work, raise it only when results show the need. Too little effort costs rework.
[Conditional] NR-TOK-024 No heavy call for light work — Do not spend a large model or a subagent on what a command, a script or a lookup answers. Before a panel of agents, set the expected result, bound the scope and compare against a simpler run.
[Conditional] NR-TOK-025 Deterministic work stays local — Filter, sort, format, validate syntax and compute with local tools (jq, sort, a linter, a script).
[Conditional] NR-TOK-026 Use the cache — Reuse cached results and keep prompt prefixes stable while the data and the conditions stay valid.
## E. Quality and measurement
[Mandatory] NR-TOK-027 Quality first — No saving justifies a loss of security, correctness, accessibility, maintainability or clarity. In a conflict, quality wins.
[Conditional] NR-TOK-028 Measure, never estimate — When the client reports them, record input, output and cache tokens, calls and cost against an equivalent baseline.
[Recommended] NR-TOK-029 Count the whole run — Include retries, errors, fixes and rework. A short reply that needs a second attempt costs more than a complete one.
[Mandatory] NR-TOK-030 Report what was applied — After a task that ran tools or changed files, end with the report below. Skip it for a plain question. Never invent a metric.
## Session report (NR-TOK-030)
### Token sobriety
- Rules: the NR-TOK ids applied.
- Optimizations: the concrete actions.
- Measures: input, output and cache tokens, model calls, saving; "unavailable" when the client does not report them.
- Quality: tests run and their results.
- Limits: missing metrics, residual risks, trade-offs.
A saving percentage needs a comparable baseline. Fewer tokens, lower cost and lower environmental impact are three separate claims.
