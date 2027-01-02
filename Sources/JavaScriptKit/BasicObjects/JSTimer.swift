/// This timer is an abstraction over [`setInterval`](https://developer.mozilla.org/en-US/docs/Web/API/WindowOrWorkerGlobalScope/setInterval)
/// / [`clearInterval`](https://developer.mozilla.org/en-US/docs/Web/API/WindowOrWorkerGlobalScope/clearInterval) and
/// [`setTimeout`](https://developer.mozilla.org/en-US/docs/Web/API/WindowOrWorkerGlobalScope/setTimeout)
/// / [`clearTimeout`](https://developer.mozilla.org/en-US/docs/Web/API/WindowOrWorkerGlobalScope/setTimeout)
/// JavaScript functions. It intentionally doesn't match the JavaScript API, as a special care is
/// needed to hold a reference to the timer closure and to call `JSClosure.release()` on it when the
/// timer is deallocated. As a user, you have to hold a reference to a `JSTimer` instance for it to stay
/// valid. The `JSTimer` API is also intentionally trivial, the timer is started right away, and the
/// only way to invalidate the timer is to bring the reference count of the `JSTimer` instance to zero.
/// For invalidation you should either store the timer in an optional property and assign `nil` to it,
/// or deallocate the object that owns the timer.
public final class JSTimer {
    enum ClosureStorage {
        case oneshot(JSOneshotClosure)
        case repeating(JSClosure)

        var jsObject: JSObject {
            switch self {
            case .oneshot(let closure): return closure.jsObject
            case .repeating(let closure): return closure.jsObject
            }
        }

        func release() {
            switch self {
            case .oneshot(let closure):
                closure.release()
            case .repeating(let closure):
                #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
                closure.release()
                #else
                break  // no-op
                #endif
            }
        }
    }

    /// Indicates whether this timer instance calls its callback repeatedly at a given delay.
    public let isRepeating: Bool

    private let closure: ClosureStorage

    /** Node.js and browser APIs are slightly different. `setTimeout`/`setInterval` return an object
     in Node.js, while browsers return a number. Fortunately, clearTimeout and clearInterval take
     corresponding types as their arguments, and we can store either as JSValue, so we can treat both
     cases uniformly.
     */
    private let value: JSValue

    /**
     Creates a new timer instance that calls `setInterval` or `setTimeout` JavaScript functions for you
     under the hood.
     - Parameters:
     - millisecondsDelay: the amount of milliseconds before the `callback` closure is executed.
     - isRepeating: when `true` the `callback` closure is executed repeatedly at given
     `millisecondsDelay` intervals indefinitely until the timer is deallocated.
     - callback: the closure to be executed after a given `millisecondsDelay` interval.
     */
    public init(millisecondsDelay: Double, isRepeating: Bool = false, callback: @escaping () -> Void) {
        if isRepeating {
            closure = .repeating(
                JSClosure { _ in
                    callback()
                    return .undefined
                }
            )
        } else {
            closure = .oneshot(
                JSOneshotClosure { _ in
                    callback()
                    return .undefined
                }
            )
        }
        self.isRepeating = isRepeating
        if isRepeating {
            value = try! setInterval(closure.jsObject, millisecondsDelay)
        } else {
            value = try! setTimeout(closure.jsObject, millisecondsDelay)
        }
    }

    /** Makes a corresponding `clearTimeout` or `clearInterval` call, depending on whether this timer
     instance is repeating. The `closure` instance is released manually here, as it is required for
     bridged closure instances.
     */
    deinit {
        if isRepeating {
            try! clearInterval(value)
        } else {
            try! clearTimeout(value)
        }
        closure.release()
    }
}
