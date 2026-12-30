@_spi(BridgeJS) import JavaScriptKit

extension JSBigInt: JavaScriptKit.JSBigIntExtended {
    public var int64Value: Int64 {
        try! makeInt64(jsObject)
    }

    public var uInt64Value: UInt64 {
        try! makeUInt64(jsObject)
    }

    public init(_ value: Int64) {
        self.init(try! makeBigInt(value))
    }

    public init(unsigned value: UInt64) {
        self.init(try! makeUnsignedBigInt(value))
    }
}
