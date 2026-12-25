import JavaScriptKit
import XCTest

/// Checks that Swift closures passed to JavaScript are freed, and not before JavaScript
/// is done with them.
final class JSClosureLeakTests: XCTestCase {
    /// Counts the captured values that are still alive.
    private final class Counter {
        var alive = 0
    }

    private final class Marker {
        let counter: Counter
        let onDeinit: () -> Void
        init(_ counter: Counter, onDeinit: @escaping () -> Void = {}) {
            self.counter = counter
            self.onDeinit = onDeinit
            counter.alive += 1
        }
        deinit {
            counter.alive -= 1
            onDeinit()
        }
    }

    private let count = 100

    override func setUp() async throws {
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        throw XCTSkip("Closures are released manually")
        #else
        guard JSObject.global.gc.function != nil else {
            throw XCTSkip("Missing --expose-gc flag")
        }
        #endif
    }

    /// Collects garbage and gives finalizers a chance to run, until `isDone` holds.
    private func collectGarbage(until isDone: () -> Bool = { false }) async throws {
        for _ in 0..<20 where !isDone() {
            _ = JSObject.global.gc.function!()
            // Finalizers run in their own event loop task.
            try await Task.sleep(for: .milliseconds(1))
        }
    }

    private func assertAllFreed(
        _ counter: Counter,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        try await collectGarbage(until: { counter.alive == 0 })
        XCTAssertEqual(counter.alive, 0, "leaked closures", file: file, line: line)
    }

    private func makeClosure(_ counter: Counter, onDeinit: @escaping () -> Void = {}) -> JSClosure {
        let marker = Marker(counter, onDeinit: onDeinit)
        return JSClosure { _ in .number(Double(marker.counter.alive)) }
    }

    private func makeOneshotClosure(_ counter: Counter) -> JSOneshotClosure {
        let marker = Marker(counter)
        return JSOneshotClosure { _ in .number(Double(marker.counter.alive)) }
    }

    // MARK: JSClosure

    func testDroppedClosureIsFreed() async throws {
        let counter = Counter()
        for _ in 0..<count { _ = makeClosure(counter) }
        try await assertAllFreed(counter)
    }

    func testClosureIsFreedOnlyAfterJavaScriptDropsIt() async throws {
        let counter = Counter()
        let holder = JSObject()
        holder.closure = makeClosure(counter).jsValue
        try await collectGarbage()
        XCTAssertEqual(counter.alive, 1)
        XCTAssertEqual(holder.closure.function!(), .number(1))

        holder.closure = .undefined
        try await assertAllFreed(counter)
    }

    func testClosureHeldOnlyBySwiftStaysCallable() async throws {
        let counter = Counter()
        var closure: JSClosure? = makeClosure(counter)
        try await collectGarbage()
        XCTAssertEqual(closure!(), .number(1))

        closure = nil
        try await assertAllFreed(counter)
    }

    func testFreeingClosureCanReleaseAndCreateClosures() async throws {
        let counter = Counter()
        for _ in 0..<count {
            _ = makeClosure(counter) {
                let nested = JSOneshotClosure { _ in .undefined }
                nested.release()
            }
        }
        try await assertAllFreed(counter)
    }

    func testRepeatingTimerIsFreed() async throws {
        let counter = Counter()
        func startAndCancel() {
            let marker = Marker(counter)
            _ = JSTimer(millisecondsDelay: 1000, isRepeating: true) { _ = marker }
        }
        for _ in 0..<count { startAndCancel() }
        try await assertAllFreed(counter)
    }

    // MARK: JSOneshotClosure

    func testCalledOneshotClosureIsFreedImmediately() {
        let counter = Counter()
        XCTAssertEqual(makeOneshotClosure(counter)(), .number(1))
        XCTAssertEqual(counter.alive, 0)
    }

    func testUncalledOneshotClosureIsFreed() async throws {
        let counter = Counter()
        for _ in 0..<count { _ = makeOneshotClosure(counter) }
        try await assertAllFreed(counter)
    }

    func testReleasedClosureNeverCallsAnotherClosure() {
        var calls = 0
        func makeClosure() -> JSOneshotClosure {
            JSOneshotClosure { _ in
                calls += 1
                return .undefined
            }
        }
        let holder = JSObject()
        func releaseClosureHeldByJavaScript() {
            let closure = makeClosure()
            holder.released = closure.jsValue
            closure.release()
        }
        for _ in 0..<count {
            releaseClosureHeldByJavaScript()
            // This one is likely to get the address of the closure object just freed.
            let other = makeClosure()
            let released = holder.released.function!
            XCTAssertThrowsError(try released.throws())
            other.release()
        }
        XCTAssertEqual(calls, 0)
    }

    // MARK: JSPromise

    /// Attaches callbacks to `count` promises and waits for the promises to settle.
    private func settle(_ promise: () -> JSPromise, _ attach: (JSPromise) -> JSPromise) async throws {
        for _ in 0..<count { _ = attach(promise()) }
        try await Task.sleep(for: .milliseconds(1))
    }

    func testThenWithBothCallbacksFreesBothOnceSettled() async throws {
        let counter = Counter()
        func attach(_ promise: JSPromise) -> JSPromise {
            let marker = Marker(counter)
            return promise.then(
                success: { _ -> JSValue in
                    _ = marker
                    return .undefined
                },
                failure: { _ -> JSValue in
                    _ = marker
                    return .undefined
                }
            )
        }
        // No garbage collection is needed.
        try await settle({ .resolve(1) }, attach)
        XCTAssertEqual(counter.alive, 0)
        try await settle({ .reject(1) }, attach)
        XCTAssertEqual(counter.alive, 0)
    }

    func testThenWithBothCallbacksIsFreedWithoutSettling() async throws {
        let counter = Counter()
        func attach(_ promise: JSPromise) -> JSPromise {
            let marker = Marker(counter)
            return promise.then(
                success: { _ -> JSValue in
                    _ = marker
                    return .undefined
                },
                failure: { _ -> JSValue in
                    _ = marker
                    return .undefined
                }
            )
        }
        try await settle({ JSPromise { _ in } }, attach)
        try await assertAllFreed(counter)
    }

    func testAsyncThenWithBothCallbacksIsFreed() async throws {
        let counter = Counter()
        for _ in 0..<count {
            let marker = Marker(counter)
            nonisolated(unsafe) let captured = marker
            _ = JSPromise.resolve(1).then(
                success: { (_: sending JSValue) async throws(JSException) -> JSValue in
                    _ = captured
                    return .undefined
                },
                failure: { (_: sending JSValue) async throws(JSException) -> JSValue in
                    _ = captured
                    return .undefined
                }
            )
        }
        try await assertAllFreed(counter)
    }

    func testSkippedPromiseCallbackIsFreed() async throws {
        let counter = Counter()
        try await settle({ .resolve(1) }) { promise in
            let marker = Marker(counter)
            return promise.catch(failure: { _ -> JSValue in
                _ = marker
                return .undefined
            })
        }
        try await settle({ .reject(1) }) { promise in
            let marker = Marker(counter)
            return promise.then(success: { _ -> JSValue in
                _ = marker
                return .undefined
            }).catch(failure: { _ -> JSValue in .undefined })
        }
        try await assertAllFreed(counter)
    }
}
