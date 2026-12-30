import XCTest
import JavaScriptKit
import JavaScriptEventLoop

@JSClass struct OptionalBoolHolder {
    @JSGetter var value: Bool?
    @JSSetter func setValue(_ value: Bool?) throws(JSException)
}

@JSClass struct OptionalSupportImports {
    @JSFunction static func jsRoundTripOptionalNumberNull(_ value: Int?) throws -> Int?
    @JSFunction static func jsRoundTripOptionalNumberUndefined(_ value: JSUndefinedOr<Int>) throws -> JSUndefinedOr<Int>
    @JSFunction static func jsRoundTripOptionalBoolNull(_ value: Bool?) throws(JSException) -> Bool?
    @JSFunction static func jsRoundTripOptionalBoolUndefined(
        _ value: JSUndefinedOr<Bool>
    ) throws(JSException) -> JSUndefinedOr<Bool>
    @JSFunction static func jsDescribeOptionalInt64(_ value: Int64?) throws(JSException) -> String
    @JSFunction static func jsDescribeOptionalUInt64(_ value: UInt64?) throws(JSException) -> String
    @JSFunction static func jsParseOptionalInt64(_ digits: String?) throws(JSException) -> Int64?
    @JSFunction static func jsParseOptionalUInt64(_ digits: String?) throws(JSException) -> UInt64?
    @JSFunction static func jsParseOptionalInt64RawValueEnum(_ digits: String?) throws(JSException) -> FileSize?
    @JSFunction static func jsParseOptionalUInt64RawValueEnum(_ digits: String?) throws(JSException) -> SessionId?
    @JSFunction static func jsWrapOptionalInt64Closure(
        _ closure: JSTypedClosure<(Int64?) -> Int64?>
    ) throws(JSException) -> (Int64?) -> Int64?
    @JSFunction static func jsMakeOptionalBoolHolder(_ value: Bool?) throws(JSException) -> OptionalBoolHolder
    @JSFunction static func jsRoundTripOptionalStringNull(_ name: String?) throws -> String?
    @JSFunction static func jsRoundTripOptionalStringUndefined(
        _ name: JSUndefinedOr<String>
    ) throws -> JSUndefinedOr<String>

    @JSFunction static func jsRoundTripOptionalJSValueArrayNull(
        _ v: Optional<[JSValue]>
    ) throws(JSException) -> Optional<[JSValue]>
    @JSFunction static func jsRoundTripOptionalJSValueArrayUndefined(
        _ v: JSUndefinedOr<[JSValue]>
    ) throws(JSException) -> JSUndefinedOr<[JSValue]>

    @JSFunction static func jsRoundTripOptionalStringToStringDictionaryNull(
        _ v: Optional<[String: String]>
    ) throws(JSException) -> Optional<[String: String]>
    @JSFunction static func jsRoundTripOptionalStringToStringDictionaryUndefined(
        _ v: JSUndefinedOr<[String: String]>
    ) throws(JSException) -> JSUndefinedOr<[String: String]>

    @JSFunction static func jsRoundTripOptionalJSObjectNull(_ value: JSObject?) throws(JSException) -> JSObject?

    @JSFunction static func runJsOptionalSupportTests() throws(JSException)
}

final class OptionalSupportTests: XCTestCase {
    func testRunJsOptionalSupportTests() throws {
        try OptionalSupportImports.runJsOptionalSupportTests()
    }

    private func roundTripTest<T: Equatable>(_ fn: (T?) throws -> T?, _ some: T) throws {
        try XCTAssertNil(fn(nil))
        try XCTAssertEqual(fn(some), some)
    }
    private func roundTripTest<T: Equatable>(_ fn: (JSUndefinedOr<T>) throws -> JSUndefinedOr<T>, _ some: T) throws {
        let undefined = try fn(.undefined)
        if case .value = undefined {
            XCTFail("Expected undefined")
        }
        let value = try fn(.value(some))
        switch value {
        case .value(let value):
            XCTAssertEqual(value, some)
        case .undefined:
            XCTFail("Expected defined value")
        }
    }

