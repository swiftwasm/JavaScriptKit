import _CJavaScriptKit
#if hasFeature(Embedded) && os(WASI)
import _Concurrency
#endif

/// `JSClosureProtocol` wraps Swift closure objects for use in JavaScript. Conforming types
/// are responsible for managing the lifetime of the closure they wrap, but can delegate that
/// task to the user by requiring an explicit `release()` call.
public protocol JSClosureProtocol: ConvertibleToJSValue {

    /// The JavaScript function that calls the Swift closure.
    var jsObject: JSObject { get }

    /// Release this function resource.
    /// After calling `release`, calling this function from JavaScript will fail.
    func release()
}

extension JSClosureProtocol {
    public var jsValue: JSValue { .object(jsObject) }

    /// Calls the JavaScript function with the given `arguments`.
    @discardableResult
    public func callAsFunction(arguments: [JSValue]) -> JSValue {
        jsObject(arguments: arguments)
    }

    #if !hasFeature(Embedded) || compiler(>=6.4)
    /// Calls the JavaScript function with the given `arguments`.
    @discardableResult
    public func callAsFunction(arguments: [ConvertibleToJSValue]) -> JSValue {
        jsObject(arguments: arguments)
    }

    /// Calls the JavaScript function with the given `arguments`.
    @discardableResult
    public func callAsFunction(_ arguments: ConvertibleToJSValue...) -> JSValue {
        jsObject(arguments: arguments)
    }

    /// Calls the JavaScript function with the given `arguments`, and with `this` as its context.
    @discardableResult
    public func callAsFunction(this: JSObject, arguments: [ConvertibleToJSValue]) -> JSValue {
        jsObject(this: this, arguments: arguments)
    }

    /// Calls the JavaScript function with the given `arguments`, and with `this` as its context.
    @discardableResult
    public func callAsFunction(this: JSObject, _ arguments: ConvertibleToJSValue...) -> JSValue {
        jsObject(this: this, arguments: arguments)
    }
    #endif
}

/// The function type that BridgeJS bridges for ``JSClosure`` and ``JSOneshotClosure``. JavaScript passes
/// the arguments as one array, see `variadic` in `support.js`.
private typealias JSClosureFunction = JSTypedClosure<([JSValue]) -> JSValue>

private func callJSClosureBody(
    _ body: (sending [JSValue]) -> JSValue,
    _ arguments: [JSValue],
    file: StaticString,
    line: UInt32
) -> JSValue {
    #if Tracing
    let traceEnd = JSTracingHooks.beginJSClosureCall(
        JSTracing.JSClosureCallInfo(fileID: file.description, line: UInt(line))
    )
    defer { traceEnd?() }
    #endif
    // The array was made for this call, so nothing else refers to it.
    nonisolated(unsafe) let arguments = arguments
    return body(arguments)
}

/// The body of a closure that Swift can release before JavaScript drops the function.
private final class ReleasableJSClosureBody {
    private var body: ((sending [JSValue]) -> JSValue)?
    private let isOneshot: Bool
    private let file: StaticString
    private let line: UInt32
    #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
    /// There may be no finalizer, so `release()` has to free the function too.
    private var function: JSClosureFunction?
    #endif

    init(_ body: @escaping (sending [JSValue]) -> JSValue, isOneshot: Bool, file: StaticString, line: UInt32) {
        self.body = body
        self.isOneshot = isOneshot
        self.file = file
        self.line = line
    }

    /// Creates the JavaScript function, which owns this body.
    func makeFunction() -> JSClosureFunction {
        let function = JSClosureFunction(fileID: file, line: line) { self.call($0) }
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        self.function = function
        #endif
        return function
    }

    private func call(_ arguments: [JSValue]) -> JSValue {
        guard let body else {
            reportReleasedClosure(file.description, Double(line))
            return .undefined
        }
        defer { if isOneshot { release() } }
        return callJSClosureBody(body, arguments, file: file, line: line)
    }

    func release() {
        // Destroying the body can run a `deinit` that creates or releases other closures, so finish
        // the changes first.
        let released = body
        body = nil
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        function?.release()
        function = nil
        #endif
        withExtendedLifetime(released) {}
    }
}

