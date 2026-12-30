import JavaScriptEventLoop
import JavaScriptKit

private func measure(_ name: String, _ count: Int, body: (Int) async -> Void) async {
    let clock = ContinuousClock()
    let start = clock.now
    await body(count)
    let elapsed = start.duration(to: clock.now).components
    let ns = Double(elapsed.seconds) * 1e9 + Double(elapsed.attoseconds) / 1e9
    _ = JSObject.global.schedulerSample!(name, ns / Double(count))
}

func runSchedulerBenchmarks() {
    JavaScriptEventLoop.installGlobalExecutor()
    Task.detached {
        let rounds = Int(JSObject.global.schedulerRounds.number!)
        #if _runtime(_multithreaded)
        let worker = try! await WebWorkerTaskExecutor(numberOfThreads: 1)
        defer { worker.terminate() }
        #endif
        for _ in 0...rounds {
            await measure("Task.yield", 30_000) { n in
                for _ in 0..<n { await Task.yield() }
            }
            await measure("Task create and join", 10_000) { n in
                for i in 0..<n {
                    let result = await Task.detached { i }.value
                    precondition(result == i)
                }
            }
            await measure("Microtask chain", 10_000) { n in
                await withUnsafeContinuation { (done: UnsafeContinuation<Void, Never>) in
                    var left = n
                    func next() {
                        left -= 1
                        if left == 0 { done.resume() } else { JavaScriptEventLoop.shared.queueMicrotask(next) }
                    }
                    JavaScriptEventLoop.shared.queueMicrotask(next)
                }
            }
            await measure("Timer batch", 1_000) { n in
                await withUnsafeContinuation { (done: UnsafeContinuation<Void, Never>) in
                    var left = n
                    for _ in 0..<n {
                        JavaScriptEventLoop.shared.setTimeout(0) {
                            left -= 1
                            if left == 0 { done.resume() }
                        }
                    }
                }
            }
            let promise = JSPromise.resolve(42)
            await measure("Promise resume", 5_000) { n in
                for _ in 0..<n {
                    let value = try! await promise.value
                    precondition(value.number == 42)
                }
            }
            await measure("Host task yield", 500) { n in
                JavaScriptEventLoop.shared.yieldInterval = .zero
                defer { JavaScriptEventLoop.shared.yieldInterval = nil }
                for _ in 0..<n { await Task.yield() }
            }
            #if _runtime(_multithreaded)
            await measure("Worker round trip", 500) { n in
                for i in 0..<n {
                    let task = Task(executorPreference: worker) {
                        if i == 0 { precondition(JSObject.global.schedulerSample.isUndefined) }
                        return i
                    }
                    let result = await task.value
                    precondition(result == i)
                }
            }
            // Hold the only worker while filling its queue, then drain the entire burst.
            await measure("Worker burst", 8_000) { n in
                let producer = Task(executorPreference: worker) {
                    let tasks = (0..<n).map { i in Task(executorPreference: worker) { i } }
                    for (i, task) in tasks.enumerated() {
                        let result = await task.value
                        precondition(result == i)
                    }
                }
                await producer.value
            }
            let task = Task(executorPreference: worker) {
                let promise = JSPromise.resolve(42)
                let start = ContinuousClock.now
                for _ in 0..<5_000 {
                    let value = try! await promise.value
                    precondition(value.number == 42)
                }
                return start.duration(to: .now)
            }
            let elapsed = await task.value.components
            _ = JSObject.global.schedulerSample!(
                "Worker Promise resume",
                (Double(elapsed.seconds) * 1e9 + Double(elapsed.attoseconds) / 1e9) / 5000
            )
            #endif
        }
        _ = JSObject.global.schedulerDone!()
    }
}
