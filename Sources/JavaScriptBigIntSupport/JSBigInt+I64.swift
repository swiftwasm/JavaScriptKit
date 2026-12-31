import JavaScriptKit

extension JSBigInt: JavaScriptKit.JSBigIntExtended {
    public var int64Value: Int64 {
        makeInt64(self)
    }

    public var uInt64Value: UInt64 {
        makeUInt64(self)
    }

    public convenience init(_ value: Int64) {
        self.init(makeBigInt(value))
    }

    public convenience init(unsigned value: UInt64) {
        self.init(makeUnsignedBigInt(value))
    }
}
