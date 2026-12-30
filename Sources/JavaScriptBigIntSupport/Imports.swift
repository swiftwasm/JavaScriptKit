// The JavaScript APIs that the BigInt support calls.
// Run `Utilities/bridge-js-generate.sh` after editing this file.
@_spi(BridgeJS) import JavaScriptKit

@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"))
func makeBigInt(_ value: Int64) throws(JSException) -> JSUniqueRef
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"))
func makeUnsignedBigInt(_ value: UInt64) throws(JSException) -> JSUniqueRef
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"))
func makeInt64(_ value: JSObject) throws(JSException) -> Int64
@JSFunction(jsName: "toUnsigned", from: .snippet("/JavaScript/bigint.js"))
func makeUInt64(_ value: JSObject) throws(JSException) -> UInt64

@JSGetter(jsName: "BigInt64Array", from: .global) var bigInt64ArrayConstructor: JSObject
@JSGetter(jsName: "BigUint64Array", from: .global) var bigUint64ArrayConstructor: JSObject
