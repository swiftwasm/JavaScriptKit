@_spi(JSObject_id) import JavaScriptKit
import XCTest

class JSClosureTests: XCTestCase {
    func testClosureLifetime() {
        let evalClosure = JSObject.global.globalObject1.eval_closure.function!

        do {
            let c1 = JSClosure { arguments in
                return arguments[0]
            }
            XCTAssertEqual(evalClosure(c1, JSValue.number(1.0)), .number(1.0))
            #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
            c1.release()
            #endif
        }

        do {
            let array = JSObject.global.Array.function!.new()
            let c1 = JSClosure { _ in .number(3) }
            _ = array.push!(c1)
            XCTAssertEqual(array[0].function!().number, 3.0)
            #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
            c1.release()
            #endif
        }

        do {
            let c1 = JSClosure { _ in .undefined }
            XCTAssertEqual(c1.jsObject(), .undefined)
        }

        do {
            let c1 = JSClosure { _ in .number(4) }
            XCTAssertEqual(c1.jsObject(), .number(4))
        }
    }

    func testHostFunctionRegistration() {
        // ```js
        // global.globalObject1 = {
        //   ...
        //   "prop_6": {
        //     "call_host_1": function() {
        //       return global.globalObject1.prop_6.host_func_1()
        //     }
        //   }
        // }
        // ```
        let globalObject1 = getJSValue(this: .global, name: "globalObject1")
        let globalObject1Ref = try! XCTUnwrap(globalObject1.object)
        let prop_6 = getJSValue(this: globalObject1Ref, name: "prop_6")
        let prop_6Ref = try! XCTUnwrap(prop_6.object)

        var isHostFunc1Called = false
        let hostFunc1 = JSClosure { (_) -> JSValue in
            isHostFunc1Called = true
            return .number(1)
        }

        setJSValue(this: prop_6Ref, name: "host_func_1", value: .object(hostFunc1))

        let call_host_1 = getJSValue(this: prop_6Ref, name: "call_host_1")
        let call_host_1Func = try! XCTUnwrap(call_host_1.function)
        XCTAssertEqual(call_host_1Func(), .number(1))
        XCTAssertEqual(isHostFunc1Called, true)

        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        hostFunc1.release()
        #endif

        let evalClosure = JSObject.global.globalObject1.eval_closure.function!
        let hostFunc2 = JSClosure { (arguments) -> JSValue in
            if let input = arguments[0].number {
                return .number(input * 2)
            } else {
                return .string(String(describing: arguments[0]))
            }
        }

        XCTAssertEqual(evalClosure(hostFunc2, 3), .number(6))
        XCTAssertTrue(evalClosure(hostFunc2, true).string != nil)

        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        hostFunc2.release()
        #endif
    }

    func testRegressionTestForMisDeallocation() async throws {
        // Use Node.js's `--expose-gc` flag to enable manual garbage collection.
        guard let gc = JSObject.global.gc.function else {
            throw XCTSkip("Missing --expose-gc flag")
        }

        // Step 1: Create many source closures and keep only JS references alive.
        // These closures must remain callable even after heavy finalizer churn.
        let obj = JSObject()
        let numberOfSourceClosures = 10_000

        do {
            var closures: [JSClosure] = []
            for i in 0..<numberOfSourceClosures {
                let closure = JSClosure { _ in .number(Double(i)) }
                obj["c\(i)"] = closure.jsValue
                closures.append(closure)
            }
        }

        // Step 2: Create many temporary objects/closures to stress ID reuse and finalizer paths.
        // Under the optimized object heap, IDs are aggressively reused, so this should exercise
        // the same misdeallocation surface without relying on monotonic ID growth.
        do {
            let numberOfProbeClosures = 50_000
            for i in 0..<numberOfProbeClosures {
                let tempClosure = JSClosure { _ in .number(Double(i)) }
                if i % 3 == 0 {
                    let tempObject = JSObject()
                    tempObject["probe"] = tempClosure.jsValue
                }
                if i % 7 == 0 {
                    _ = JSObject()
                }
            }
        }

        // Step 3: Trigger garbage collection to run finalizers for temporary closures.
        for _ in 0..<100 {
            gc()
            // Tick the event loop to allow the garbage collector to run finalizers
            // registered by FinalizationRegistry.
            try await Task.sleep(for: .milliseconds(0))
        }

        // Step 4: Verify source closures are still alive and correct.
        for i in 0..<numberOfSourceClosures {
            XCTAssertEqual(obj["c\(i)"].function!(), .number(Double(i)))
        }
    }

    func testArgumentsAndResult() {
        let echo = JSClosure { .object($0.jsValue.object!) }
        defer { withExtendedLifetime(echo) {} }
        let symbol = JSSymbol("argument")
        let object = JSObject()
        let arguments: [JSValue] = [
            .undefined, .null, .boolean(true), .number(1.5), "text", symbol.jsValue, object.jsValue,
        ]
        XCTAssertEqual([JSValue].construct(from: echo.jsObject(arguments: arguments)), arguments)
        XCTAssertEqual([JSValue].construct(from: echo.jsObject()), [])
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        echo.release()
        #endif
    }

    func testClosureCanCallItself() {
        var closure: JSClosure!
        closure = JSClosure { arguments in
            let n = arguments[0].number!
            return n == 0 ? 0 : .number(n + closure.jsObject(n - 1).number!)
        }
        XCTAssertEqual(closure.jsObject(10), 55)
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        closure.release()
        #endif
        closure = nil
    }

    func testClosureAsValue() {
        let closure = JSClosure { _ in 1 }
        let other = JSClosure { _ in 1 }
        XCTAssertEqual(JSValue.object(closure), closure.jsValue)
        XCTAssertEqual(closure.jsValue.object, closure.jsObject)
        XCTAssertEqual(closure, closure)
        XCTAssertNotEqual(closure, other)
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        closure.release()
        other.release()
        #endif
    }

    func testCopiesOfOneshotClosureShareTheBody() {
        let closure = JSOneshotClosure { _ in 1 }
        let copy = closure
        XCTAssertEqual(copy, closure)
        XCTAssertEqual(copy.jsObject(), 1)
        XCTAssertThrowsError(try closure.jsObject.throws())
    }

    func testCallingReleasedClosureThrows() {
        func assertThrows(_ function: JSObject, line: Int, file: StaticString = #filePath, testLine: UInt = #line) {
            XCTAssertThrowsError(try function.throws(), file: file, line: testLine) {
                let description = ($0 as? JSException)?.description ?? ""
                let location = "Released.swift:\(line)"
                XCTAssertTrue(description.contains(location), description, file: file, line: testLine)
            }
        }
        let called = JSOneshotClosure(file: "Released.swift", line: 1) { _ in 1 }
        XCTAssertEqual(called.jsObject(), 1)
        assertThrows(called.jsObject, line: 1)

        let released = JSOneshotClosure(file: "Released.swift", line: 2) { _ in 1 }
        released.release()
        released.release()
        assertThrows(released.jsObject, line: 2)

        // The error must not reach a call that has nothing to do with it
        let other = JSOneshotClosure { _ in 2 }
        XCTAssertEqual(other.jsObject(), 2)
    }
}
