import XCTest
import JavaScriptKit

@_extern(wasm, module: "BridgeJSRuntimeTests", name: "runJsStructWorks")
@_extern(c)
func runJsStructWorks() -> Void

final class SwiftStructTests: XCTestCase {
    func testExportedStructSupport() {
        runJsStructWorks()
    }

    func testSwiftStructInImportedSignature() throws {
        let point = Point(x: 1, y: 2)
        let moved = try jsTranslatePoint(point, dx: 3, dy: -1)
        XCTAssertEqual(moved.x, 4)
        XCTAssertEqual(moved.y, 1)
    }

    private var values: [JSValue] {
        [.null, .undefined, .boolean(true), .number(1.5), "text", JSSymbol("a").jsValue, JSObject().jsValue]
    }

    func testJSValueInStruct() throws {
        for value in values {
            let holder = try jsRoundTripValueHolder(
                ValueHolder(value: value, optional: value, undefinedOr: .value(value))
            )
            XCTAssertEqual(holder.value, value)
            // A plain `nil` would become `JSValue.null` here
            XCTAssertEqual(holder.optional, value.isNull || value.isUndefined ? JSValue?.none : value)
            XCTAssertEqual(holder.undefinedOr.asOptional, value.isUndefined ? JSValue?.none : value)
        }
        let empty = try jsRoundTripValueHolder(ValueHolder(value: 1, optional: nil, undefinedOr: .undefined))
        XCTAssertNil(empty.optional)
        XCTAssertNil(empty.undefinedOr.asOptional)
    }

    func testJSValueInEnum() throws {
        for value in values {
            guard case .value(let result) = try jsRoundTripValuePayload(.value(value)) else { return XCTFail() }
            XCTAssertEqual(result, value)
        }
        guard case .optional(let some) = try jsRoundTripValuePayload(.optional(1.5)) else { return XCTFail() }
        XCTAssertEqual(some, 1.5)
        guard case .optional(nil) = try jsRoundTripValuePayload(.optional(nil)) else { return XCTFail() }
    }
}
