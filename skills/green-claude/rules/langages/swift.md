## Swift — device energy
[High] ECO-SW-01 Sensor left running — Stop the updates as soon as the screen or the task that needed them goes away, ask for the coarsest accuracy that works, and prefer significant-change monitoring over continuous updates.
[Medium] ECO-SW-02 Timer used to poll — Drive the refresh from an event: a push notification, a WebSocket, a delegate callback. Where a timer is unavoidable, invalidate it when the view disappears and widen the interval.
[High] ECO-SW-06 Highest location accuracy requested — Ask for the coarsest accuracy the feature needs (kCLLocationAccuracyHundredMeters, kCLLocationAccuracyKilometer, or reduced accuracy), and raise it only while the user is navigating.
[Medium] ECO-SW-07 Location kept running in the background — Prefer significant-change or visit monitoring in the background. If continuous updates are required, set pausesLocationUpdatesAutomatically and an activityType so the system can pause them.
[Low] ECO-SW-08 Timer with no tolerance — Set timer.tolerance to at least a tenth of the interval, or pass tolerance: to Timer.publish.
[Medium] ECO-SW-09 Screen kept awake — Set it only while the feature that needs it runs (video playback, navigation), and set it back to false when that ends or the view disappears.
[Medium] ECO-SW-10 Heavy background task that does not wait for power — Set requiresExternalPower = true (and requiresNetworkConnectivity only if needed) so the work runs while the device charges.
## Swift — resources and I/O
[High] ECO-SW-03 Main thread blocked — Keep the main thread for the interface. Move the work to a background queue or an async task, and update the UI when it returns.
[High] ECO-SW-04 Remote resource loaded synchronously and whole — Fetch with a shared URLSession (data(from:) or a download task for large files), which reuses connections, honours the HTTP cache and runs off the main thread.
[Medium] ECO-SW-05 URLSession built per request — Share one session for the app or the service, configured once with its cache policy and timeouts.
[Low] ECO-SW-11 Network session ignores Low Data Mode — For prefetching, sync and large media, set allowsConstrainedNetworkAccess = false (and allowsExpensiveNetworkAccess = false where it fits), and fall back to a lighter request when it fails with constrained network.
[Medium] ECO-SW-12 Image decoded at full size for a small display — Downsample to the display size with CGImageSourceCreateThumbnailAtIndex (kCGImageSourceThumbnailMaxPixelSize) or preparingThumbnail(of:), and cache the result.
[Medium] ECO-SW-13 Observed object created by the view — Use @StateObject (or @State with an @Observable class) for an object the view owns, and @ObservedObject only for one passed in.
[Medium] ECO-SW-14 Core Data fetch with no limit — Set fetchBatchSize for lists, fetchLimit when you need a few rows, propertiesToFetch for a subset of fields, or count(for:) when you only need the number.
[Low] ECO-SW-15 UserDefaults synchronize() — Remove the call. UserDefaults saves on its own.