    func testRoundTripOptionalStringNull() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalStringNull, "hello")
    }

    func testRoundTripOptionalStringUndefined() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalStringUndefined, "hi")
    }

    func testRoundTripOptionalNumberNull() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalNumberNull, 42)
    }

    func testRoundTripOptionalNumberUndefined() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalNumberUndefined, 42)
    }

    func testRoundTripOptionalBoolNull() throws {
        try XCTAssertNil(OptionalSupportImports.jsRoundTripOptionalBoolNull(nil))
        try XCTAssertEqual(OptionalSupportImports.jsRoundTripOptionalBoolNull(true), true)
        try XCTAssertEqual(OptionalSupportImports.jsRoundTripOptionalBoolNull(false), false)
    }

    func testRoundTripOptionalBoolUndefined() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalBoolUndefined, true)
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalBoolUndefined, false)
    }

    func testOptional64BitIntegerParameters() throws {
        XCTAssertEqual(try OptionalSupportImports.jsDescribeOptionalInt64(nil), "null")
        XCTAssertEqual(try OptionalSupportImports.jsDescribeOptionalInt64(.min), "\(Int64.min)")
        XCTAssertEqual(try OptionalSupportImports.jsDescribeOptionalUInt64(nil), "null")
        XCTAssertEqual(try OptionalSupportImports.jsDescribeOptionalUInt64(.max), "\(UInt64.max)")
    }

    func testOptional64BitIntegerReturns() throws {
        XCTAssertNil(try OptionalSupportImports.jsParseOptionalInt64(nil))
        XCTAssertEqual(try OptionalSupportImports.jsParseOptionalInt64("\(Int64.min)"), Int64.min)
        XCTAssertNil(try OptionalSupportImports.jsParseOptionalUInt64(nil))
        XCTAssertEqual(try OptionalSupportImports.jsParseOptionalUInt64("\(UInt64.max)"), UInt64.max)

        XCTAssertThrowsError(try OptionalSupportImports.jsParseOptionalInt64("not a number"))
        XCTAssertEqual(try OptionalSupportImports.jsParseOptionalInt64("42"), 42)
    }

    func testOptional64BitRawValueEnumReturns() throws {
        XCTAssertNil(try OptionalSupportImports.jsParseOptionalInt64RawValueEnum(nil))
        XCTAssertEqual(try OptionalSupportImports.jsParseOptionalInt64RawValueEnum("1024"), .tiny)
        XCTAssertNil(try OptionalSupportImports.jsParseOptionalUInt64RawValueEnum(nil))
        XCTAssertEqual(
            try OptionalSupportImports.jsParseOptionalUInt64RawValueEnum("\(UInt64.max)"),
            .expired
        )
    }

    func testOptional64BitIntegerClosure() throws {
        let closure = JSTypedClosure<(Int64?) -> Int64?> { $0 }
        defer { closure.release() }
        let wrapped = try OptionalSupportImports.jsWrapOptionalInt64Closure(closure)
        XCTAssertNil(wrapped(nil))
        XCTAssertEqual(wrapped(.min), .min)
    }

    func testOptionalBoolGetter() throws {
        let holder = try OptionalSupportImports.jsMakeOptionalBoolHolder(true)
        XCTAssertEqual(try holder.value, true)
        try holder.setValue(false)
        XCTAssertEqual(try holder.value, false)
        try holder.setValue(nil)
        XCTAssertNil(try holder.value)
    }

    func testRoundTripOptionalJSValueArrayNull() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalJSValueArrayNull, [.number(1), .undefined, .null])
    }

    func testRoundTripOptionalJSValueArrayUndefined() throws {
        try roundTripTest(
            OptionalSupportImports.jsRoundTripOptionalJSValueArrayUndefined,
            [.number(1), .undefined, .null]
        )
    }

    func testRoundTripOptionalStringToStringDictionaryNull() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalStringToStringDictionaryNull, ["key": "value"])
    }

    func testRoundTripOptionalStringToStringDictionaryUndefined() throws {
        try roundTripTest(OptionalSupportImports.jsRoundTripOptionalStringToStringDictionaryUndefined, ["key": "value"])
    }

    func testRoundTripOptionalJSObjectNull() throws {
        try XCTAssertNil(OptionalSupportImports.jsRoundTripOptionalJSObjectNull(nil))

        let object = JSObject.global.Object.function!.new()
        object.testProp = "hello"
        let result = try OptionalSupportImports.jsRoundTripOptionalJSObjectNull(object)
        XCTAssertEqual(result?.testProp.string, "hello")
    }
}

