import JavaScriptKit

@JSFunction(jsName: "setTimeout", from: .global)
func scheduleHostTimeout(_ callback: JSObject, _ delay: Double) throws(JSException)

@JSFunction(from: .snippet("/JavaScript/scheduler.js"))
func observePromise(_ promise: JSObject, _ resume: JSObject) throws(JSException)

@JSFunction(from: .snippet("/JavaScript/scheduler.js"))
func makeScheduler(
    _ microtask: JSTypedClosure<() -> Void>,
    _ resume: JSTypedClosure<() -> Void>
) throws(JSException) -> JSObject

@JSClass
struct HostScheduler {
    @JSFunction func enqueueMicrotask() throws(JSException)
    @JSFunction func continueJobDrain() throws(JSException)
}

@JSGetter(from: .global) var performance: HostPerformance

@JSClass
struct HostPerformance {
    @JSFunction func now() throws(JSException) -> Double
}

@JSGetter(from: .global) var console: HostConsole

@JSClass
struct HostConsole {
    @JSFunction func warn(_ message: String) throws(JSException)
}