/// `JSOneshotClosure` is a JavaScript function that can be called only once. This type can be used
/// for optimized memory management when compared to the common `JSClosure`.
public struct JSOneshotClosure: JSClosureProtocol, Equatable {
    public let jsObject: JSObject

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.jsObject == rhs.jsObject }

    private let body: ReleasableJSClosureBody

    public init(
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping (sending [JSValue]) -> JSValue
    ) {
        self.body = ReleasableJSClosureBody(body, isOneshot: true, file: file, line: line)
        jsObject = variadic(self.body.makeFunction())
    }

    #if compiler(>=5.5) && (!hasFeature(Embedded) || os(WASI))
    /// Creates a new `JSOneshotClosure` that calls the given Swift function asynchronously.
    ///
    /// - Parameters:
    ///   - priority: The priority of the new unstructured Task created under the hood.
    ///   - body: The Swift function to call asynchronously.
    ///   - file: The file identifier where the function is defined.
    ///   - line: The line number where the function is defined.
    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    public static func async(
        priority: TaskPriority? = nil,
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping (sending [JSValue]) async throws(JSException) -> JSValue
    ) -> JSOneshotClosure {
        JSOneshotClosure(file: file, line: line, makeAsyncClosure(priority: priority, body))
    }

    /// Creates a new `JSOneshotClosure` that calls the given Swift function asynchronously.
    ///
    /// - Parameters:
    ///   - taskExecutor: The executor preference of the new unstructured Task created under the hood.
    ///   - priority: The priority of the new unstructured Task created under the hood.
    ///   - body: The Swift function to call asynchronously.
    ///   - file: The file identifier where the function is defined.
    ///   - line: The line number where the function is defined.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0, *)
    public static func async(
        executorPreference taskExecutor: (any TaskExecutor)? = nil,
        priority: TaskPriority? = nil,
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping (sending [JSValue]) async throws(JSException) -> JSValue
    ) -> JSOneshotClosure {
        JSOneshotClosure(
            file: file,
            line: line,
            makeAsyncClosure(executorPreference: taskExecutor, priority: priority, body)
        )
    }
    #endif

    /// Release this function resource.
    /// After calling `release`, calling this function from JavaScript will fail.
    public func release() {
        #if _runtime(_multithreaded)
        // JavaScript may be calling the closure on its own thread.
        guard jsObject.ownerTid == swjs_get_worker_thread_id_cached() else { return }
        #endif
        body.release()
    }
}

/// `JSClosure` represents a JavaScript function the body of which is written in Swift.
/// This type can be passed as a callback handler to JavaScript functions.
///
/// e.g.
/// ```swift
/// let eventListener = JSClosure { _ in
///     ...
///     return JSValue.undefined
/// }
///
/// button.addEventListener!("click", eventListener)
/// ...
/// button.removeEventListener!("click", eventListener)
/// ```
///
/// ## Lifetime
///
/// The Swift closure is freed some time after both Swift and JavaScript have dropped the
/// function, once the JavaScript garbage collector finds it unreachable and the event loop
/// gets a turn.
///
/// A closure that captures an object which in turn holds the closure is never freed, because
/// neither Swift nor the garbage collector can see the whole cycle:
///
/// ```swift
/// button.onclick = .object(JSClosure { _ in
///     button.disabled = true
///     return .undefined
/// })
/// ```
///
/// Break the cycle when the closure is no longer needed, for example by clearing the handler:
///
/// ```swift
/// button.onclick = .null
/// ```
///
public struct JSClosure: JSClosureProtocol, Equatable {
    public let jsObject: JSObject

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.jsObject == rhs.jsObject }

    #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
    private let body: ReleasableJSClosureBody
    #endif

    @available(
        *,
        deprecated,
        message:
            "This initializer will be removed in the next minor version update. Please use `init(_ body: @escaping ([JSValue]) -> JSValue)` and add `return .undefined` to the end of your closure"
    )
    @_disfavoredOverload
    public init(_ body: @escaping ([JSValue]) -> Void) {
        self.init({
            body($0)
            return .undefined
        })
    }

    public init(
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping (sending [JSValue]) -> JSValue
    ) {
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        self.body = ReleasableJSClosureBody(body, isOneshot: false, file: file, line: line)
        jsObject = variadic(self.body.makeFunction())
        #else
        let function = JSClosureFunction(fileID: file, line: line) { arguments in
            callJSClosureBody(body, arguments, file: file, line: line)
        }
        jsObject = variadic(function)
        #endif
    }

    #if compiler(>=5.5) && (!hasFeature(Embedded) || os(WASI))
    /// Creates a new `JSClosure` that calls the given Swift function asynchronously.
    ///
    /// - Parameters:
    ///   - priority: The priority of the new unstructured Task created under the hood.
    ///   - body: The Swift function to call asynchronously.
    ///   - file: The file identifier where the function is defined.
    ///   - line: The line number where the function is defined.
    @available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
    public static func async(
        priority: TaskPriority? = nil,
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping @isolated(any) (sending [JSValue]) async throws(JSException) -> JSValue
    ) -> JSClosure {
        JSClosure(file: file, line: line, makeAsyncClosure(priority: priority, body))
    }

    /// Creates a new `JSClosure` that calls the given Swift function asynchronously.
    ///
    /// - Parameters:
    ///   - taskExecutor: The executor preference of the new unstructured Task created under the hood.
    ///   - priority: The priority of the new unstructured Task created under the hood.
    ///   - body: The Swift function to call asynchronously.
    ///   - file: The file identifier where the function is defined.
    ///   - line: The line number where the function is defined.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0, *)
    public static func async(
        executorPreference taskExecutor: (any TaskExecutor)? = nil,
        priority: TaskPriority? = nil,
        file: StaticString = #fileID,
        line: UInt32 = #line,
        _ body: @escaping (sending [JSValue]) async throws(JSException) -> JSValue
    ) -> JSClosure {
        JSClosure(file: file, line: line, makeAsyncClosure(executorPreference: taskExecutor, priority: priority, body))
    }
    #endif
}

