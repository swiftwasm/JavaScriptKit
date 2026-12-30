/// BridgeJS Intrinsics
///
/// This file contains low-level intrinsic functions that are used by code generated
/// by the BridgeJS system.

import _CJavaScriptKit
import _Concurrency

#if !arch(wasm32)
@usableFromInline func _onlyAvailableOnWasm() -> Never {
    fatalError("Only available on WebAssembly")
}
#endif

// MARK: Exception Handling

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_throw")
private func _swift_js_throw_extern(_ id: Int32)
#else
private func _swift_js_throw_extern(_ id: Int32) {
    _onlyAvailableOnWasm()
}
#endif

/// Throws a JavaScript exception from Swift code.
///
/// This function is called by the BridgeJS code generator when a Swift function throws
/// an error. The exception object is retained and stored for later retrieval by the
/// JavaScript-side runtime code.
///
/// - Parameter id: The ID of the JavaScript exception object to throw
@_spi(BridgeJS) @inline(never) public func _swift_js_throw(_ id: Int32) {
    _swift_js_throw_extern(id)
}

/// Retrieves and clears any pending JavaScript exception.
///
/// This function checks for any JavaScript exceptions that were thrown during
/// the execution of imported JavaScript functions. If an exception exists, it
/// is retrieved, cleared from the global storage, and returned as a `JSException`.
///
/// - Returns: A `JSException` if an exception was pending, `nil` otherwise
@_spi(BridgeJS) @_transparent public func _swift_js_take_exception() -> JSException? {
    #if arch(wasm32)
    let value = _swift_js_exception_get()
    if _fastPath(value == 0) {
        return nil
    }
    _swift_js_exception_set(0)
    return JSException(_bjs_thrownValue(value))
    #else
    _onlyAvailableOnWasm()
    #endif
}

/// Takes over the reference `id` to a thrown value, which can be of any type.
@usableFromInline @inline(never)
func _bjs_thrownValue(_ id: Int32) -> JSValue {
    try! makeJSValue(JSObject(id: UInt32(bitPattern: id)))
}

/// Traps if a JavaScript function called through a non-throwing signature threw.
///
/// Non-throwing callbacks and protocol members implemented in JavaScript have no way
/// to report an error to Swift. Trapping prevents returning a placeholder value and
/// leaving the exception pending for an unrelated later call.
@_spi(BridgeJS) @_transparent public func _swift_js_trap_on_exception() {
    if let error = _swift_js_take_exception() {
        _swift_js_trap_unhandled_exception(error)
    }
}

@usableFromInline @inline(never)
func _swift_js_trap_unhandled_exception(_ error: JSException) -> Never {
    fatalError("JavaScript exception thrown through a non-throwing signature: \(error.description)")
}

/// Releases a Swift closure from the FinalizationRegistry
///
/// This function is called by the BridgeJS code generator when a Swift closure is released.
/// The closure is released from the FinalizationRegistry so it can be garbage collected to
/// balance the
///
/// - Parameter pointer: The pointer to `_BridgeJSTypedClosureBox` instance
@_expose(wasm, "bjs_release_swift_closure")
public func _bjs_release_swift_closure(_ pointer: UnsafeMutableRawPointer) {
    Unmanaged<AnyObject>.fromOpaque(pointer).release()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_closure_unregister")
private func _swift_js_closure_unregister_extern(_ id: Int32)
#else
private func _swift_js_closure_unregister_extern(_ id: Int32) {
    _onlyAvailableOnWasm()
}
#endif
/// Unregisters a Swift closure from the FinalizationRegistry
///
/// - Parameter id: The JavaScriptObjectRef of the JS closure object created by
///                 the BridgeJS's `make_swift_closure_{signature}` function.
///
/// - Note: This is a best-effort operation.
///         According to the ECMAScript specification, calling
///         `FinalizationRegistry.prototype.unregister` does not guarantee that
///         a finalization callback will be suppressed if the target object has
///         already been garbage-collected and cleanup has been scheduled.
///         This means that the finalization callback should be tolerant of the
///         object being already collected.
///         See: https://tc39.es/ecma262/multipage/managing-memory.html#sec-finalization-registry.prototype.unregister
@inline(never) internal func _swift_js_closure_unregister(_ id: Int32) {
    _swift_js_closure_unregister_extern(id)
}

// MARK: Type lowering/lifting
//
// The following part defines the parameter and return value lowering/lifting
// for a given type. They follow the following pattern:
//
// ```swift
// extension <#TargetType#> {
//     // MARK: ImportTS
//     @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> <#WasmCoreType#> {
//     }
//     @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ ...) -> <#Self#> {
//     }
//     // MARK: ExportSwift
//     @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ ...) -> <#Self#> {
//     }
//     @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> <#WasmCoreType#> {
//     }
//     // MARK: Stack ABI
//     @_spi(BridgeJS) public static func bridgeJSStackPop() -> <#Self#> {
//     }
//     @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
//     }
// }
// ```
//
// where:
// - <#TargetType#>: the higher-level type to be lowered/lifted
// - <#WasmCoreType#>: the corresponding WebAssembly core type or Void
// - `func bridgeJSLowerParameter()`: lower the given higher-level parameter to a WebAssembly core type
// - `func bridgeJSLiftReturn(_ ...) -> <#TargetType#>`: lift the given Wasm core type return value to a higher-level type
// - `func bridgeJSLiftParameter(_ ...) -> <#TargetType#>`: lift the given Wasm core type parameters to a higher-level type
// - `func bridgeJSLowerReturn() -> <#WasmCoreType#>`: lower the given higher-level return value to a Wasm core type
// - `func bridgeJSStackPop() -> <#TargetType#>`: no-arg overload that pops parameters from the param stack internally.
//   Note: Pop order must match Swift's left-to-right argument evaluation order.
// - `func bridgeJSStackPush()`: push the value onto the return stack (used by _BridgedSwiftStackType for array elements)
//
// Optional types (ExportSwift only) additionally define:
// - `func bridgeJSLiftReturnFromSideChannel()`: lift optional from side-channel storage for protocol property getters
//
// See JSGlueGen.swift in BridgeJSLink for JS-side lowering/lifting implementation.

/// A protocol that Swift types that can appear as parameters or return values on
public protocol _BridgedSwiftTypeLoweredIntoSingleWasmCoreType {
    associatedtype WasmCoreType
    // MARK: ImportTS
    consuming func bridgeJSLowerParameter() -> WasmCoreType
    static func bridgeJSLiftReturn(_ value: WasmCoreType) -> Self
    // MARK: ExportSwift
    static func bridgeJSLiftParameter(_ value: WasmCoreType) -> Self
    consuming func bridgeJSLowerReturn() -> WasmCoreType
}

public protocol _BridgedSwiftStackType {
    associatedtype StackLiftResult = Self
    static func bridgeJSStackPop() -> StackLiftResult
    consuming func bridgeJSStackPush()

    // MARK: Specialization points

    /// Specialization point for popping an `Optional<Self>`
    static func bridgeJSStackPopAsOptional() -> StackLiftResult?
    /// Specialization point for pushing an `Optional<Self>`
    static func bridgeJSStackPushAsOptional(_ value: consuming Self?)

    /// Specialization point for popping an `Array<Self>` from the bridge stack
    static func bridgeJSStackPopAsArray() -> [StackLiftResult]
    /// Specialization point for pushing an `Array<Self>` onto the bridge stack
    static func bridgeJSStackPushAsArray(_ value: consuming [Self])
}

extension _BridgedSwiftStackType {
    /// Default implementation for popping an `Optional<Self>` using
    /// a leading discriminator on the stack (0 for nil, 1 for some).
    public static func bridgeJSStackPopAsOptional() -> StackLiftResult? {
        let isSome = _swift_js_pop_i32()
        if isSome == 0 {
            return nil
        }
        return Self.bridgeJSStackPop()
    }

    /// Default implementation for pushing an `Optional<Self>` using
    /// a leading discriminator on the stack (0 for nil, 1 for some).
    public static func bridgeJSStackPushAsOptional(_ value: consuming Self?) {
        switch consume value {
        case .none:
            _swift_js_push_i32(0)
        case .some(let value):
            value.bridgeJSStackPush()
            _swift_js_push_i32(1)
        }
    }

    public static func bridgeJSStackPopAsArray() -> [StackLiftResult] {
        let count = Int(_swift_js_pop_i32())
        var result: [StackLiftResult] = []
        result.reserveCapacity(count)
        for _ in 0..<count {
            result.append(Self.bridgeJSStackPop())
        }
        result.reverse()
        return result
    }

    public static func bridgeJSStackPushAsArray(_ value: consuming [Self]) {
        let count = value.count
        for elem in value {
            elem.bridgeJSStackPush()
        }
        _swift_js_push_i32(Int32(count))
    }
}

/// A type usable as a generic argument of an imported `@JSFunction`.
public protocol BridgedSwiftGenericBridgeable: _BridgedSwiftStackType
where StackLiftResult == Self {
    @_spi(BridgeJS) static var bridgeJSTypeHandle: BridgeJSTypeHandle { get }
}

extension BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static var bridgeJSTypeID: Int32 { bridgeJSTypeHandle.typeID }

    @_spi(BridgeJS) public static func bridgeJSMakeTypeHandle() -> BridgeJSTypeHandle {
        #if hasFeature(Embedded)
        return BridgeJSTypeHandle()
        #else
        return BridgeJSTypeHandle(Self.self)
        #endif
    }
}

/// A per-type identity token for generic bridging.
public final class BridgeJSTypeHandle: Sendable {
    #if hasFeature(Embedded)
    public init() {}
    #else
    public nonisolated(unsafe) let type: any BridgedSwiftGenericBridgeable.Type

    public init(_ type: any BridgedSwiftGenericBridgeable.Type) {
        self.type = type
    }
    #endif

    @_spi(BridgeJS) public var typeID: Int32 {
        #if arch(wasm32)
        return Int32(bitPattern: UInt32(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque())))
        #else
        _onlyAvailableOnWasm()
        #endif
    }
}

/// Types that bridge with the same (isSome, value) ABI as Optional.
/// Used by JSUndefinedOr so all bridge methods delegate to Optional<Wrapped>.
public protocol _BridgedAsOptional {
    associatedtype Wrapped
    var asOptional: Wrapped? { get }
    init(optional: Wrapped?)
}

extension Optional: _BridgedAsOptional {
    public var asOptional: Wrapped? { self }
    public init(optional: Wrapped?) { self = optional }
}

// MARK: - _BridgedSwiftAlias

/// Types that are bridged using a separate JavaScript representation (`@JS(as:)`).
public protocol _BridgedSwiftAlias {
    associatedtype JSRepresentation
    consuming func bridgeToJS() -> JSRepresentation
    static func bridgeFromJS(_ value: consuming JSRepresentation) -> Self
}

