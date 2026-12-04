## 6. Frontend
[High] ECO-FRONT-01 No heavy library for a minor need — Prefer the language's native functions or lighter alternatives (date-fns, Alpine.js).
[High] ECO-FRONT-02 Load on demand (lazy loading) — Use loading="lazy" on images and iframes, and code splitting (dynamic import) for routes and components.
[Medium] ECO-FRONT-03 Minify and compress assets — Enable minification in the build (esbuild, Terser, CSSNano): it is free and it applies every time.
[Medium] ECO-FRONT-04 Limit and prune dependencies — Audit regularly (npm prune, depcheck, bundle analyzer) and remove unused dependencies.
[Low] ECO-FRONT-05 No dead code — Remove the dead code you find; if it is a temporary debugging early return, take it out before shipping.
[Low] ECO-FRONT-06 Avoid implicit global variables — Wrap the code in an IIFE or a module, or scope the variable to the function that uses it. When the global is required (a third-party script), assign it explicitly as a property of an existing global object rather than as a bare variable.
[High] ECO-FRONT-07 No synchronous XHR request — Use fetch() or an asynchronous XHR (true, the default). There is no legitimate frontend use case for it today.
[Medium] ECO-FRONT-08 Keep the DOM neither too large nor too deep — Simplify the HTML structure, paginate long lists, and flatten needless container nesting (divitis).
[Low] ECO-FRONT-09 No duplicate HTML IDs — Rename the duplicates; use a class when several elements must share the same style or behaviour.
[Low] ECO-FRONT-10 No excessive use of !important — Lower selector specificity rather than forcing it with !important; keep its use for exceptional, documented cases such as overriding a third-party library.
[Low] ECO-FRONT-11 No duplicate CSS selectors or properties — Merge identical selectors and remove redundant properties within a single block.
[Low] ECO-FRONT-12 No legacy CSS hacks for obsolete browsers — Check your actual audience statistics before keeping these hacks; remove them when IE6/7/8 support is no longer a justified need.
[Medium] ECO-FRONT-13 Defer the loading of non-critical scripts — Add async (a script independent of the DOM and of execution order) or defer (a script that must run after parsing, in order), whichever fits.
[Medium] ECO-FRONT-14 Do not defer what the user is waiting for — Load the above-the-fold image eagerly and mark it fetchpriority="high". Defer what is below the fold and what an interaction will reveal. Confirm the split against a trace on a slow connection, not against intuition.
[High] ECO-FRONT-15 Set a weight and request budget per screen — Set a maximum weight and a maximum number of requests per screen, check them in continuous integration, and treat going over as a defect.
[Medium] ECO-FRONT-16 Use device sensors only when the service needs them — Request a sensor only when the user triggers the feature that needs it, at the lowest precision that works, and stop it as soon as the task ends.
[Low] ECO-FRONT-17 Serve static resources from as few domains as possible — Host the static resources you publish on the main domain or a single dedicated one, rather than spreading them across several.