/// Heap storage for typed closures generated by BridgeJS.
///
/// The storage is owned by the JavaScript closure and keeps the call-site metadata
/// so that calls after `release()` can report a helpful error.
@_spi(BridgeJS) public final class _BridgeJSTypedClosureBox<Signature>: _BridgedSwiftClosureBox {
    @_spi(BridgeJS) public var closure: Signature
    var isManuallyReleased: Bool = false

    init(_ closure: Signature) {
        self.closure = closure
    }
}

/// A typed handle to a JavaScript closure generated by BridgeJS.
///
/// Use `JSTypedClosure` when you need to pass a Swift closure to JavaScript and then
/// manage its lifetime explicitly from Swift. You must call `release()` when the closure
/// is no longer needed. After releasing, any attempt to invoke the closure from JavaScript
/// throws a `JSException` (no crash), including a file/line message pointing to where the
/// typed closure was created.
///
/// The underlying JavaScript function is also registered with a `FinalizationRegistry` as a
/// safety net to release the Swift closure storage if `release()` is forgotten, but this
/// is non-deterministic and should not be relied on for timely cleanup.
///
/// ```swift
/// @JSFunction func someJSFunction(_ c: JSTypedClosure<(Int) -> Int>) throws(JSException)
/// let closure = JSTypedClosure<(Int) -> Int> { $0 + 1 }
/// defer { closure.release() }
/// try someJSFunction(closure)
/// ```
public struct JSTypedClosure<Signature> {
    private let storage: _BridgeJSTypedClosureBox<Signature>
    private let _jsObject: JSObject

    @_spi(BridgeJS)
    public init(
        makeClosure: (_ pointer: UnsafeMutableRawPointer, _ fileID: UnsafePointer<UInt8>, _ line: UInt32) -> Int32,
        body: Signature,
        fileID: StaticString,
        line: UInt32
    ) {
        let storage = _BridgeJSTypedClosureBox<Signature>(body)
        // NOTE: Perform an unbalanced retain to give the closure box storage ownership
        // to the JavaScript side. It will be balanced by two code paths:
        //
        // 1. When the JS closure made by `makeClosure` is GC'ed, the FinalizationRegistry
        //    will call `_bjs_release_swift_closure` to release the closure box storage.
        // 2. When Swift side manually calls `release()` on the closure, it will release
        //    the closure box storage.
        let pointer = Unmanaged.passRetained(storage).toOpaque()
        let id = makeClosure(pointer, fileID.utf8Start, line)
        self._jsObject = JSObject(id: UInt32(bitPattern: id))
        self.storage = storage
    }

    @_spi(BridgeJS)
    public func bridgeJSLowerParameter() -> Int32 {
        return _jsObject.bridgeJSLowerParameter()
    }

    @_spi(BridgeJS)
    public func bridgeJSLowerReturn() -> Int32 {
        return _jsObject.bridgeJSLowerReturn()
    }

    /// The underlying JavaScript function handle.
    ///
    /// Use this when you need to store or compare the JS function identity on the JavaScript side.
    public var jsObject: JSObject { _jsObject }

