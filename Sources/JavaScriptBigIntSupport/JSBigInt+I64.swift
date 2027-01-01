import JavaScriptKit

extension JSBigInt: JavaScriptKit.JSBigIntExtended {
    public var int64Value: Int64 {
        makeInt64(jsObject)
    }

    public var uInt64Value: UInt64 {
        makeUInt64(jsObject)
    }

    public init(_ value: Int64) {
        self.init(unsafelyWrapping: makeBigInt(value))
    }

    public init(unsigned value: UInt64) {
        self.init(unsafelyWrapping: makeUnsignedBigInt(value))
    }
}
