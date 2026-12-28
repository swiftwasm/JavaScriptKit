import JavaScriptKit

// The JavaScript the shim calls, imported through BridgeJS. Together with JavaScriptKit's runtime
// import `swjs_proc_exit` (see `Exports.swift`), it is everything the shim needs from the host.
//
// These declarations stay outside the `#if` gate the rest of the module uses: BridgeJS generates
// glue for them regardless of `#if`, and that glue refers to them.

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
