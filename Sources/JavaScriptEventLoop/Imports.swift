// The JavaScript APIs that the event loop calls.
// Run `Utilities/bridge-js-generate.sh` after editing this file.
import JavaScriptKit

@JSFunction(jsName: "setTimeout", from: .global)
func scheduleTimeout(_ callback: JSObject, _ milliseconds: Double) throws(JSException)

/// Calls `callback` with whether `promise` was fulfilled, and with its value or reason.
@JSFunction(from: .snippet("/JavaScript/scheduler.js"))
func observePromise(_ promise: JSObject, _ callback: JSObject) throws(JSException)

@JSFunction(from: .snippet("/JavaScript/scheduler.js"))
func makeScheduler(
    _ microtask: JSTypedClosure<() -> Void>,
    _ resume: JSTypedClosure<() -> Void>
) throws(JSException) -> _JSScheduler

@JSClass
struct _JSScheduler {
    /// Calls `microtask` in a new microtask.
    @JSFunction func enqueueMicrotask() throws(JSException)
    /// Calls `resume` in a new task, after the host had a chance to do other work.
    @JSFunction func continueJobDrain() throws(JSException)
}

@JSGetter(from: .global) var performance: _JSPerformance

@JSClass
struct _JSPerformance {
    @JSFunction func now() throws(JSException) -> Double
}

@JSGetter(from: .global) var console: _JSConsole

@JSClass
struct _JSConsole {
    @JSFunction func warn(_ message: String) throws(JSException)
}