extension _BridgedSwiftAlias where JSRepresentation: _BridgedSwiftHeapObject {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> UnsafeMutableRawPointer {
        bridgeToJS().bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ pointer: UnsafeMutableRawPointer) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftReturn(pointer))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ pointer: UnsafeMutableRawPointer) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftParameter(pointer))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> UnsafeMutableRawPointer {
        bridgeToJS().bridgeJSLowerReturn()
    }
    // MARK: Stack ABI
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftAlias, Wrapped.JSRepresentation: _BridgedSwiftHeapObject {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, pointer: UnsafeMutableRawPointer
    ) {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ pointer: UnsafeMutableRawPointer) -> Self {
        Self(optional: Optional<Wrapped.JSRepresentation>.bridgeJSLiftReturn(pointer).map { Wrapped.bridgeFromJS($0) })
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ pointer: UnsafeMutableRawPointer
    ) -> Self {
        Self(
            optional: Optional<Wrapped.JSRepresentation>.bridgeJSLiftParameter(isSome, pointer)
                .map { Wrapped.bridgeFromJS($0) }
        )
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        Self(
            optional: Optional<Wrapped.JSRepresentation>.bridgeJSLiftReturnFromSideChannel()
                .map { Wrapped.bridgeFromJS($0) }
        )
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerReturn()
    }
}

extension _BridgedSwiftAlias where JSRepresentation: _JSBridgedClass {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> Int32 {
        bridgeToJS().bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftReturn(id))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ id: Int32) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftParameter(id))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        bridgeToJS().bridgeJSLowerReturn()
    }
    // MARK: Stack ABI
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }
}

extension _BridgedSwiftAlias where JSRepresentation: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> JSRepresentation.WasmCoreType {
        bridgeToJS().bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: JSRepresentation.WasmCoreType) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftReturn(value))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ value: JSRepresentation.WasmCoreType) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftParameter(value))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> JSRepresentation.WasmCoreType {
        bridgeToJS().bridgeJSLowerReturn()
    }
}

extension _BridgedSwiftAlias
where
    JSRepresentation: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, JSRepresentation: _BridgedSwiftStackType,
    JSRepresentation.StackLiftResult == JSRepresentation
{
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }
}

extension _BridgedAsOptional
where Wrapped: _BridgedSwiftAlias, Wrapped.JSRepresentation: _BridgedSwiftOptionalScalarBridge {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Wrapped.JSRepresentation.WasmCoreType
    ) {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ value: Wrapped.JSRepresentation.WasmCoreType
    ) -> Self {
        Self(
            optional: Optional<Wrapped.JSRepresentation>.bridgeJSLiftParameter(isSome, value)
                .map { Wrapped.bridgeFromJS($0) }
        )
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerReturn()
    }
}

extension _BridgedAsOptional
where Wrapped: _BridgedSwiftAlias, Wrapped.JSRepresentation: _BridgedSwiftOptionalScalarSideChannelBridge {
    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        Self(
            optional: Optional<Wrapped.JSRepresentation>.bridgeJSLiftReturnFromSideChannel()
                .map { Wrapped.bridgeFromJS($0) }
        )
    }
}

extension _BridgedSwiftAlias where JSRepresentation: _BridgedSwiftStruct {
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }

    public init(unsafelyCopying jsObject: JSObject) {
        self = Self.bridgeFromJS(JSRepresentation(unsafelyCopying: jsObject))
    }
    public func toJSObject() -> JSObject {
        return self.bridgeToJS().toJSObject()
    }
}

extension _BridgedSwiftAlias where JSRepresentation: _BridgedSwiftCaseEnum {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> Int32 {
        bridgeToJS().bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: Int32) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftReturn(value))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ value: Int32) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSLiftParameter(value))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        bridgeToJS().bridgeJSLowerReturn()
    }
}

extension _BridgedSwiftAlias where JSRepresentation: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) public static func bridgeJSStackPopPayload(_ caseId: Int32) -> Self {
        bridgeFromJS(JSRepresentation.bridgeJSStackPopPayload(caseId))
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPushPayload() -> Int32 {
        bridgeToJS().bridgeJSStackPushPayload()
    }
}

