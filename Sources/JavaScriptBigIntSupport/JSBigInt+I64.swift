import JavaScriptKit

extension JSBigInt: JavaScriptKit.JSBigIntExtended {
    public var int64Value: Int64 {
        try! makeInt64(self)
    }

    public var uInt64Value: UInt64 {
        try! makeUInt64(self)
    }

    public convenience init(_ value: Int64) {
        try! self.init(makeBigInt(value))
    }

    public convenience init(unsigned value: UInt64) {
        try! self.init(makeUnsignedBigInt(value))
    }
}
