@_spi(BridgeJS) import JavaScriptKit
import _CJavaScriptBigIntSupport

extension JSBigInt: JavaScriptKit.JSBigIntExtended {
    public var int64Value: Int64 {
        swjs_bigint_to_i64(jsObject.id, true)
    }

    public var uInt64Value: UInt64 {
        UInt64(bitPattern: swjs_bigint_to_i64(jsObject.id, false))
    }

    public init(_ value: Int64) {
        self.init(JSUniqueRef(adopting: swjs_i64_to_bigint(value, true)))
    }

    public init(unsigned value: UInt64) {
        self.init(JSUniqueRef(adopting: swjs_i64_to_bigint(Int64(bitPattern: value), false)))
    }
}
