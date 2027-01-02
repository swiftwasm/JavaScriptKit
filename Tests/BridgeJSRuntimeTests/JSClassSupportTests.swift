import XCTest
import JavaScriptKit

@JSClass struct JSClassWithArrayMembers {
    @JSGetter var numbers: [Int]
    @JSGetter var labels: [String]
    @JSSetter func setNumbers(_ value: [Int]) throws(JSException)
    @JSSetter func setLabels(_ value: [String]) throws(JSException)
    @JSFunction init(_ numbers: [Int], _ labels: [String]) throws(JSException)
    @JSFunction func concatNumbers(_ values: [Int]) throws(JSException) -> [Int]
    @JSFunction func concatLabels(_ values: [String]) throws(JSException) -> [String]
    @JSFunction func firstLabel(_ values: [String]) throws(JSException) -> String
    @JSGetter var peer: JSClassWithArrayMembers?
    @JSSetter func setPeer(_ value: JSClassWithArrayMembers?) throws(JSException)
    @JSFunction func isPeer(_ other: JSClassWithArrayMembers?) throws(JSException) -> Bool
}

@JSClass struct JSClassWithStaticProperties {
    @JSGetter static var version: String
    @JSSetter static func setVersion(_ value: String) throws(JSException)
    @JSGetter static var shared: JSClassWithStaticProperties?
    @JSGetter static var failing: Int
    @JSSetter static func setFailing(_ value: Int) throws(JSException)
    @JSGetter var version: Int
    @JSSetter func setVersion(_ value: Int) throws(JSException)
}

@JSClass(jsName: "Number", from: .global) struct GlobalNumber {
    @JSGetter(jsName: "MAX_SAFE_INTEGER") static var maxSafeInteger: Double
}

@JSClass struct JSClassSupportImports {
    @JSFunction static func makeJSClassWithArrayMembers(
        _ numbers: [Int],
        _ labels: [String]
    ) throws(JSException) -> JSClassWithArrayMembers
    @JSFunction static func roundTripOptionalJSClass(
        _ value: JSClassWithArrayMembers?
    ) throws(JSException) -> JSClassWithArrayMembers?
    @JSFunction static func roundTripUndefinedOrJSClass(
        _ value: JSUndefinedOr<JSClassWithArrayMembers>
    ) throws(JSException) -> JSUndefinedOr<JSClassWithArrayMembers>
}

final class JSClassSupportTests: XCTestCase {
    func testJSClassArrayMembers() throws {
        let numbers = [1, 2, 3]
        let labels = ["alpha", "beta"]
        let host = try JSClassSupportImports.makeJSClassWithArrayMembers(numbers, labels)

        XCTAssertEqual(try host.numbers, numbers)
        XCTAssertEqual(try host.labels, labels)

        try host.setNumbers([10, 20])
        try host.setLabels(["gamma"])
        XCTAssertEqual(try host.numbers, [10, 20])
        XCTAssertEqual(try host.labels, ["gamma"])

        XCTAssertEqual(try host.concatNumbers([30, 40]), [10, 20, 30, 40])
        XCTAssertEqual(try host.concatLabels(["delta", "epsilon"]), ["gamma", "delta", "epsilon"])
        XCTAssertEqual(try host.firstLabel([]), "gamma")
        XCTAssertEqual(try host.firstLabel(["zeta"]), "zeta")
    }

    func testOptionalJSClassImportParameters() throws {
        let host = try JSClassSupportImports.makeJSClassWithArrayMembers([1], ["a"])
        let other = try JSClassSupportImports.makeJSClassWithArrayMembers([2], ["b"])

        XCTAssertNil(try JSClassSupportImports.roundTripOptionalJSClass(nil))
        XCTAssertEqual(try JSClassSupportImports.roundTripOptionalJSClass(host)?.labels, ["a"])

        if case .value = try JSClassSupportImports.roundTripUndefinedOrJSClass(.undefined) {
            XCTFail("Expected undefined")
        }
        guard case .value(let roundTripped) = try JSClassSupportImports.roundTripUndefinedOrJSClass(.value(other))
        else {
            return XCTFail("Expected defined value")
        }
        XCTAssertEqual(try roundTripped.labels, ["b"])

        XCTAssertNil(try host.peer)
        try host.setPeer(other)
        XCTAssertEqual(try host.peer?.labels, ["b"])
        XCTAssertTrue(try host.isPeer(other))
        XCTAssertFalse(try host.isPeer(nil))
        try host.setPeer(nil)
        XCTAssertNil(try host.peer)
        XCTAssertTrue(try host.isPeer(nil))
    }

    func testStaticProperties() throws {
        XCTAssertEqual(try JSClassWithStaticProperties.version, "1.0")
        try JSClassWithStaticProperties.setVersion("2.0")
        XCTAssertEqual(try JSClassWithStaticProperties.version, "2.0")

        let shared = try XCTUnwrap(try JSClassWithStaticProperties.shared)
        XCTAssertEqual(try shared.version, 1)
        try shared.setVersion(3)
        XCTAssertEqual(try JSClassWithStaticProperties.shared?.version, 3)
        XCTAssertEqual(try JSClassWithStaticProperties.version, "2.0")

        XCTAssertThrowsError(try JSClassWithStaticProperties.failing)
        XCTAssertThrowsError(try JSClassWithStaticProperties.setFailing(1))
        XCTAssertEqual(try GlobalNumber.maxSafeInteger, 9_007_199_254_740_991)
    }
}
