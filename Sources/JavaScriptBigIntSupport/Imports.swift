// The JavaScript APIs that the BigInt support calls.
// Run `Utilities/bridge-js-generate.sh` after editing this file.
@_spi(BridgeJS) import JavaScriptKit

@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"), onException: .unsafeUnwind)
func makeBigInt(_ value: Int64) -> JSUniqueRef
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"), onException: .unsafeUnwind)
func makeUnsignedBigInt(_ value: UInt64) -> JSUniqueRef
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/bigint.js"), onException: .unsafeUnwind)
func makeInt64(_ value: JSObject) -> Int64
@JSFunction(jsName: "toUnsigned", from: .snippet("/JavaScript/bigint.js"), onException: .unsafeUnwind)
func makeUInt64(_ value: JSObject) -> UInt64

@JSGetter(jsName: "BigInt64Array", from: .global, onException: .unsafeUnwind) var bigInt64ArrayConstructor: JSObject
@JSGetter(jsName: "BigUint64Array", from: .global, onException: .unsafeUnwind) var bigUint64ArrayConstructor: JSObject