@JS enum OptionalSupportExports {
    @JS static func roundTripOptionalString(_ v: String?) -> String? { v }
    @JS static func roundTripOptionalInt(_ v: Int?) -> Int? { v }
    @JS static func roundTripOptionalBool(_ v: Bool?) -> Bool? { v }
    @JS static func roundTripOptionalFloat(_ v: Float?) -> Float? { v }
    @JS static func roundTripOptionalDouble(_ v: Double?) -> Double? { v }
    @JS static func roundTripOptionalSyntax(_ v: Optional<String>) -> Optional<String> { v }
    @JS static func roundTripOptionalCaseEnum(_ v: Status?) -> Status? { v }
    @JS static func roundTripOptionalStringRawValueEnum(_ v: Theme?) -> Theme? { v }
    @JS static func roundTripOptionalIntRawValueEnum(_ v: HttpStatus?) -> HttpStatus? { v }
    @JS static func roundTripOptionalInt64(_ v: Int64?) -> Int64? { v }
    @JS static func roundTripOptionalUInt64(_ v: UInt64?) -> UInt64? { v }
    @JS static func roundTripOptionalInt64RawValueEnum(_ v: FileSize?) -> FileSize? { v }
    @JS static func roundTripOptionalUInt64RawValueEnum(_ v: SessionId?) -> SessionId? { v }
    @JS static func roundTripOptionalTSEnum(_ v: TSDirection?) -> TSDirection? { v }
    @JS static func roundTripOptionalTSStringEnum(_ v: TSTheme?) -> TSTheme? { v }
    @JS static func roundTripOptionalNamespacedEnum(_ v: Networking.API.Method?) -> Networking.API.Method? { v }
    @JS static func roundTripOptionalSwiftClass(_ v: Greeter?) -> Greeter? { v }
    @JS static func roundTripOptionalIntArray(_ v: [Int]?) -> [Int]? { v }
    @JS static func roundTripOptionalStringArray(_ v: [String]?) -> [String]? { v }
    @JS static func roundTripOptionalSwiftClassArray(_ v: [Greeter]?) -> [Greeter]? { v }

    @JS static func roundTripOptionalAPIResult(_ v: APIResult?) -> APIResult? { v }
    @JS static func roundTripOptionalTypedPayloadResult(_ v: TypedPayloadResult?) -> TypedPayloadResult? { v }
    @JS static func roundTripOptionalComplexResult(_ v: ComplexResult?) -> ComplexResult? { v }
    @JS static func roundTripOptionalAllTypesResult(_ v: AllTypesResult?) -> AllTypesResult? { v }
    @JS static func roundTripOptionalPayloadResult(_ v: OptionalAllTypesResult) -> OptionalAllTypesResult { v }
    @JS static func roundTripOptionalPayloadResultOpt(_ v: OptionalAllTypesResult?) -> OptionalAllTypesResult? { v }
    @JS static func roundTripOptionalAPIOptionalResult(_ v: APIOptionalResult?) -> APIOptionalResult? { v }

    @JS static func takeOptionalJSObject(_ value: JSObject?) {}

    @JS static func applyOptionalGreeter(_ value: Greeter?, _ transform: (Greeter?) -> Greeter?) -> Greeter? {
        transform(value)
    }

    @JS static func makeOptionalHolder(
        nullableGreeter: Greeter?,
        undefinedNumber: JSUndefinedOr<Double>
    ) -> OptionalHolder {
        OptionalHolder(nullableGreeter: nullableGreeter, undefinedNumber: undefinedNumber)
    }

    @JS static func compareAPIResults(_ r1: APIResult?, _ r2: APIResult?) -> String {
        let r1Str: String
        switch r1 {
        case .none: r1Str = "nil"
        case .some(.success(let msg)): r1Str = "success:\(msg)"
        case .some(.failure(let code)): r1Str = "failure:\(code)"
        case .some(.info): r1Str = "info"
        case .some(.flag(let b)): r1Str = "flag:\(b)"
        case .some(.rate(let r)): r1Str = "rate:\(r)"
        case .some(.precise(let p)): r1Str = "precise:\(p)"
        }

        let r2Str: String
        switch r2 {
        case .none: r2Str = "nil"
        case .some(.success(let msg)): r2Str = "success:\(msg)"
        case .some(.failure(let code)): r2Str = "failure:\(code)"
        case .some(.info): r2Str = "info"
        case .some(.flag(let b)): r2Str = "flag:\(b)"
        case .some(.rate(let r)): r2Str = "rate:\(r)"
        case .some(.precise(let p)): r2Str = "precise:\(p)"
        }

        return "r1:\(r1Str),r2:\(r2Str)"
    }
}

@JS
enum OptionalAllTypesResult {
    case optStruct(Address?)
    case optClass(Greeter?)
    case optJSObject(JSObject?)
    case optNestedEnum(APIResult?)
    case optArray([Int]?)
    case optJsClass(Foo?)
    case empty
}

@JS class OptionalHolder {
    @JS var nullableGreeter: Greeter?
    @JS var undefinedNumber: JSUndefinedOr<Double>

    @JS init(nullableGreeter: Greeter?, undefinedNumber: JSUndefinedOr<Double>) {
        self.nullableGreeter = nullableGreeter
        self.undefinedNumber = undefinedNumber
    }
}

@JS class OptionalPropertyHolder {
    @JS var optionalName: String?
    @JS var optionalAge: Int? = nil
    @JS var optionalGreeter: Greeter? = nil

    @JS init(optionalName: String?) {
        self.optionalName = optionalName
    }
}

@JS
enum APIOptionalResult {
    case success(String?)
    case failure(Int?, Bool?)
    case status(Bool?, Int?, String?)
}