    /// Releases the Swift closure storage owned by this typed closure.
    ///
    /// Call this exactly once when the closure is no longer needed by JavaScript.
    /// After release, any attempt to invoke the closure from JavaScript throws a `JSException`
    /// describing a call on a released `JSTypedClosure`.
    /// Calling `release()` multiple times has no effect.
    public func release() {
        guard !storage.isManuallyReleased else {
            // Already manually released
            return
        }
        storage.isManuallyReleased = true
        // Unregister the closure from the FinalizationRegistry because we here decrement
        // the refcount of the storage, so the finalizer won't be responsible for releasing it.
        _swift_js_closure_unregister(Int32(bitPattern: _jsObject.id))
        // Balance the retain given to the JavaScript side
        Unmanaged.passUnretained(storage).release()
    }
}

#if compiler(>=5.5) && (!hasFeature(Embedded) || os(WASI))
@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
private func makeAsyncClosure(
    priority: TaskPriority?,
    _ body: @escaping @isolated(any) (sending [JSValue]) async throws(JSException) -> JSValue
) -> ((sending [JSValue]) -> JSValue) {
    { arguments in
        JSPromise { resolver in
            // NOTE: The context is fully transferred to the unstructured task
            // isolation but the compiler can't prove it yet, so we need to
            // use `@unchecked Sendable` to make it compile with the Swift 6 mode.
            struct Context: @unchecked Sendable {
                let resolver: (JSPromise.Result) -> Void
                let arguments: [JSValue]
                let body: (sending [JSValue]) async throws(JSException) -> JSValue
            }
            let context = Context(resolver: resolver, arguments: arguments, body: body)
            Task(priority: priority) {
                do throws(JSException) {
                    let result = try await context.body(context.arguments)
                    context.resolver(.success(result))
                } catch {
                    context.resolver(.failure(error.thrownValue))
                }
            }
        }.jsValue()
    }
}

@available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0, *)
private func makeAsyncClosure(
    executorPreference taskExecutor: (any TaskExecutor)?,
    priority: TaskPriority?,
    _ body: @escaping (sending [JSValue]) async throws(JSException) -> JSValue
) -> ((sending [JSValue]) -> JSValue) {
    { arguments in
        JSPromise { resolver in
            // NOTE: The context is fully transferred to the unstructured task
            // isolation but the compiler can't prove it yet, so we need to
            // use `@unchecked Sendable` to make it compile with the Swift 6 mode.
            struct Context: @unchecked Sendable {
                let resolver: (JSPromise.Result) -> Void
                let arguments: [JSValue]
                let body: (sending [JSValue]) async throws(JSException) -> JSValue
            }
            let context = Context(resolver: resolver, arguments: arguments, body: body)
            let operation: @Sendable () async -> Void = {
                do throws(JSException) {
                    let result = try await context.body(context.arguments)
                    context.resolver(.success(result))
                } catch {
                    context.resolver(.failure(error.thrownValue))
                }
            }
            // The Embedded Swift runtime traps on any executor preference, even `nil`.
            if let taskExecutor {
                Task(executorPreference: taskExecutor, priority: priority, operation: operation)
            } else {
                Task(priority: priority, operation: operation)
            }
        }.jsValue()
    }
}
#endif

// MARK: - `JSClosure` mechanism note
//
// Ownership
//
//   JSClosure ──owns──> [variadic function] ──owns──> [BridgeJS function] ──finalizer frees──> Swift closure
//
// BridgeJS creates a JavaScript function that calls the Swift closure. `variadic` wraps it in one that
// passes its arguments as an array. Both live while Swift holds the `JSClosure` or JavaScript holds the
// function. Once they are garbage collected, the finalizer that BridgeJS registered frees the Swift
// closure. The Swift closure must therefore never own the `JSClosure`: that would keep the functions
// reachable forever, and the finalizer would never run.
//
// A `JSOneshotClosure` works the same way, and also frees its body when it is called.
//
// With `JAVASCRIPTKIT_WITHOUT_WEAKREFS` nothing relies on the finalizer. Closures are freed only by
// `release()` or by calling a `JSOneshotClosure`.

/// [WeakRefs](https://github.com/tc39/proposal-weakrefs) are already Stage 4,
/// but was added recently enough that older browser versions don’t support it.
/// Build with `-Xswiftc -DJAVASCRIPTKIT_WITHOUT_WEAKREFS` to disable the relevant behavior.
#if JAVASCRIPTKIT_WITHOUT_WEAKREFS

// MARK: - Legacy Closure Types

extension JSClosure {
    public func release() {
        #if _runtime(_multithreaded)
        guard jsObject.ownerTid == swjs_get_worker_thread_id_cached() else { return }
        #endif
        body.release()
    }
}

#else

extension JSClosure {

    @available(*, deprecated, message: "JSClosure.release() is no longer necessary")
    public func release() {}

}
#endif
