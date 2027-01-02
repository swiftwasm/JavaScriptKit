import JavaScriptKit
import XCTest

@JSFunction(from: .snippet("/Modules/JSImportModule.mjs"))
func moduleAdd(_ lhs: Int, _ rhs: Int) throws(JSException) -> Int

@JSFunction(jsName: "renamedFunction", from: .snippet("/Modules/JSImportModule.mjs"))
func moduleRenamed() throws(JSException) -> String

@JSFunction(from: .snippet("/Modules/JSImportModule.mjs"))
func moduleThrow() throws(JSException)

@JSFunction(from: .snippet("/Modules/JSImportModule.mjs"))
func moduleThrowValue(_ value: JSValue) throws(JSException)

@JSFunction(from: .snippet("/Modules/JSImportModule.mjs"))
func moduleCatch(_ callback: JSTypedClosure<() -> Void>) throws(JSException) -> JSValue

@JSFunction(jsName: "moduleAdd", from: .snippet("/Modules/JSImportModule.mjs"), onException: .trap)
func trappingAdd(_ lhs: Int, _ rhs: Int) -> Int

@JSFunction(jsName: "moduleAdd", from: .snippet("/Modules/JSImportModule.mjs"), onException: .unsafeUnwind)
func unwindingAdd(_ lhs: Int, _ rhs: Int) -> Int

@JSFunction(jsName: "moduleThrowValue", from: .snippet("/Modules/JSImportModule.mjs"), onException: .unsafeUnwind)
func unwindingThrowValue(_ value: JSValue)

@JSClass(from: .snippet("/Modules/JSImportModule.mjs"))
struct ModuleThrower {
    @JSFunction(onException: .trap) init()
    @JSGetter(onException: .unsafeUnwind) var value: String
    @JSSetter(onException: .unsafeUnwind) func setValue(_ value: String)
    @JSFunction(onException: .unsafeUnwind) func method()
}

@JSGetter(jsName: "version", from: .snippet("/Modules/JSImportModule.mjs"))
var moduleVersion: String

@JSClass(from: .snippet("/Modules/ModuleCounter.mjs"))
struct ModuleCounter {
    @JSFunction init(_ value: Int) throws(JSException)
    @JSFunction static func create(_ value: Int) throws(JSException) -> ModuleCounter
    @JSFunction func increment() throws(JSException) -> Int
    @JSGetter var value: Int
    @JSSetter func setValue(_ value: Int) throws(JSException)
}

final class JSImportModuleTests: XCTestCase {
    func testModuleFunctionAndGetter() throws {
        XCTAssertEqual(try moduleAdd(20, 22), 42)
        XCTAssertEqual(try moduleRenamed(), "loaded from a module")
        XCTAssertEqual(try moduleVersion, "module-v1")
    }

    func testModuleFunctionPropagatesJavaScriptException() {
        XCTAssertThrowsError(try moduleThrow()) { error in
            XCTAssertTrue(error is JSException)
        }
    }

    func testThrownValueKeepsItsType() {
        for value: JSValue in [.number(3), .string("text"), .boolean(false), .null, .undefined] {
            XCTAssertThrowsError(try moduleThrowValue(value)) { error in
                XCTAssertEqual((error as? JSException)?.thrownValue, value)
            }
        }
    }

    func testNonThrowingImports() {
        XCTAssertEqual(trappingAdd(20, 22), 42)
        XCTAssertEqual(unwindingAdd(20, 22), 42)
    }

    func testUnsafeUnwindReachesTheJavaScriptCaller() throws {
        func caught(_ body: @escaping () -> Void) throws -> JSValue {
            let callback = JSTypedClosure<() -> Void>(body)
            defer { callback.release() }
            return try moduleCatch(callback)
        }
        let error = JSObject()
        XCTAssertEqual(try caught { unwindingThrowValue(error.jsValue) }, error.jsValue)

        let thrower = ModuleThrower()
        XCTAssertEqual(try caught { _ = thrower.value }, "getter")
        XCTAssertEqual(try caught { thrower.setValue("setter") }, "setter")
        XCTAssertEqual(try caught { thrower.method() }, "method")

        // The exception must not stay pending for the next call that checks for one
        XCTAssertEqual(try moduleAdd(20, 22), 42)
    }

    func testModuleClassStaticAndInstanceAPIs() throws {
        let constructed = try ModuleCounter(3)
        XCTAssertEqual(try constructed.increment(), 4)
        try constructed.setValue(9)
        XCTAssertEqual(try constructed.value, 9)

        let created = try ModuleCounter.create(40)
        XCTAssertEqual(try created.increment(), 41)
    }
}
