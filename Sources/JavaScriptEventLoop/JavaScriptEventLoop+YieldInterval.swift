// Clock and host task scheduling for `JavaScriptEventLoop.yieldInterval`.

import JavaScriptKit
import _Concurrency

#if compiler(>=5.5)

@available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *)
extension JavaScriptEventLoop {

    #if hasFeature(Embedded)
    // `ContinuousClock` is unavailable in Embedded Swift; use `performance.now()` in milliseconds.
    typealias DrainInstant = Double

    func drainClockNow() -> DrainInstant {
        try! performance.now()
    }

    func drainElapsed(since start: DrainInstant) -> Duration {
        .milliseconds(drainClockNow() - start)
    }
    #else
    typealias DrainInstant = ContinuousClock.Instant

    func drainClockNow() -> DrainInstant {
        ContinuousClock.now
    }

    func drainElapsed(since start: DrainInstant) -> Duration {
        start.duration(to: .now)
    }
    #endif
}
#endif
