import JavaScriptKit

// Not behind the module's `#if` gate: BridgeJS generates glue for these regardless of `#if`.

@JSFunction(from: .snippet("/JavaScript/console.js"))
func logLine(_ line: Span<UInt8>) throws(JSException)

@JSFunction(from: .snippet("/JavaScript/console.js"))
func errorLine(_ line: Span<UInt8>) throws(JSException)

@JSClass(jsName: "crypto", from: .global)
struct HostCrypto {
    @JSFunction static func getRandomValues(_ bytes: consuming MutableSpan<UInt8>) throws(JSException)
}

@JSClass(jsName: "Date", from: .global)
struct HostDate {
    @JSFunction static func now() throws(JSException) -> Double
}

@JSClass(jsName: "performance", from: .global)
struct HostPerformance {
    @JSFunction static func now() throws(JSException) -> Double
}

@JSClass(jsName: "SharedArrayBuffer", from: .global)
struct HostSharedArrayBuffer {
    @JSFunction init(_ length: Int) throws(JSException)
}

@JSClass(jsName: "Int32Array", from: .global)
struct HostInt32Array {
    @JSFunction init(_ buffer: HostSharedArrayBuffer) throws(JSException)
}

@JSClass(jsName: "Atomics", from: .global)
struct HostAtomics {
    @JSFunction static func wait(
        _ array: HostInt32Array,
        _ index: Int,
        _ value: Int,
        _ timeout: Double
    ) throws(JSException)
}
