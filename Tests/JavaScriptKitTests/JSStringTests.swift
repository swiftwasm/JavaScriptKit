import JavaScriptKit
import XCTest

final class JSStringTests: XCTestCase {
    func testEmbeddedNUL() {
        let value = JSObject.global.String.function!.fromCharCode!(97, 0, 98)
        XCTAssertEqual(value.string, "a\0b")
    }

    func testEmptyString() {
        let value = JSObject.global.String.function!.fromCharCode!()
        XCTAssertEqual(value.string, "")
    }

    func testEquatable() {
        let string1 = JSString("Hello, world!")
        let string2 = JSString("Hello, world!")
        let string3 = JSString("Hello, world")
        XCTAssertEqual(string1, string1)
        XCTAssertEqual(string1, string2)
        XCTAssertNotEqual(string1, string3)
    }
}
