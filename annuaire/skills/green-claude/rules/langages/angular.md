## Angular — change detection
[Medium] ECO-NG-01 Component without OnPush — Set changeDetection: ChangeDetectionStrategy.OnPush and drive updates through immutable inputs or signals. Verify the check frequency with the profiler. [RGESN 2.6]
[Medium] ECO-NG-02 Method called from a template — Precompute the value in the component, or expose it as a pipe with pure: true so the result is cached. [RGESN 2.6]
[High] ECO-NG-03 Subscription never torn down — Prefer the async pipe, which unsubscribes for you. Otherwise take until a destroy subject and complete it in ngOnDestroy. [RGESN 2.6]