extension _BridgedSwiftAlias where JSRepresentation == String {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSWithLoweredParameter<T>(_ body: (Int32, Int32, Int32) -> T) -> T {
        bridgeToJS().bridgeJSWithLoweredParameter(body)
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ bytesCount: Int32) -> Self {
        bridgeFromJS(String.bridgeJSLiftReturn(bytesCount))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ bytes: Int32, _ count: Int32) -> Self {
        bridgeFromJS(String.bridgeJSLiftParameter(bytes, count))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        bridgeToJS().bridgeJSLowerReturn()
    }
    // MARK: Stack ABI
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(String.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftAlias, Wrapped.JSRepresentation == String {
    @_spi(BridgeJS) public consuming func bridgeJSWithLoweredParameter<T>(
        _ body: (Int32, Int32, Int32, Int32) -> T
    ) -> T {
        asOptional.map { $0.bridgeToJS() }.bridgeJSWithLoweredParameter(body)
    }
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ bytes: Int32,
        _ count: Int32
    ) -> Self {
        Self(optional: Optional<String>.bridgeJSLiftParameter(isSome, bytes, count).map { Wrapped.bridgeFromJS($0) })
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        Self(optional: Optional<String>.bridgeJSLiftReturnFromSideChannel().map { Wrapped.bridgeFromJS($0) })
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerReturn()
    }
}

extension _BridgedSwiftAlias where JSRepresentation == JSValue {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (kind: Int32, payload1: Int32, payload2: Double) {
        bridgeToJS().bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> Self {
        bridgeFromJS(JSValue.bridgeJSLiftReturn())
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ kind: Int32,
        _ payload1: Int32,
        _ payload2: Double
    ) -> Self {
        bridgeFromJS(JSValue.bridgeJSLiftParameter(kind, payload1, payload2))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        bridgeToJS().bridgeJSLowerReturn()
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeFromJS(JSValue.bridgeJSStackPop())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        bridgeToJS().bridgeJSStackPush()
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftAlias, Wrapped.JSRepresentation == JSValue {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, kind: Int32, payload1: Int32, payload2: Double
    ) {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ kind: Int32,
        _ payload1: Int32,
        _ payload2: Double
    ) -> Self {
        Self(
            optional: Optional<JSValue>.bridgeJSLiftParameter(isSome, kind, payload1, payload2)
                .map { Wrapped.bridgeFromJS($0) }
        )
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        asOptional.map { $0.bridgeToJS() }.bridgeJSLowerReturn()
    }
}

extension Bool: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        self ? 1 : 0
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Bool {
        value == 1
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Bool {
        value == 1
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Bool {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        self ? 1 : 0
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(self ? 1 : 0)
    }
}

extension Int: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        Int32(self)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Int {
        Int(value)
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Int {
        Int(value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Int {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        Int32(self)
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(Int32(self))
    }
}

extension UInt: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        Int32(bitPattern: UInt32(self))
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> UInt {
        UInt(UInt32(bitPattern: value))
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> UInt {
        UInt(UInt32(bitPattern: value))
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> UInt {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        Int32(bitPattern: UInt32(self))
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(Int32(bitPattern: UInt32(self)))
    }
}

extension Int8: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { Int32(self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Int8 {
        Int8(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Int8 {
        Int8(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Int8 { bridgeJSLiftParameter(_swift_js_pop_i32()) }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { Int32(self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() { _swift_js_push_i32(Int32(self)) }
}

extension UInt8: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { Int32(self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> UInt8 {
        UInt8(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> UInt8 {
        UInt8(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> UInt8 { bridgeJSLiftParameter(_swift_js_pop_i32()) }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { Int32(self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() { _swift_js_push_i32(Int32(self)) }
}

extension Int16: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { Int32(self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Int16 {
        Int16(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Int16 {
        Int16(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Int16 { bridgeJSLiftParameter(_swift_js_pop_i32()) }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { Int32(self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() { _swift_js_push_i32(Int32(self)) }
}

extension UInt16: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { Int32(self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> UInt16 {
        UInt16(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> UInt16 {
        UInt16(truncatingIfNeeded: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> UInt16 { bridgeJSLiftParameter(_swift_js_pop_i32()) }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { Int32(self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() { _swift_js_push_i32(Int32(self)) }
}

extension Int32: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { self }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Int32 { value }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Int32 { value }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Int32 {
        _swift_js_pop_i32()
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { self }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(self)
    }
}

extension UInt32: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 { Int32(bitPattern: self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> UInt32 {
        UInt32(bitPattern: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> UInt32 {
        UInt32(bitPattern: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> UInt32 {
        UInt32(bitPattern: _swift_js_pop_i32())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 { Int32(bitPattern: self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(Int32(bitPattern: self))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_i64")
private func _swift_js_push_i64_extern(_ v: Int64)
#else
private func _swift_js_push_i64_extern(_ v: Int64) {
    _onlyAvailableOnWasm()
}
#endif
@_spi(BridgeJS) @inline(never) public func _swift_js_push_i64(_ v: Int64) {
    _swift_js_push_i64_extern(v)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_i64")
private func _swift_js_pop_i64_extern() -> Int64
#else
private func _swift_js_pop_i64_extern() -> Int64 {
    _onlyAvailableOnWasm()
}
#endif
@_spi(BridgeJS) @inline(never) public func _swift_js_pop_i64() -> Int64 {
    return _swift_js_pop_i64_extern()
}

extension Int64: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int64 { self }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int64) -> Int64 { value }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int64) -> Int64 { value }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Int64 {
        Int64(bitPattern: UInt64(bitPattern: _swift_js_pop_i64()))
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int64 { self }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i64(self)
    }
}

extension UInt64: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int64 { Int64(bitPattern: self) }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int64) -> UInt64 {
        UInt64(bitPattern: value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int64) -> UInt64 {
        UInt64(bitPattern: value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> UInt64 {
        UInt64(bitPattern: _swift_js_pop_i64())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int64 { Int64(bitPattern: self) }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i64(Int64(bitPattern: self))
    }
}

extension Float: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Float32 {
        Float32(self)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Float32) -> Float {
        Float(value)
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Float32) -> Float {
        Float(value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Float {
        bridgeJSLiftParameter(_swift_js_pop_f32())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Float32 {
        Float32(self)
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_f32(Float32(self))
    }
}

extension Double: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType, _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Float64 {
        Float64(self)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Float64) -> Double {
        Double(value)
    }
    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Float64) -> Double {
        Double(value)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Double {
        bridgeJSLiftParameter(_swift_js_pop_f64())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Float64 {
        Float64(self)
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_f64(Float64(self))
    }
}

extension String: _BridgedSwiftStackType {
    public typealias StackLiftResult = String

    /// Lends the three wasm32 `String` words to `body` for the duration of a synchronous JS call.
    ///
    /// The 12-byte layout is a Swift stdlib implementation detail. JS interprets small-string
    /// flags in `word2` and, for large strings, UTF-8 at `word1 + 20` (`nativeBias` on 32-bit).
    @inline(__always)
    fileprivate consuming func withBridgeJSRawWords<Result>(_ body: (Int32, Int32, Int32) -> Result) -> Result {
        #if arch(wasm32)
        return withUnsafeBytes(of: self) { bytes in
            precondition(bytes.count == 12, "BridgeJS expects the 12-byte wasm32 String layout")
            let word0 = bytes.load(fromByteOffset: 0, as: Int32.self)
            let word1 = bytes.load(fromByteOffset: 4, as: Int32.self)
            let word2 = bytes.load(fromByteOffset: 8, as: Int32.self)
            return body(word0, word1, word2)
        }
        #else
        _onlyAvailableOnWasm()
        #endif
    }

    // MARK: ImportTS

    @_spi(BridgeJS) public consuming func bridgeJSWithLoweredParameter<T>(_ body: (Int32, Int32, Int32) -> T) -> T {
        withBridgeJSRawWords(body)
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ bytesCount: Int32) -> String {
        #if !arch(wasm32)
        guard #available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *) else { _onlyAvailableOnWasm() }
        #endif
        return String(unsafeUninitializedCapacity: Int(bytesCount)) { b in
            _swift_js_init_memory_with_result(b.baseAddress.unsafelyUnwrapped, Int32(bytesCount))
            return Int(bytesCount)
        }
    }

    // MARK: ExportSwift

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ bytes: Int32, _ count: Int32) -> String {
        #if !arch(wasm32)
        guard #available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *) else { _onlyAvailableOnWasm() }
        #endif
        return String(unsafeUninitializedCapacity: Int(count)) { b in
            _swift_js_init_memory(bytes, b.baseAddress.unsafelyUnwrapped)
            return Int(count)
        }
    }

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> String {
        let bytes = _swift_js_pop_i32()
        let count = _swift_js_pop_i32()
        return bridgeJSLiftParameter(bytes, count)
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        withBridgeJSRawWords { word0, word1, word2 in
            _swift_js_return_string(word0, word1, word2)
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        withBridgeJSRawWords { word0, word1, word2 in
            _swift_js_push_string(word0, word1, word2)
        }
    }
}

extension Bool: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Bool.bridgeJSMakeTypeHandle()
}
extension Int: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Int.bridgeJSMakeTypeHandle()
}
extension Float: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Float.bridgeJSMakeTypeHandle()
}
extension Double: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Double.bridgeJSMakeTypeHandle()
}
extension String: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = String.bridgeJSMakeTypeHandle()
}
extension UInt: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UInt.bridgeJSMakeTypeHandle()
}
extension Int8: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Int8.bridgeJSMakeTypeHandle()
}
extension UInt8: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UInt8.bridgeJSMakeTypeHandle()
}
extension Int16: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Int16.bridgeJSMakeTypeHandle()
}
extension UInt16: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UInt16.bridgeJSMakeTypeHandle()
}
extension Int32: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Int32.bridgeJSMakeTypeHandle()
}
extension UInt32: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UInt32.bridgeJSMakeTypeHandle()
}
extension Int64: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Int64.bridgeJSMakeTypeHandle()
}
extension UInt64: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UInt64.bridgeJSMakeTypeHandle()
}

extension JSObject: _BridgedSwiftStackType {
    // MARK: ImportTS

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        Int32(bitPattern: self.id)
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> JSObject {
        JSObject(id: JavaScriptObjectRef(bitPattern: id))
    }

    // MARK: ExportSwift

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ id: Int32) -> JSObject {
        JSObject(id: JavaScriptObjectRef(bitPattern: id))
    }

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> JSObject {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        // withExtendedLifetime is required here to prevent a use-after-free.
        // In a `consuming func`, Swift ARC may release `self` (and thus release
        // the underlying JS reference) as soon as it extracts `self.id`, which
        // happens *before* `_swift_js_retain` is called. `withExtendedLifetime` forces
        // `self` to stay alive until after `_swift_js_retain` returns.
        return withExtendedLifetime(self) { _swift_js_retain(Int32(bitPattern: self.id)) }
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(bridgeJSLowerReturn())
    }
}

extension JSUniqueRef: _JSUniqueBridgedClass {
    public var jsRef: JSUniqueRef {
        @_transparent _read { yield self }
    }
    public init(unsafelyWrapping jsRef: consuming JSUniqueRef) { self = jsRef }
    public consuming func takeJSRef() -> JSUniqueRef { self }

    // MARK: ImportTS

    /// Lends the reference to JavaScript. `self` keeps owning it.
    @_spi(BridgeJS) @_transparent public borrowing func bridgeJSLowerParameter() -> Int32 {
        Int32(bitPattern: self.id)
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> JSUniqueRef {
        JSUniqueRef(adopting: JavaScriptObjectRef(bitPattern: id))
    }

    // MARK: ExportSwift

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ id: Int32) -> JSUniqueRef {
        JSUniqueRef(adopting: JavaScriptObjectRef(bitPattern: id))
    }

    /// Hands the reference over to JavaScript, which releases it.
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        Int32(bitPattern: unsafeTake())
    }
}

extension _JSUniqueBridgedClass where Self: ~Copyable {
    // MARK: ImportTS

    @_spi(BridgeJS) public borrowing func bridgeJSLowerParameter() -> Int32 {
        jsRef.bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> Self {
        Self(unsafelyWrapping: JSUniqueRef.bridgeJSLiftReturn(id))
    }

    // MARK: ExportSwift

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ id: Int32) -> Self {
        Self(unsafelyWrapping: JSUniqueRef.bridgeJSLiftParameter(id))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        takeJSRef().bridgeJSLowerReturn()
    }
}

extension Optional where Wrapped: _JSUniqueBridgedClass & ~Copyable {
    // Same ABI as `Optional<JSObject>`: parameters are passed directly and returns go through the bridge stack.

    // MARK: ImportTS

    @_spi(BridgeJS) public borrowing func bridgeJSLowerParameter() -> (isSome: Int32, value: Int32) {
        switch self {
        case .none:
            return (isSome: 0, value: 0)
        case .some(let ref):
            return (isSome: 1, value: ref.bridgeJSLowerParameter())
        }
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> Wrapped? {
        let isSome = _swift_js_pop_i32()
        if isSome == 0 {
            return nil
        }
        return Wrapped.bridgeJSLiftReturn(_swift_js_pop_i32())
    }

    // MARK: ExportSwift

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ id: Int32) -> Wrapped? {
        if isSome == 0 {
            return nil
        }
        return Wrapped.bridgeJSLiftParameter(id)
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        switch consume self {
        case .none:
            _swift_js_push_i32(0)
        case .some(let ref):
            _swift_js_push_i32(ref.bridgeJSLowerReturn())
            _swift_js_push_i32(1)
        }
    }
}

/// How a `JSValue` is represented in memory and in Wasm parameters.
///
/// `JSValueKind` in `JSGlueGen.swift` and the `swift_js_{push,pop}_jsvalues` glue mirror it.
struct _BridgeJSRawValue {
    enum Kind: Int32 {
        case boolean = 0
        case string = 1
        case number = 2
        case object = 3
        case null = 4
        case undefined = 5
        case symbol = 7
        case bigInt = 8
    }

    var kind: Int32
    /// The Boolean, or a reference to a string, object, symbol or BigInt.
    var payload1: Int32
    var payload2: Double

    init(kind: Int32, payload1: Int32, payload2: Double) {
        self.kind = kind
        self.payload1 = payload1
        self.payload2 = payload2
    }

    init(_ kind: Kind, _ payload1: Int32 = 0, _ payload2: Double = 0) {
        self.init(kind: kind.rawValue, payload1: payload1, payload2: payload2)
    }

    init(_ kind: Kind, borrowing object: JSObject) {
        self.init(kind, Int32(bitPattern: object.id))
    }

    /// The value, which takes over the reference.
    func take() -> JSValue {
        let reference = JavaScriptObjectRef(bitPattern: payload1)
        switch Kind(rawValue: kind) {
        case .boolean: return .boolean(payload1 != 0)
        case .number: return .number(payload2)
        case .null: return .null
        case .undefined: return .undefined
        case .string: return .string(JSString(jsRef: reference))
        case .object: return .object(JSObject(id: reference))
        case .symbol: return .symbol(JSSymbol(id: reference))
        case .bigInt: return .bigInt(JSBigInt(id: reference))
        case nil: fatalError("Invalid JSValue kind: \(kind)")
        }
    }
}

extension JSValue: _BridgedSwiftStackType {
    public typealias StackLiftResult = JSValue

    /// The representation of this value, which must stay alive while the reference is used.
    private var borrowed: _BridgeJSRawValue {
        switch storage {
        case .boolean(let value): return .init(.boolean, value ? 1 : 0)
        case .number(let value): return .init(.number, 0, value)
        case .null: return .init(.null)
        case .undefined: return .init(.undefined)
        case .string(let value): return .init(.string, borrowing: value.guts.jsObject)
        case .object(let value): return .init(.object, borrowing: value)
        case .symbol(let value): return .init(.symbol, borrowing: value.jsObject)
        case .bigInt(let value): return .init(.bigInt, borrowing: value.jsObject)
        }
    }

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> JSValue {
        // One call moves all three parts through memory. Popping them separately takes three.
        var raw = _BridgeJSRawValue(.undefined)
        withUnsafeMutablePointer(to: &raw) { _swift_js_pop_jsvalues($0, 1) }
        return raw.take()
    }

    @_spi(BridgeJS) public static func bridgeJSStackPopAsArray() -> [JSValue] {
        let count = Int(_swift_js_pop_i32())
        guard count > 0 else { return [] }
        return withUnsafeTemporaryAllocation(of: _BridgeJSRawValue.self, capacity: count) { buffer in
            let base = buffer.baseAddress.unsafelyUnwrapped
            _swift_js_pop_jsvalues(base, Int32(count))
            var values: [JSValue] = []
            values.reserveCapacity(count)
            for i in 0..<count {
                values.append(base[i].take())
            }
            return values
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        withExtendedLifetime(self) { value in
            let raw = value.borrowed
            _swift_js_push_jsvalue(raw.kind, raw.payload1, raw.payload2)
        }
    }

    @_spi(BridgeJS) public static func bridgeJSStackPushAsArray(_ value: consuming [JSValue]) {
        guard !value.isEmpty else {
            _swift_js_push_i32(0)
            return
        }
        // JavaScript reads the values during the call, so the references are only lent.
        withExtendedLifetime(value) { value in
            withUnsafeTemporaryAllocation(of: _BridgeJSRawValue.self, capacity: value.count) { buffer in
                let base = buffer.baseAddress.unsafelyUnwrapped
                for i in 0..<value.count {
                    base.advanced(by: i).initialize(to: value[i].borrowed)
                }
                _swift_js_push_jsvalues(base, Int32(value.count))
            }
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (kind: Int32, payload1: Int32, payload2: Double) {
        let raw = borrowed
        return (raw.kind, raw.payload1, raw.payload2)
    }

    /// Takes ownership of the payload reference that JavaScript retained when it lowered the value.
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ kind: Int32,
        _ payload1: Int32,
        _ payload2: Double
    ) -> JSValue {
        _BridgeJSRawValue(kind: kind, payload1: payload1, payload2: payload2).take()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> JSValue {
        var payload: Double = 0
        return withUnsafeMutableBytes(of: &payload) { bytes in
            let base = bytes.baseAddress.unsafelyUnwrapped
            let kind = _swift_js_take_jsvalue(base)
            return _BridgeJSRawValue(
                kind: kind,
                payload1: base.load(as: Int32.self),
                payload2: base.load(as: Double.self)
            ).take()
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        bridgeJSStackPush()
    }
}

extension JSValue: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = JSValue.bridgeJSMakeTypeHandle()
}

// Keep this order in sync with BridgeType.genericBridgeablePrimitives.
#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_core_register_type_handles")
private func _bjs_core_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_core_register_type_handles")
public func _bjs_core_register_type_handles() {
    // BEGIN bjs_core_type_handles
    let typeIds: [Int32] = [
        Bool.bridgeJSTypeID,
        Int.bridgeJSTypeID,
        Int8.bridgeJSTypeID,
        UInt8.bridgeJSTypeID,
        Int16.bridgeJSTypeID,
        UInt16.bridgeJSTypeID,
        Int32.bridgeJSTypeID,
        UInt32.bridgeJSTypeID,
        UInt.bridgeJSTypeID,
        Int64.bridgeJSTypeID,
        UInt64.bridgeJSTypeID,
        Float.bridgeJSTypeID,
        Double.bridgeJSTypeID,
        String.bridgeJSTypeID,
        JSValue.bridgeJSTypeID,
    ]
    // END bjs_core_type_handles
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_core_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif

/// A protocol that Swift heap objects exposed to JavaScript via `@JS class` must conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftHeapObject: AnyObject, _BridgedSwiftStackType {}

/// Define the lowering/lifting for `_BridgedSwiftHeapObject`
extension _BridgedSwiftHeapObject {

    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public func bridgeJSLowerParameter() -> UnsafeMutableRawPointer {
        // Transfer ownership to JS for imported SwiftHeapObject parameters.
        // JS side must eventually release (via release() or FinalizationRegistry).
        return Unmanaged.passRetained(self).toOpaque()
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ pointer: UnsafeMutableRawPointer) -> Self {
        // For protocol returns, take an unretained value since JS manages the lifetime
        return Unmanaged<Self>.fromOpaque(pointer).takeUnretainedValue()
    }

    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ pointer: UnsafeMutableRawPointer) -> Self {
        Unmanaged<Self>.fromOpaque(pointer).takeUnretainedValue()
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> UnsafeMutableRawPointer {
        // Perform a manual retain on the object, which will be balanced by a release called via FinalizationRegistry
        return Unmanaged.passRetained(self).toOpaque()
    }

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeJSLiftParameter(_swift_js_pop_pointer())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_pointer(Unmanaged.passRetained(self).toOpaque())
    }
}
// MARK: Closure Box Protocol

/// A protocol that Swift closure box types must conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
@_spi(BridgeJS) public protocol _BridgedSwiftClosureBox: AnyObject {}

extension _JSBridgedClass {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> Int32 { jsObject.bridgeJSLowerParameter() }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> Self {
        Self(unsafelyWrapping: JSObject.bridgeJSLiftReturn(id))
    }

    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ id: Int32) -> Self {
        Self(unsafelyWrapping: JSObject.bridgeJSLiftParameter(id))
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 { jsObject.bridgeJSLowerReturn() }

    public static func bridgeJSStackPop() -> Self {
        Self(unsafelyWrapping: JSObject.bridgeJSStackPop())
    }
    public consuming func bridgeJSStackPush() {
        jsObject.bridgeJSStackPush()
    }
}

/// A protocol that Swift protocol wrappers exposed from JavaScript must conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftProtocolWrapper: _BridgedSwiftStackType, _BridgedSwiftProtocolExportable {
    var jsObject: JSObject { get }
    static func bridgeJSLiftParameter(_ value: Int32) -> Self
}

extension _BridgedSwiftProtocolWrapper {
    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter() -> Self {
        bridgeJSStackPop()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: Int32) -> Self {
        bridgeJSLiftParameter(value)
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Int32 {
        jsObject.bridgeJSLowerReturn()
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> Int32 {
        jsObject.bridgeJSLowerParameter()
    }

    // MARK: Stack ABI
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(jsObject.bridgeJSLowerReturn())
    }
}

/// A protocol that allows any BridgeJS-exported type to be lowered to a JSObject ID
/// for protocol existential bridging in the Swift-to-JS direction.
///
/// Both `_BridgedSwiftProtocolWrapper` (JS-originated protocol objects) and `@JS class`
/// types conform to this, enabling runtime dispatch when a protocol existential is returned.
public protocol _BridgedSwiftProtocolExportable {
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32
}

extension _BridgedSwiftProtocolExportable where Self: _BridgedSwiftProtocolWrapper {
    @_spi(BridgeJS) public consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        jsObject.bridgeJSLowerReturn()
    }
}

#if !hasFeature(Embedded)
/// Checks that a protocol value can be lowered to JavaScript.
@_spi(BridgeJS) public func _bridgeJSUnwrapProtocolExportable(
    _ value: Any,
    _ protocolName: StaticString
) -> any _BridgedSwiftProtocolExportable {
    guard let exportable = value as? any _BridgedSwiftProtocolExportable else {
        fatalError(
            "BridgeJS: cannot bridge a value of type '\(type(of: value))' to JavaScript as "
                + "'any \(protocolName)': the concrete type is not exported with @JS. Only '@JS class' "
                + "types and JavaScript-provided implementations can cross the bridge as protocol values."
        )
    }
    return exportable
}
#endif

/// A protocol that Swift enum types that do not have a payload can conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftEnumNoPayload {}

/// A protocol for raw value enums that enables automatic stack operations.
///
/// Conforming to this protocol provides default implementations of `_BridgedSwiftStackType`
/// methods by delegating to the raw value's stack operations. The raw value type must itself
/// conform to `_BridgedSwiftStackType`.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftRawValueEnum: _BridgedSwiftStackType, RawRepresentable
where RawValue: _BridgedSwiftStackType, RawValue.StackLiftResult == RawValue {}

extension _BridgedSwiftRawValueEnum {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        Self(rawValue: RawValue.bridgeJSStackPop())!
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        rawValue.bridgeJSStackPush()
    }
}

/// A protocol that Swift case enum types (enums without raw values or associated values) conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftCaseEnum: _BridgedSwiftStackType {
    // MARK: ImportTS
    @_spi(BridgeJS) consuming func bridgeJSLowerParameter() -> Int32
    @_spi(BridgeJS) static func bridgeJSLiftReturn(_ value: Int32) -> Self

    // MARK: ExportSwift
    @_spi(BridgeJS) static func bridgeJSLiftParameter(_ value: Int32) -> Self
    @_spi(BridgeJS) consuming func bridgeJSLowerReturn() -> Int32
}

extension _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeJSLiftParameter(_swift_js_pop_i32())
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(bridgeJSLowerReturn())
    }
}

/// A protocol that Swift associated value enum types conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftAssociatedValueEnum: _BridgedSwiftTypeLoweredIntoVoidType, _BridgedSwiftStackType
where StackLiftResult == Self {
    /// Pops the payload of the associated value enum from the stack.
    ///
    /// - Parameter caseId: The enum case ID.
    /// - Returns: The associated value enum with its payload popped from the stack.
    @_spi(BridgeJS) static func bridgeJSStackPopPayload(_ caseId: Int32) -> Self

    /// Pushes the payload of the associated value enum onto the stack.
    ///
    /// - Returns: The enum case ID.
    @_spi(BridgeJS) consuming func bridgeJSStackPushPayload() -> Int32
}

extension _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeJSStackPopPayload(_swift_js_pop_i32())
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_i32(bridgeJSStackPushPayload())
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ caseId: Int32) -> Self {
        return bridgeJSStackPopPayload(caseId)
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        bridgeJSStackPush()
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSStackPushPayload()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ caseId: Int32) -> Self {
        return bridgeJSStackPopPayload(caseId)
    }
}

/// A protocol that Swift struct types conform to.
///
/// The conformance is automatically synthesized by the BridgeJS code generator.
public protocol _BridgedSwiftStruct: _BridgedSwiftTypeLoweredIntoVoidType, _BridgedSwiftStackType
where StackLiftResult == Self {
    // MARK: ExportSwift
    @_spi(BridgeJS) static func bridgeJSStackPop() -> Self
    @_spi(BridgeJS) consuming func bridgeJSStackPush() -> Void

    /// Initializes a Swift struct by copying the fields from a bridged JS object.
    init(unsafelyCopying jsObject: JSObject)
    /// Converts the struct into a bridged JS object by copying its fields.
    func toJSObject() -> JSObject
}

extension _BridgedSwiftStruct {
    /// Lower a struct parameter onto the shared stacks for the peer to `lift()`.
    ///
    /// Same convention as arrays/dictionaries. Use ``toJSObject()`` when a real JS object
    /// representation is needed (e.g. `init(unsafelyCopying:)` round-trips).
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() {
        bridgeJSStackPush()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> Self {
        bridgeJSStackPop()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter() -> Self {
        bridgeJSStackPop()
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        bridgeJSStackPush()
    }
}

extension _BridgedSwiftEnumNoPayload where Self: RawRepresentable, RawValue == String {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSWithLoweredParameter<T>(_ body: (Int32, Int32, Int32) -> T) -> T {
        rawValue.bridgeJSWithLoweredParameter(body)
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ id: Int32) -> Self {
        Self(rawValue: .bridgeJSLiftReturn(id))!
    }

    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ bytes: Int32, _ count: Int32) -> Self {
        Self(rawValue: .bridgeJSLiftParameter(bytes, count))!
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void { rawValue.bridgeJSLowerReturn() }
}

extension _BridgedSwiftEnumNoPayload
where Self: RawRepresentable, RawValue: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType {
    // MARK: ImportTS
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> RawValue.WasmCoreType {
        rawValue.bridgeJSLowerParameter()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: RawValue.WasmCoreType) -> Self {
        Self(rawValue: .bridgeJSLiftReturn(value))!
    }

    // MARK: ExportSwift
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ value: RawValue.WasmCoreType) -> Self {
        Self(rawValue: .bridgeJSLiftParameter(value))!
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> RawValue.WasmCoreType {
        rawValue.bridgeJSLowerReturn()
    }
}

// MARK: Wasm externs used by generated enum glue

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_init_memory")
private func _swift_js_init_memory_extern(_ sourceId: Int32, _ ptr: UnsafeMutablePointer<UInt8>)
#else
private func _swift_js_init_memory_extern(_ sourceId: Int32, _ ptr: UnsafeMutablePointer<UInt8>) {
    _onlyAvailableOnWasm()
}
#endif

/// Initializes WebAssembly memory with a Uint8Array referenced by `sourceId` at `ptr`.
/// Note that the ownership of the source Uint8Array id is taken by the callee, so callers
/// must not release the source Uint8Array id by themselves.
///
/// - Parameter sourceId: The object ID of the source Uint8Array.
/// - Parameter ptr: The pointer to the WebAssembly memory to initialize.
@_spi(BridgeJS) @inline(never) public func _swift_js_init_memory(_ sourceId: Int32, _ ptr: UnsafeMutablePointer<UInt8>)
{
    _swift_js_init_memory_extern(sourceId, ptr)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_string")
private func _swift_js_push_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32)
#else
private func _swift_js_push_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_push_string(_ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _swift_js_push_string_extern(word0, word1, word2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_i32")
private func _swift_js_push_i32_extern(_ value: Int32)
#else
private func _swift_js_push_i32_extern(_ value: Int32) {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_push_i32(_ value: Int32) {
    _swift_js_push_i32_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_f32")
private func _swift_js_push_f32_extern(_ value: Float32)
#else
private func _swift_js_push_f32_extern(_ value: Float32) {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_push_f32(_ value: Float32) {
    _swift_js_push_f32_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_f64")
private func _swift_js_push_f64_extern(_ value: Float64)
#else
private func _swift_js_push_f64_extern(_ value: Float64) {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_push_f64(_ value: Float64) {
    _swift_js_push_f64_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_i32")
private func _swift_js_pop_i32_extern() -> Int32
#else
private func _swift_js_pop_i32_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_pop_i32() -> Int32 {
    _swift_js_pop_i32_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_f32")
private func _swift_js_pop_f32_extern() -> Float32
#else
private func _swift_js_pop_f32_extern() -> Float32 {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_pop_f32() -> Float32 {
    _swift_js_pop_f32_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_f64")
private func _swift_js_pop_f64_extern() -> Float64
#else
private func _swift_js_pop_f64_extern() -> Float64 {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_pop_f64() -> Float64 {
    _swift_js_pop_f64_extern()
}

// MARK: Typed array bulk push extern

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_take_jsvalue")
private func _swift_js_take_jsvalue_extern(_ payload: UnsafeMutableRawPointer) -> Int32
#else
private func _swift_js_take_jsvalue_extern(_ payload: UnsafeMutableRawPointer) -> Int32 {
    _onlyAvailableOnWasm()
}
#endif

/// Takes the value the last import returned. Writes its 8-byte payload and returns its kind.
@inline(never) func _swift_js_take_jsvalue(_ payload: UnsafeMutableRawPointer) -> Int32 {
    _swift_js_take_jsvalue_extern(payload)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_jsvalue")
private func _swift_js_push_jsvalue_extern(_ kind: Int32, _ payload1: Int32, _ payload2: Double)
#else
private func _swift_js_push_jsvalue_extern(_ kind: Int32, _ payload1: Int32, _ payload2: Double) {
    _onlyAvailableOnWasm()
}
#endif

/// Pushes one value. JavaScript retains its reference.
@inline(never) func _swift_js_push_jsvalue(_ kind: Int32, _ payload1: Int32, _ payload2: Double) {
    _swift_js_push_jsvalue_extern(kind, payload1, payload2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_jsvalues")
private func _swift_js_push_jsvalues_extern(_ ptr: UnsafePointer<_BridgeJSRawValue>, _ count: Int32)
#else
private func _swift_js_push_jsvalues_extern(_ ptr: UnsafePointer<_BridgeJSRawValue>, _ count: Int32) {
    _onlyAvailableOnWasm()
}
#endif

/// Pushes an array of `count` values, which JavaScript reads from memory during the call.
@inline(never) func _swift_js_push_jsvalues(_ ptr: UnsafePointer<_BridgeJSRawValue>, _ count: Int32) {
    _swift_js_push_jsvalues_extern(ptr, count)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_jsvalues")
private func _swift_js_pop_jsvalues_extern(_ ptr: UnsafeMutablePointer<_BridgeJSRawValue>, _ count: Int32)
#else
private func _swift_js_pop_jsvalues_extern(_ ptr: UnsafeMutablePointer<_BridgeJSRawValue>, _ count: Int32) {
    _onlyAvailableOnWasm()
}
#endif

/// Pops `count` values into memory in the order they were pushed. Swift owns their references.
@inline(never) func _swift_js_pop_jsvalues(_ ptr: UnsafeMutablePointer<_BridgeJSRawValue>, _ count: Int32) {
    _swift_js_pop_jsvalues_extern(ptr, count)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_typed_array")
private func _swift_js_push_typed_array_extern(_ kind: Int32, _ ptr: UnsafeRawPointer, _ count: Int32)
#else
private func _swift_js_push_typed_array_extern(_ kind: Int32, _ ptr: UnsafeRawPointer, _ count: Int32) {
    _onlyAvailableOnWasm()
}
#endif

/// Pushes a typed array onto the JS typed-array stack via bulk copy.
@_spi(BridgeJS) @inline(never) public func _swift_js_push_typed_array(
    _ kind: Int32,
    _ ptr: UnsafeRawPointer,
    _ count: Int32
) {
    _swift_js_push_typed_array_extern(kind, ptr, count)
}

/// Numeric TypedArray kind identifiers (must match the JS `taCtors` table in BridgeJSLink).
public enum _BridgedNumericArrayKind: Int32 {
    case int8 = 0
    case uint8 = 1
    case int16 = 2
    case uint16 = 3
    case int32 = 4
    case uint32 = 5
    case float32 = 6
    case float64 = 7
}

// MARK: - Numeric typed-array bulk push

/// Numeric types that opt into bulk typed-array push.
public protocol _BridgedNumericArray: _BridgedSwiftStackType where StackLiftResult == Self {
    static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { get }
}

extension _BridgedNumericArray {
    @_spi(BridgeJS)
    public static func bridgeJSStackPushAsArray(_ value: consuming [Self]) {
        value.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else {
                _swift_js_push_i32(0)
                return
            }
            _swift_js_push_typed_array(
                Self._bridgedNumericArrayKind.rawValue,
                UnsafeRawPointer(base),
                Int32(buffer.count)
            )
            // -1 discriminator tells JS arrayLift to pop from the typed-array stack
            _swift_js_push_i32(-1)
        }
    }
}

extension Int8: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .int8 }
}
extension UInt8: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .uint8 }
}
extension Int16: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .int16 }
}
extension UInt16: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .uint16 }
}
extension Int32: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .int32 }
}
extension UInt32: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .uint32 }
}
extension Float: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .float32 }
}
extension Double: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind { .float64 }
}
extension Int: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind {
        #if _pointerBitWidth(_32)
        return .int32
        #else
        return .int32
        #endif
    }
}
extension UInt: _BridgedNumericArray {
    public static var _bridgedNumericArrayKind: _BridgedNumericArrayKind {
        #if _pointerBitWidth(_32)
        return .uint32
        #else
        return .uint32
        #endif
    }
}

// MARK: Wasm externs used by type lowering/lifting

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_make_js_string")
private func _swift_js_make_js_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32) -> Int32
#else
/// Creates a JavaScript string from the wasm32 Swift `String` layout words
private func _swift_js_make_js_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32) -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_make_js_string(_ word0: Int32, _ word1: Int32, _ word2: Int32) -> Int32 {
    _swift_js_make_js_string_extern(word0, word1, word2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_init_memory_with_result")
private func _swift_js_init_memory_with_result_extern(_ ptr: UnsafePointer<UInt8>?, _ len: Int32)
#else
/// Initializes WebAssembly memory with result data of JavaScript function call
private func _swift_js_init_memory_with_result_extern(_ ptr: UnsafePointer<UInt8>?, _ len: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_init_memory_with_result(_ ptr: UnsafePointer<UInt8>?, _ len: Int32) {
    _swift_js_init_memory_with_result_extern(ptr, len)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_string")
private func _swift_js_return_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32)
#else
/// Write a string to reserved string storage to be returned to JavaScript
private func _swift_js_return_string_extern(_ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_string(_ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _swift_js_return_string_extern(word0, word1, word2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_retain")
private func _swift_js_retain_extern(_ id: Int32) -> Int32
#else
/// Retains a JavaScript object reference to ensure the object id
/// remains valid after the function returns
private func _swift_js_retain_extern(_ id: Int32) -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_retain(_ id: Int32) -> Int32 {
    _swift_js_retain_extern(id)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_bool")
private func _swift_js_return_optional_bool_extern(_ isSome: Int32, _ value: Int32)
#else
/// Sets the optional bool for return value storage
private func _swift_js_return_optional_bool_extern(_ isSome: Int32, _ value: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_bool(_ isSome: Int32, _ value: Int32) {
    _swift_js_return_optional_bool_extern(isSome, value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_int_presence")
private func _swift_js_get_optional_int_presence_extern() -> Int32
#else
private func _swift_js_get_optional_int_presence_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_int_presence() -> Int32 {
    _swift_js_get_optional_int_presence_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_int_value")
private func _swift_js_get_optional_int_value_extern() -> Int32
#else
private func _swift_js_get_optional_int_value_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_int_value() -> Int32 {
    _swift_js_get_optional_int_value_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_int")
private func _swift_js_return_optional_int_extern(_ isSome: Int32, _ value: Int32)
#else
/// Sets the optional int for return value storage
private func _swift_js_return_optional_int_extern(_ isSome: Int32, _ value: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_int(_ isSome: Int32, _ value: Int32) {
    _swift_js_return_optional_int_extern(isSome, value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_string")
private func _swift_js_get_optional_string_extern() -> Int32
#else
private func _swift_js_get_optional_string_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_string() -> Int32 {
    _swift_js_get_optional_string_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_string")
private func _swift_js_return_optional_string_extern(_ isSome: Int32, _ word0: Int32, _ word1: Int32, _ word2: Int32)
#else
/// Write an optional string to reserved string storage to be returned to JavaScript
private func _swift_js_return_optional_string_extern(_ isSome: Int32, _ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_string(_ isSome: Int32, _ word0: Int32, _ word1: Int32, _ word2: Int32) {
    _swift_js_return_optional_string_extern(isSome, word0, word1, word2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_object")
private func _swift_js_return_optional_object_extern(_ isSome: Int32, _ objectId: Int32)
#else
/// Write an optional JSObject to reserved storage to be returned to JavaScript
private func _swift_js_return_optional_object_extern(_ isSome: Int32, _ objectId: Int32) {
    _onlyAvailableOnWasm()
}
#endif
@_spi(BridgeJS) @inline(never) public func _swift_js_return_optional_object(_ isSome: Int32, _ objectId: Int32) {
    _swift_js_return_optional_object_extern(isSome, objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_heap_object_pointer")
private func _swift_js_get_optional_heap_object_pointer_extern() -> UnsafeMutableRawPointer
#else
private func _swift_js_get_optional_heap_object_pointer_extern() -> UnsafeMutableRawPointer {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_heap_object_pointer() -> UnsafeMutableRawPointer {
    _swift_js_get_optional_heap_object_pointer_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_heap_object")
private func _swift_js_return_optional_heap_object_extern(_ isSome: Int32, _ pointer: UnsafeMutableRawPointer?)
#else
/// Write an optional Swift heap object to reserved storage to be returned to JavaScript
private func _swift_js_return_optional_heap_object_extern(_ isSome: Int32, _ pointer: UnsafeMutableRawPointer?) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_heap_object(_ isSome: Int32, _ pointer: UnsafeMutableRawPointer?) {
    _swift_js_return_optional_heap_object_extern(isSome, pointer)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_float_presence")
private func _swift_js_get_optional_float_presence_extern() -> Int32
#else
private func _swift_js_get_optional_float_presence_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_float_presence() -> Int32 {
    _swift_js_get_optional_float_presence_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_float_value")
private func _swift_js_get_optional_float_value_extern() -> Float32
#else
private func _swift_js_get_optional_float_value_extern() -> Float32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_float_value() -> Float32 {
    _swift_js_get_optional_float_value_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_float")
private func _swift_js_return_optional_float_extern(_ isSome: Int32, _ value: Float32)
#else
/// Sets the optional float for return value storage
private func _swift_js_return_optional_float_extern(_ isSome: Int32, _ value: Float32) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_float(_ isSome: Int32, _ value: Float32) {
    _swift_js_return_optional_float_extern(isSome, value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_double_presence")
private func _swift_js_get_optional_double_presence_extern() -> Int32
#else
private func _swift_js_get_optional_double_presence_extern() -> Int32 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_double_presence() -> Int32 {
    _swift_js_get_optional_double_presence_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_get_optional_double_value")
private func _swift_js_get_optional_double_value_extern() -> Float64
#else
private func _swift_js_get_optional_double_value_extern() -> Float64 {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_get_optional_double_value() -> Float64 {
    _swift_js_get_optional_double_value_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_return_optional_double")
private func _swift_js_return_optional_double_extern(_ isSome: Int32, _ value: Float64)
#else
/// Sets the optional double for return value storage
private func _swift_js_return_optional_double_extern(_ isSome: Int32, _ value: Float64) {
    _onlyAvailableOnWasm()
}
#endif
@inline(never) func _swift_js_return_optional_double(_ isSome: Int32, _ value: Float64) {
    _swift_js_return_optional_double_extern(isSome, value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_push_pointer")
private func _swift_js_push_pointer_extern(_ pointer: UnsafeMutableRawPointer)
#else
private func _swift_js_push_pointer_extern(_ pointer: UnsafeMutableRawPointer) {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_push_pointer(_ pointer: UnsafeMutableRawPointer) {
    _swift_js_push_pointer_extern(pointer)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_pop_pointer")
private func _swift_js_pop_pointer_extern() -> UnsafeMutableRawPointer
#else
private func _swift_js_pop_pointer_extern() -> UnsafeMutableRawPointer {
    _onlyAvailableOnWasm()
}
#endif

@_spi(BridgeJS) @inline(never) public func _swift_js_pop_pointer() -> UnsafeMutableRawPointer {
    _swift_js_pop_pointer_extern()
}

// MARK: - Span and MutableSpan

extension Span where Element: TypedArrayElement {
    // MARK: ImportTS

    @_spi(BridgeJS) public func bridgeJSWithLoweredParameter<T>(_ body: (Int32, Int32) -> T) -> T {
        withUnsafeBufferPointer { body(Int32(truncatingIfNeeded: Int(bitPattern: $0.baseAddress)), Int32($0.count)) }
    }
}

extension MutableSpan where Element: TypedArrayElement {
    // MARK: ImportTS

    @_spi(BridgeJS) public mutating func bridgeJSWithLoweredParameter<T>(_ body: (Int32, Int32) -> T) -> T {
        withUnsafeMutableBufferPointer {
            body(Int32(truncatingIfNeeded: Int(bitPattern: $0.baseAddress)), Int32($0.count))
        }
    }
}

// MARK: - UnsafePointer family

public protocol _BridgedSwiftUnsafePointerLike: _BridgedSwiftStackType {
    @_spi(BridgeJS) func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer
    @_spi(BridgeJS) static func bridgeJSFromUnsafeMutableRawPointer(_ pointer: UnsafeMutableRawPointer) -> Self
}

extension _BridgedSwiftUnsafePointerLike {
    // MARK: ImportTS
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> UnsafeMutableRawPointer {
        bridgeJSToUnsafeMutableRawPointer()
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ pointer: UnsafeMutableRawPointer) -> Self {
        bridgeJSFromUnsafeMutableRawPointer(pointer)
    }

    // MARK: ExportSwift
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ pointer: UnsafeMutableRawPointer) -> Self {
        bridgeJSFromUnsafeMutableRawPointer(pointer)
    }
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        bridgeJSLiftParameter(_swift_js_pop_pointer())
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> UnsafeMutableRawPointer {
        bridgeJSToUnsafeMutableRawPointer()
    }
    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        _swift_js_push_pointer(bridgeJSToUnsafeMutableRawPointer())
    }
}

extension UnsafeMutableRawPointer: _BridgedSwiftUnsafePointerLike {
    @_spi(BridgeJS) @_transparent public func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer { self }
    @_spi(BridgeJS) @_transparent public static func bridgeJSFromUnsafeMutableRawPointer(
        _ pointer: UnsafeMutableRawPointer
    ) -> UnsafeMutableRawPointer {
        pointer
    }
}

extension UnsafeRawPointer: _BridgedSwiftUnsafePointerLike {
    @_spi(BridgeJS) @_transparent public func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer {
        UnsafeMutableRawPointer(mutating: self)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSFromUnsafeMutableRawPointer(
        _ pointer: UnsafeMutableRawPointer
    ) -> UnsafeRawPointer {
        UnsafeRawPointer(pointer)
    }
}

extension OpaquePointer: _BridgedSwiftUnsafePointerLike {
    @_spi(BridgeJS) @_transparent public func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer {
        UnsafeMutableRawPointer(mutating: UnsafeRawPointer(self))
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSFromUnsafeMutableRawPointer(
        _ pointer: UnsafeMutableRawPointer
    ) -> OpaquePointer {
        OpaquePointer(UnsafeRawPointer(pointer))
    }
}

extension UnsafePointer: _BridgedSwiftUnsafePointerLike {
    @_spi(BridgeJS) @_transparent public func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer {
        UnsafeMutableRawPointer(mutating: UnsafeRawPointer(self))
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSFromUnsafeMutableRawPointer(
        _ pointer: UnsafeMutableRawPointer
    ) -> UnsafePointer<Pointee> {
        UnsafeRawPointer(pointer).assumingMemoryBound(to: Pointee.self)
    }
}

extension UnsafeMutablePointer: _BridgedSwiftUnsafePointerLike {
    @_spi(BridgeJS) @_transparent public func bridgeJSToUnsafeMutableRawPointer() -> UnsafeMutableRawPointer {
        UnsafeMutableRawPointer(self)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSFromUnsafeMutableRawPointer(
        _ pointer: UnsafeMutableRawPointer
    ) -> UnsafeMutablePointer<Pointee> {
        pointer.assumingMemoryBound(to: Pointee.self)
    }
}

extension Optional {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter<Signature>() -> (
        isSome: Int32, value: Int32
    ) where Wrapped == JSTypedClosure<Signature> {
        switch consume self {
        case .none:
            return (isSome: 0, value: 0)
        case .some(let wrapped):
            return (isSome: 1, value: wrapped.bridgeJSLowerParameter())
        }
    }
}

extension Optional {
    @usableFromInline @_transparent func _bridgeJSLowerParameter<Payload>(
        noneValue: Payload,
        lowerWrapped: (Wrapped) -> Payload
    ) -> (isSome: Int32, value: Payload) {
        switch self {
        case .none:
            return (isSome: 0, value: noneValue)
        case .some(let wrapped):
            return (isSome: 1, value: lowerWrapped(wrapped))
        }
    }

    @usableFromInline @_transparent static func _bridgeJSLiftParameter<Payload>(
        _ isSome: Int32,
        _ payload: Payload,
        liftWrapped: (Payload) -> Wrapped
    ) -> Wrapped? {
        if isSome == 0 {
            return nil
        }
        return liftWrapped(payload)
    }

    @usableFromInline @_transparent func _bridgeJSLowerReturn<Payload>(
        noneValue: Payload,
        lowerWrapped: (Wrapped) -> Payload,
        write: (Int32, Payload) -> Void
    ) {
        switch self {
        case .none:
            write(0, noneValue)
        case .some(let wrapped):
            write(1, lowerWrapped(wrapped))
        }
    }
}

public protocol _BridgedSwiftOptionalScalarBridge: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType,
    _BridgedSwiftStackType
where StackLiftResult == Self {
    @_spi(BridgeJS) static func bridgeJSPopOptionalScalarPayload() -> WasmCoreType
    @_spi(BridgeJS) static var bridgeJSOptionalScalarNonePayload: WasmCoreType { get }
    @_spi(BridgeJS) static func bridgeJSWriteOptionalReturn(_ isSome: Int32, _ value: WasmCoreType)
}

public protocol _BridgedSwiftOptionalScalarSideChannelBridge: _BridgedSwiftOptionalScalarBridge {
    @_spi(BridgeJS) static func bridgeJSReadOptionalSideChannelPresence() -> Int32
    @_spi(BridgeJS) static func bridgeJSReadOptionalSideChannelPayload() -> WasmCoreType
}

private protocol _BridgedSwiftOptionalInt32SideChannelBridge: _BridgedSwiftOptionalScalarSideChannelBridge
where WasmCoreType == Int32 {}

extension _BridgedSwiftOptionalInt32SideChannelBridge {
    @_spi(BridgeJS) public static func bridgeJSPopOptionalScalarPayload() -> Int32 { _swift_js_pop_i32() }
    @_spi(BridgeJS) public static var bridgeJSOptionalScalarNonePayload: Int32 { 0 }
    @_spi(BridgeJS) public static func bridgeJSWriteOptionalReturn(_ isSome: Int32, _ value: Int32) {
        _swift_js_return_optional_int(isSome, value)
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPresence() -> Int32 {
        _swift_js_get_optional_int_presence()
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPayload() -> Int32 {
        _swift_js_get_optional_int_value()
    }
}

extension Bool: _BridgedSwiftOptionalScalarBridge {
    @_spi(BridgeJS) public static func bridgeJSPopOptionalScalarPayload() -> Int32 { _swift_js_pop_i32() }
    @_spi(BridgeJS) public static var bridgeJSOptionalScalarNonePayload: Int32 { 0 }
    @_spi(BridgeJS) public static func bridgeJSWriteOptionalReturn(_ isSome: Int32, _ value: Int32) {
        _swift_js_return_optional_bool(isSome, value)
    }
}

extension Int: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension UInt: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension Int8: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension UInt8: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension Int16: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension UInt16: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension Int32: _BridgedSwiftOptionalInt32SideChannelBridge {}
extension UInt32: _BridgedSwiftOptionalInt32SideChannelBridge {}

extension Float: _BridgedSwiftOptionalScalarSideChannelBridge {
    @_spi(BridgeJS) public static func bridgeJSPopOptionalScalarPayload() -> Float32 { _swift_js_pop_f32() }
    @_spi(BridgeJS) public static var bridgeJSOptionalScalarNonePayload: Float32 { 0.0 }
    @_spi(BridgeJS) public static func bridgeJSWriteOptionalReturn(_ isSome: Int32, _ value: Float32) {
        _swift_js_return_optional_float(isSome, value)
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPresence() -> Int32 {
        _swift_js_get_optional_float_presence()
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPayload() -> Float32 {
        _swift_js_get_optional_float_value()
    }
}

extension Double: _BridgedSwiftOptionalScalarSideChannelBridge {
    @_spi(BridgeJS) public static func bridgeJSPopOptionalScalarPayload() -> Float64 { _swift_js_pop_f64() }
    @_spi(BridgeJS) public static var bridgeJSOptionalScalarNonePayload: Float64 { 0.0 }
    @_spi(BridgeJS) public static func bridgeJSWriteOptionalReturn(_ isSome: Int32, _ value: Float64) {
        _swift_js_return_optional_double(isSome, value)
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPresence() -> Int32 {
        _swift_js_get_optional_double_presence()
    }
    @_spi(BridgeJS) public static func bridgeJSReadOptionalSideChannelPayload() -> Float64 {
        _swift_js_get_optional_double_value()
    }
}

extension _BridgedAsOptional where Wrapped == JSValue {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, kind: Int32, payload1: Int32, payload2: Double
    ) {
        switch asOptional {
        case .none:
            return (isSome: 0, kind: 0, payload1: 0, payload2: 0)
        case .some(let wrapped):
            let lowered = wrapped.bridgeJSLowerParameter()
            return (
                isSome: 1,
                kind: lowered.kind,
                payload1: lowered.payload1,
                payload2: lowered.payload2
            )
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ kind: Int32,
        _ payload1: Int32,
        _ payload2: Double
    ) -> Self {
        if isSome == 0 {
            return Self(optional: nil)
        } else {
            return Self(optional: JSValue.bridgeJSLiftParameter(kind, payload1, payload2))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        asOptional.bridgeJSStackPush()
    }
}

public protocol _BridgedSwiftTypeLoweredIntoVoidType {
    // MARK: ExportSwift
    consuming func bridgeJSLowerReturn() -> Void
}

// MARK: - _BridgedAsOptional (optional bridge implementations)

extension _BridgedAsOptional where Wrapped: _BridgedSwiftStackType, Wrapped.StackLiftResult == Wrapped {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Self {
        Self(optional: Wrapped.bridgeJSStackPopAsOptional())
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter() -> Self {
        Self(optional: Wrapped.bridgeJSStackPopAsOptional())
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> Self {
        Self(optional: Wrapped.bridgeJSStackPopAsOptional())
    }
}

extension _BridgedAsOptional
where Wrapped: _BridgedSwiftStackType, Wrapped.StackLiftResult == Wrapped, Wrapped: _BridgedSwiftTypeLoweredIntoVoidType
{
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }
}

extension Optional: _BridgedSwiftStackType
where Wrapped: _BridgedSwiftStackType, Wrapped.StackLiftResult == Wrapped {
    public typealias StackLiftResult = Wrapped?

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Wrapped? {
        Wrapped.bridgeJSStackPopAsOptional()
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        Wrapped.bridgeJSStackPushAsOptional(self)
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftOptionalScalarBridge {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Wrapped.WasmCoreType
    ) {
        switch asOptional {
        case .none:
            return (isSome: 0, value: Wrapped.bridgeJSOptionalScalarNonePayload)
        case .some(let wrapped):
            return (isSome: 1, value: wrapped.bridgeJSLowerParameter())
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ wrappedValue: Wrapped.WasmCoreType
    ) -> Self {
        Self(optional: isSome == 0 ? nil : Wrapped.bridgeJSLiftParameter(wrappedValue))
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        switch asOptional {
        case .none:
            Wrapped.bridgeJSWriteOptionalReturn(0, Wrapped.bridgeJSOptionalScalarNonePayload)
        case .some(let value):
            Wrapped.bridgeJSWriteOptionalReturn(1, value.bridgeJSLowerReturn())
        }
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftOptionalScalarSideChannelBridge {
    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        let isSome = Wrapped.bridgeJSReadOptionalSideChannelPresence()
        if isSome == 0 {
            return Self(optional: nil)
        }
        return Self(optional: Wrapped.bridgeJSLiftReturn(Wrapped.bridgeJSReadOptionalSideChannelPayload()))
    }
}

extension _BridgedAsOptional where Wrapped == Bool {
    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: Int32) -> Self {
        let opt: Bool? =
            switch value {
            case -1: nil
            case 0: false
            case 1: true
            default: nil  // Treat invalid values as null
            }
        return Self(optional: opt)
    }
}

extension _BridgedAsOptional where Wrapped == String {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSWithLoweredParameter<T>(
        _ body: (Int32, Int32, Int32, Int32) -> T
    ) -> T {
        switch asOptional {
        case .none:
            return body(0, 0, 0, 0)
        case .some(let value):
            return value.bridgeJSWithLoweredParameter { word0, word1, word2 in
                return body(1, word0, word1, word2)
            }
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ bytes: Int32,
        _ count: Int32
    ) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                (bytes, count),
                liftWrapped: { String.bridgeJSLiftParameter($0.0, $0.1) }
            )
        )
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        let length = _swift_js_get_optional_string()
        if length < 0 {
            return Self(optional: nil)
        } else {
            return Self(optional: String.bridgeJSLiftReturn(length))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        switch asOptional {
        case .none:
            _swift_js_return_optional_string(0, 0, 0, 0)
        case .some(let value):
            value.withBridgeJSRawWords { word0, word1, word2 in
                _swift_js_return_optional_string(1, word0, word1, word2)
            }
        }
    }
}

extension _BridgedAsOptional where Wrapped == JSObject {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Int32
    ) {
        asOptional._bridgeJSLowerParameter(noneValue: 0, lowerWrapped: { $0.bridgeJSLowerParameter() })
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ objectId: Int32) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                objectId,
                liftWrapped: JSObject.bridgeJSLiftParameter
            )
        )
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }
}

extension _BridgedAsOptional where Wrapped: _JSBridgedClass {
    // `@JSClass` wrappers (`_JSBridgedClass`) bridge an underlying `JSObject`, so an
    // optional wrapper mirrors `Optional<JSObject>`: parameters use the direct
    // (`isSome`, object id) ABI while returns travel through the bridge stack.
    //
    // Stack push/pop is provided by the generic `Wrapped: _BridgedSwiftStackType`
    // extension; only the direct parameter lift/lower and the export return lowering
    // need dedicated implementations here.
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Int32
    ) {
        asOptional._bridgeJSLowerParameter(noneValue: 0, lowerWrapped: { $0.bridgeJSLowerParameter() })
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ objectId: Int32) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                objectId,
                liftWrapped: Wrapped.bridgeJSLiftParameter
            )
        )
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftProtocolWrapper {
    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ objectId: Int32) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                objectId,
                liftWrapped: Wrapped.bridgeJSLiftParameter
            )
        )
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        switch asOptional {
        case .none:
            _swift_js_return_optional_object(0, 0)
        case .some(let wrapper):
            let retainedId: Int32 = wrapper.bridgeJSLowerReturn()
            _swift_js_return_optional_object(1, retainedId)
        }
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftHeapObject {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, pointer: UnsafeMutableRawPointer
    ) {
        switch asOptional {
        case .none:
            return (isSome: 0, pointer: UnsafeMutableRawPointer(bitPattern: 1)!)
        case .some(let value):
            return (isSome: 1, pointer: value.bridgeJSLowerParameter())
        }
    }

    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ pointer: UnsafeMutableRawPointer) -> Self {
        if pointer == UnsafeMutableRawPointer(bitPattern: 0) {
            return Self(optional: nil)
        } else {
            return Self(optional: Wrapped.bridgeJSLiftReturn(pointer))
        }
    }

    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ pointer: UnsafeMutableRawPointer
    ) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                pointer,
                liftWrapped: Wrapped.bridgeJSLiftParameter
            )
        )
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        let pointer = _swift_js_get_optional_heap_object_pointer()
        if pointer == UnsafeMutableRawPointer(bitPattern: 0) {
            return Self(optional: nil)
        } else {
            return Self(optional: Wrapped.bridgeJSLiftReturn(pointer))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        switch asOptional {
        case .none:
            _swift_js_return_optional_heap_object(0, nil)
        case .some(let value):
            let retainedPointer: UnsafeMutableRawPointer = value.bridgeJSLowerReturn()
            _swift_js_return_optional_heap_object(1, retainedPointer)
        }
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (isSome: Int32, value: Int32) {
        asOptional._bridgeJSLowerParameter(noneValue: 0, lowerWrapped: { $0.bridgeJSLowerParameter() })
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ wrappedValue: Int32) -> Self {
        Self(
            optional: Optional<Wrapped>._bridgeJSLiftParameter(
                isSome,
                wrappedValue,
                liftWrapped: Wrapped.bridgeJSLiftParameter
            )
        )
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ value: Int32) -> Self {
        if value == -1 {
            return Self(optional: nil)
        } else {
            return Self(optional: Wrapped.bridgeJSLiftReturn(value))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        asOptional._bridgeJSLowerReturn(
            noneValue: 0,
            lowerWrapped: { $0.bridgeJSLowerReturn() },
            write: _swift_js_return_optional_int
        )
    }
}

extension _BridgedAsOptional
where Wrapped: _BridgedSwiftEnumNoPayload, Wrapped: RawRepresentable, Wrapped.RawValue == String {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSWithLoweredParameter<T>(
        _ body: (Int32, Int32, Int32, Int32) -> T
    ) -> T {
        switch asOptional {
        case .none:
            return body(0, 0, 0, 0)
        case .some(let wrapped):
            return wrapped.bridgeJSWithLoweredParameter { word0, word1, word2 in
                return body(1, word0, word1, word2)
            }
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ bytes: Int32,
        _ count: Int32
    ) -> Self {
        let optionalRawValue = Optional<String>.bridgeJSLiftParameter(isSome, bytes, count)
        return Self(optional: optionalRawValue.flatMap { Wrapped(rawValue: $0) })
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        let length = _swift_js_get_optional_string()
        if length < 0 {
            return Self(optional: nil)
        } else {
            let rawValue = String.bridgeJSLiftReturn(length)
            return Self(optional: Wrapped(rawValue: rawValue))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        let optionalRawValue: String? = asOptional?.rawValue
        optionalRawValue.bridgeJSLowerReturn()
    }
}

extension _BridgedAsOptional
where
    Wrapped: _BridgedSwiftEnumNoPayload, Wrapped: RawRepresentable,
    Wrapped.RawValue: _BridgedSwiftOptionalScalarBridge
{
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Wrapped.RawValue.WasmCoreType
    ) {
        let optionalRawValue: Wrapped.RawValue? = asOptional?.rawValue
        return optionalRawValue.bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(
        _ isSome: Int32,
        _ wrappedValue: Wrapped.RawValue.WasmCoreType
    ) -> Self {
        let optionalRawValue = Optional<Wrapped.RawValue>.bridgeJSLiftParameter(isSome, wrappedValue)
        return Self(optional: optionalRawValue.flatMap { Wrapped(rawValue: $0) })
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        let optionalRawValue: Wrapped.RawValue? = asOptional?.rawValue
        optionalRawValue.bridgeJSLowerReturn()
    }
}

extension _BridgedAsOptional
where
    Wrapped: _BridgedSwiftEnumNoPayload, Wrapped: _BridgedSwiftRawValueEnum, Wrapped: RawRepresentable,
    Wrapped.RawValue: _BridgedSwiftStackType,
    Wrapped.RawValue: _BridgedSwiftTypeLoweredIntoSingleWasmCoreType,
    Wrapped.RawValue.WasmCoreType == Int64
{
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (
        isSome: Int32, value: Int64
    ) {
        switch asOptional {
        case .none:
            return (isSome: 0, value: 0)
        case .some(let wrapped):
            return (isSome: 1, value: wrapped.bridgeJSLowerParameter())
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ wrappedValue: Int64) -> Self {
        if isSome == 0 {
            return Self(optional: nil)
        }
        return Self(optional: Wrapped(rawValue: Wrapped.RawValue.bridgeJSLiftParameter(wrappedValue)))
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() -> Void {
        Wrapped.bridgeJSStackPushAsOptional(asOptional)
    }
}

extension _BridgedAsOptional
where
    Wrapped: _BridgedSwiftEnumNoPayload, Wrapped: RawRepresentable,
    Wrapped.RawValue: _BridgedSwiftOptionalScalarSideChannelBridge
{
    @_spi(BridgeJS) public static func bridgeJSLiftReturnFromSideChannel() -> Self {
        let optionalRawValue = Optional<Wrapped.RawValue>.bridgeJSLiftReturnFromSideChannel()
        return Self(optional: optionalRawValue.flatMap { Wrapped(rawValue: $0) })
    }
}

extension _BridgedAsOptional where Wrapped: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() -> (isSome: Int32, caseId: Int32) {
        switch asOptional {
        case .none:
            return (isSome: 0, caseId: 0)
        case .some(let value):
            return (isSome: 1, caseId: value.bridgeJSLowerParameter())
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter(_ isSome: Int32, _ caseId: Int32) -> Self {
        if isSome == 0 {
            return Self(optional: nil)
        } else {
            return Self(optional: Wrapped.bridgeJSLiftParameter(caseId))
        }
    }

    @_spi(BridgeJS) public static func bridgeJSLiftReturn(_ caseId: Int32) -> Self {
        if caseId == -1 {
            return Self(optional: nil)
        } else {
            return Self(optional: Wrapped.bridgeJSStackPopPayload(caseId))
        }
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        switch asOptional {
        case .none:
            _swift_js_push_i32(-1)
        case .some(let value):
            _swift_js_push_i32(value.bridgeJSStackPushPayload())
        }
    }
}

// MARK: - Array Support

extension Array: _BridgedSwiftTypeLoweredIntoVoidType
where Element: _BridgedSwiftStackType, Element.StackLiftResult == Element {}

extension Array: _BridgedSwiftStackType where Element: _BridgedSwiftStackType, Element.StackLiftResult == Element {
    public typealias StackLiftResult = [Element]

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> [Element] {
        Element.bridgeJSStackPopAsArray()
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        Element.bridgeJSStackPushAsArray(self)
    }

    @_spi(BridgeJS) public static func bridgeJSLiftParameter() -> [Element] {
        bridgeJSStackPop()
    }

    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        self.bridgeJSStackPush()
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() {
        self.bridgeJSStackPush()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> [Element] {
        bridgeJSStackPop()
    }
}

// MARK: - Dictionary Support

extension Dictionary: _BridgedSwiftStackType
where Key == String, Value: _BridgedSwiftStackType, Value.StackLiftResult == Value {
    public typealias StackLiftResult = [String: Value]

    @_spi(BridgeJS) public static func bridgeJSStackPop() -> [String: Value] {
        let count = Int(_swift_js_pop_i32())
        var result: [String: Value] = [:]
        result.reserveCapacity(count)
        for _ in 0..<count {
            let value = Value.bridgeJSStackPop()
            let key = String.bridgeJSStackPop()
            result[key] = value
        }
        return result
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        let count = Int32(self.count)
        for (key, value) in self {
            key.bridgeJSStackPush()
            value.bridgeJSStackPush()
        }
        _swift_js_push_i32(count)
    }
}

extension Dictionary: _BridgedSwiftTypeLoweredIntoVoidType
where Key == String, Value: _BridgedSwiftStackType, Value.StackLiftResult == Value {
    @_spi(BridgeJS) public static func bridgeJSLiftParameter() -> [String: Value] {
        bridgeJSStackPop()
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerReturn() {
        self.bridgeJSStackPush()
    }
    @_spi(BridgeJS) public consuming func bridgeJSLowerParameter() {
        self.bridgeJSStackPush()
    }
    @_spi(BridgeJS) public static func bridgeJSLiftReturn() -> [String: Value] {
        bridgeJSStackPop()
    }
}

// MARK: Async Promise Awaiting

/// Protocol for type-erasing `JSTypedClosure` in `_bjs_awaitPromise`.
///
/// The library cannot name concrete `JSTypedClosure<(Int) -> Void>` etc. because
/// those require per-module generated convenience inits. This protocol provides
/// access to the underlying JS object ref and cleanup.
@_spi(BridgeJS) public protocol _BridgeJSReleasableClosure {
    var jsObject: JSObject { get }
    func release()
}

@_spi(BridgeJS) extension JSTypedClosure: _BridgeJSReleasableClosure {}

/// Awaits a JavaScript Promise using typed resolve/reject `JSTypedClosure` callbacks.
///
/// The closure factories are dependency-injected because this library cannot
/// reference per-module generated `make_swift_closure_*` externs. The generated
/// code passes `{ JSTypedClosure<(sending T) -> Void>.sending($0) }` using the
/// per-module callback factory.
///
/// - Parameters:
///   - makeResolveClosure: A factory that wraps a `(sending T) -> Void` Swift closure
///     into a typed `JSTypedClosure`, creating the corresponding JS function.
///   - makeRejectClosure: A factory that wraps a `(sending JSValue) -> Void` Swift closure
///     into a `JSTypedClosure`, for the rejection path.
///   - body: A closure that receives the resolve and reject JS object refs
///     (as `Int32`) and should pass them to the appropriate JS extern function.
/// - Returns: The resolved value of type `T` from the Promise.
/// - Throws: `JSException` if the Promise rejects.
@_spi(BridgeJS)
public nonisolated(nonsending) func _bjs_awaitPromise<T, R: _BridgeJSReleasableClosure, E: _BridgeJSReleasableClosure>(
    makeResolveClosure: (@escaping (sending T) -> Void) -> R,
    makeRejectClosure: (@escaping (sending JSValue) -> Void) -> E,
    _ body: (_ resolveRef: Int32, _ rejectRef: Int32) -> Void
) async throws(JSException) -> T {
    var resolveClosure: R?
    var rejectClosure: E?
    let result: Result<T, JSException> = await withCheckedContinuation { continuation in
        let resolve = makeResolveClosure { value in
            continuation.resume(returning: .success(value))
        }
        let reject = makeRejectClosure { value in
            continuation.resume(returning: .failure(JSException(value)))
        }
        resolveClosure = resolve
        rejectClosure = reject
        body(
            Int32(bitPattern: resolve.jsObject.id),
            Int32(bitPattern: reject.jsObject.id)
        )
    }
    resolveClosure?.release()
    rejectClosure?.release()
    return try result.get()
}

/// Void-returning overload of `_bjs_awaitPromise`.
///
/// Needed because `(Void) -> Void` is not the same as `() -> Void` in Swift (SE-0110),
/// so the generic overload cannot handle void returns.
@_spi(BridgeJS)
public nonisolated(nonsending) func _bjs_awaitPromise<R: _BridgeJSReleasableClosure, E: _BridgeJSReleasableClosure>(
    makeResolveClosure: (@escaping () -> Void) -> R,
    makeRejectClosure: (@escaping (sending JSValue) -> Void) -> E,
    _ body: (_ resolveRef: Int32, _ rejectRef: Int32) -> Void
) async throws(JSException) {
    var resolveClosure: R?
    var rejectClosure: E?
    let error: JSException? = await withCheckedContinuation { continuation in
        let resolve = makeResolveClosure {
            continuation.resume(returning: nil)
        }
        let reject = makeRejectClosure { value in
            continuation.resume(returning: JSException(value))
        }
        resolveClosure = resolve
        rejectClosure = reject
        body(
            Int32(bitPattern: resolve.jsObject.id),
            Int32(bitPattern: reject.jsObject.id)
        )
    }
    resolveClosure?.release()
    rejectClosure?.release()
    if let error {
        throw error
    }
}

/// Holds a noncopyable value so that it can go through places that only take copyable ones,
/// such as continuations and the captures of escaping closures.
@_spi(BridgeJS) public final class _BridgeJSNoncopyableBox<Value: ~Copyable> {
    private var value: Value?

    public init(_ value: consuming Value) {
        self.value = consume value
    }

    /// Moves the value out of the box. This can be called only once.
    public func take() -> Value {
        guard let value = value.take() else {
            fatalError("The value has already been taken")
        }
        return value
    }
}

/// `_bjs_awaitPromise` for noncopyable values, which continuations cannot carry directly.
@_spi(BridgeJS)
public nonisolated(nonsending) func _bjs_awaitNoncopyablePromise<
    T: ~Copyable,
    R: _BridgeJSReleasableClosure,
    E: _BridgeJSReleasableClosure
>(
    makeResolveClosure: (@escaping (consuming sending T) -> Void) -> R,
    makeRejectClosure: (@escaping (sending JSValue) -> Void) -> E,
    _ body: (_ resolveRef: Int32, _ rejectRef: Int32) -> Void
) async throws(JSException) -> T {
    let box: _BridgeJSNoncopyableBox<T> = try await _bjs_awaitPromise(
        makeResolveClosure: { (resume: @escaping (sending _BridgeJSNoncopyableBox<T>) -> Void) in
            makeResolveClosure { value in resume(_BridgeJSNoncopyableBox(value)) }
        },
        makeRejectClosure: makeRejectClosure,
        body
    )
    return box.take()
}

// MARK: Async Promise Creation

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_make_promise")
private func _swift_js_make_promise_extern() -> Int32
#else
private func _swift_js_make_promise_extern() -> Int32 { _onlyAvailableOnWasm() }
#endif

// `@unchecked Sendable` is safe because the Wasm runtime is single-threaded.
private struct _BridgeJSMakePromiseContext<T: ~Copyable>: @unchecked Sendable {
    let promise: JSObject
    let resolve: (JSObject, borrowing T) throws(JSException) -> Void
    let reject: (JSObject, JSValue) throws(JSException) -> Void
    let body: () async throws(JSException) -> T
}

/// Returns a `Promise` synchronously and settles it from a `Task` via the generated
/// `resolve` / `reject` thunks, which this library cannot name directly.
@_spi(BridgeJS) public func _bjs_makePromise<T: ~Copyable>(
    resolve: @escaping (JSObject, borrowing T) throws(JSException) -> Void,
    reject: @escaping (JSObject, JSValue) throws(JSException) -> Void,
    _ body: @escaping () async throws(JSException) -> T
) -> Int32 {
    let promise = JSObject(id: JavaScriptObjectRef(bitPattern: _swift_js_make_promise_extern()))
    let context = _BridgeJSMakePromiseContext(promise: promise, resolve: resolve, reject: reject, body: body)
    Task {
        do throws(JSException) {
            let value = try await context.body()
            try context.resolve(context.promise, value)
        } catch {
            try? context.reject(context.promise, error.thrownValue)
        }
    }
    return promise.bridgeJSLowerReturn()
}

private struct _BridgeJSMakeVoidPromiseContext: @unchecked Sendable {
    let promise: JSObject
    let resolve: (JSObject) throws(JSException) -> Void
    let reject: (JSObject, JSValue) throws(JSException) -> Void
    let body: () async throws(JSException) -> Void
}

/// `Void`-returning overload: a `Void` value can't cross the bridge as a parameter, so the
/// generated `resolve` thunk takes only the promise and settles it with `undefined`.
@_spi(BridgeJS) public func _bjs_makePromise(
    resolve: @escaping (JSObject) throws(JSException) -> Void,
    reject: @escaping (JSObject, JSValue) throws(JSException) -> Void,
    _ body: @escaping () async throws(JSException) -> Void
) -> Int32 {
    let promise = JSObject(id: JavaScriptObjectRef(bitPattern: _swift_js_make_promise_extern()))
    let context = _BridgeJSMakeVoidPromiseContext(promise: promise, resolve: resolve, reject: reject, body: body)
    Task {
        do throws(JSException) {
            try await context.body()
            try context.resolve(context.promise)
        } catch {
            try? context.reject(context.promise, error.thrownValue)
        }
    }
    return promise.bridgeJSLowerReturn()
}
