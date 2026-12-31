#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV")
fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(_ callback: Int32, _ param0: Int32) -> Int32
#else
fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(_ callback: Int32, _ param0: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV(_ callback: Int32, _ param0: Int32) -> Int32 {
    return invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV")
fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModule11ClosureNodeV_11JSUniqueRefV {
    static func bridgeJSLift(_ callbackId: Int32) -> (borrowing ClosureNode) -> JSUniqueRef {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            let ret = invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV(callbackValue, param0Value)
            _swift_js_trap_on_exception()
            return JSUniqueRef.bridgeJSLiftReturn(ret)
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (borrowing ClosureNode) -> JSUniqueRef {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (borrowing ClosureNode) -> JSUniqueRef) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV")
@_cdecl("invoke_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV")
public func _invoke_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Int32 {
    #if arch(wasm32)
    let param0 = ClosureNode.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(borrowing ClosureNode) -> JSUniqueRef>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    let ret = closure(param0)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y")
fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y_extern(_ callback: Int32, _ param0: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y_extern(_ callback: Int32, _ param0: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y(_ callback: Int32, _ param0: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y")
fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModule11ClosureNodeVn_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming ClosureNode) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y(callbackValue, param0Value)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming ClosureNode) -> Void {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming ClosureNode) -> Void) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModule11ClosureNodeVn_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModule11ClosureNodeVn_y")
public func _invoke_swift_closure_TestModule_10TestModule11ClosureNodeVn_y(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Void {
    #if arch(wasm32)
    let param0 = ClosureNode.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming ClosureNode) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y")
fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y_extern(_ callback: Int32, _ param0: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y_extern(_ callback: Int32, _ param0: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y(_ callback: Int32, _ param0: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y")
fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModule11JSUniqueRefV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (borrowing JSUniqueRef) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y(callbackValue, param0Value)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (borrowing JSUniqueRef) -> Void {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (borrowing JSUniqueRef) -> Void) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModule11JSUniqueRefV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModule11JSUniqueRefV_y")
public func _invoke_swift_closure_TestModule_10TestModule11JSUniqueRefV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Void {
    #if arch(wasm32)
    let param0 = JSUniqueRef.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(borrowing JSUniqueRef) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV")
fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(_ callback: Int32, _ param0: Int32, _ param1IsSome: Int32, _ param1Value: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(_ callback: Int32, _ param0: Int32, _ param1IsSome: Int32, _ param1Value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV(_ callback: Int32, _ param0: Int32, _ param1IsSome: Int32, _ param1Value: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(callback, param0, param1IsSome, param1Value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV")
fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming JSUniqueRef, borrowing Optional<ClosureNode>) -> Optional<ClosureNode> {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] (param0, param1) in
            #if arch(wasm32)
            let (param1IsSome, param1Value) = param1.bridgeJSLowerParameter()
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV(callbackValue, param0Value, param1IsSome, param1Value)
            _swift_js_trap_on_exception()
            return Optional<ClosureNode>.bridgeJSLiftReturn()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming JSUniqueRef, borrowing Optional<ClosureNode>) -> Optional<ClosureNode> {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming JSUniqueRef, borrowing Optional<ClosureNode>) -> Optional<ClosureNode>) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV")
@_cdecl("invoke_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV")
public func _invoke_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32, _ param1IsSome: Int32, _ param1Value: Int32) -> Void {
    #if arch(wasm32)
    let param1 = Optional<ClosureNode>.bridgeJSLiftParameter(param1IsSome, param1Value)
    let param0 = JSUniqueRef.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming JSUniqueRef, borrowing Optional<ClosureNode>) -> Optional<ClosureNode>>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    let ret = closure(param0, param1)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV")
fileprivate func invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(_ callback: Int32, _ param0: Int32) -> Int32
#else
fileprivate func invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(_ callback: Int32, _ param0: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV(_ callback: Int32, _ param0: Int32) -> Int32 {
    return invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV")
fileprivate func make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModuleK11JSUniqueRefV_11JSUniqueRefV {
    static func bridgeJSLift(_ callbackId: Int32) -> (borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] (param0: borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            let ret = invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV(callbackValue, param0Value)
            if let error = _swift_js_take_exception() {
                throw error
            }
            return JSUniqueRef.bridgeJSLiftReturn(ret)
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV")
@_cdecl("invoke_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV")
public func _invoke_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Int32 {
    #if arch(wasm32)
    let param0 = JSUniqueRef.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    do {
        let ret = try closure(param0)
        return ret.bridgeJSLowerReturn()
    } catch let error {
        if let error = error.thrownValue.object {
            withExtendedLifetime(error) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        } else {
            let jsError = JSError(message: error.description)
            withExtendedLifetime(jsError.jsObject) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        }
        return 0
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV")
fileprivate func invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ callback: Int32, _ param0: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ callback: Int32, _ param0: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV(_ resolveRef: Int32, _ rejectRef: Int32, _ callback: Int32, _ param0: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(resolveRef, rejectRef, callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV")
fileprivate func make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] (param0: consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef in
            #if arch(wasm32)
            let resolved = try await _bjs_awaitNoncopyablePromise(makeResolveClosure: {
                    JSTypedClosure<(consuming sending JSUniqueRef) -> Void>.sending($0)
                }, makeRejectClosure: {
                    JSTypedClosure<(sending JSValue) -> Void>.sending($0)
                }) { resolveRef, rejectRef in
                let param0Value = param0.bridgeJSLowerParameter()
                let callbackValue = callback.bridgeJSLowerParameter()
                invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV(resolveRef, rejectRef, callbackValue, param0Value)
            }
            return resolved
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef) {
        self.init(
            makeClosure: make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV")
@_cdecl("invoke_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV")
public func _invoke_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Int32 {
    #if arch(wasm32)
    let param0 = _BridgeJSNoncopyableBox(JSUniqueRef.bridgeJSLiftParameter(param0))
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    return _bjs_makePromise(resolve: Promise_resolve_11JSUniqueRefV, reject: Promise_reject) { () async throws(JSException) -> JSUniqueRef in
        return try await closure(param0.take())
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y")
fileprivate func invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y_extern(_ callback: Int32, _ param0: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y_extern(_ callback: Int32, _ param0: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y(_ callback: Int32, _ param0: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModules11ClosureNodeV_y")
fileprivate func make_swift_closure_TestModule_10TestModules11ClosureNodeV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModules11ClosureNodeV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModules11ClosureNodeV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModules11ClosureNodeV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModules11ClosureNodeV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming sending ClosureNode) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y(callbackValue, param0Value)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming sending ClosureNode) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming sending ClosureNode) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModules11ClosureNodeV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModules11ClosureNodeV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModules11ClosureNodeV_y")
public func _invoke_swift_closure_TestModule_10TestModules11ClosureNodeV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Void {
    #if arch(wasm32)
    let param0 = ClosureNode.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming sending ClosureNode) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y")
fileprivate func invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y_extern(_ callback: Int32, _ param0: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y_extern(_ callback: Int32, _ param0: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y(_ callback: Int32, _ param0: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y_extern(callback, param0)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y")
fileprivate func make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModules11JSUniqueRefV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming sending JSUniqueRef) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let param0Value = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y(callbackValue, param0Value)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming sending JSUniqueRef) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming sending JSUniqueRef) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModules11JSUniqueRefV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModules11JSUniqueRefV_y")
public func _invoke_swift_closure_TestModule_10TestModules11JSUniqueRefV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0: Int32) -> Void {
    #if arch(wasm32)
    let param0 = JSUniqueRef.bridgeJSLiftParameter(param0)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming sending JSUniqueRef) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModules7JSValueV_y")
fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    return invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(callback, param0Kind, param0Payload1, param0Payload2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModules7JSValueV_y")
fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModules7JSValueV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (sending JSValue) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let (param0Kind, param0Payload1, param0Payload2) = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModules7JSValueV_y(callbackValue, param0Kind, param0Payload1, param0Payload2)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (sending JSValue) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (sending JSValue) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModules7JSValueV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModules7JSValueV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModules7JSValueV_y")
public func _invoke_swift_closure_TestModule_10TestModules7JSValueV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    #if arch(wasm32)
    let param0 = JSValue.bridgeJSLiftParameter(param0Kind, param0Payload1, param0Payload2)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(sending JSValue) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y")
fileprivate func invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y_extern(_ callback: Int32, _ param0IsSome: Int32, _ param0Value: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y_extern(_ callback: Int32, _ param0IsSome: Int32, _ param0Value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y(_ callback: Int32, _ param0IsSome: Int32, _ param0Value: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y_extern(callback, param0IsSome, param0Value)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y")
fileprivate func make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModulesSq11ClosureNodeV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (consuming sending Optional<ClosureNode>) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let (param0IsSome, param0Value) = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y(callbackValue, param0IsSome, param0Value)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (consuming sending Optional<ClosureNode>) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (consuming sending Optional<ClosureNode>) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y")
public func _invoke_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0IsSome: Int32, _ param0Value: Int32) -> Void {
    #if arch(wasm32)
    let param0 = Optional<ClosureNode>.bridgeJSLiftParameter(param0IsSome, param0Value)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(consuming sending Optional<ClosureNode>) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportAsync")
@_cdecl("bjs_10TestModule_exportAsync")
public func _bjs_10TestModule_exportAsync(_ ref: Int32, _ borrowed: Int32) -> Int32 {
    #if arch(wasm32)
    let borrowed = _BridgeJSNoncopyableBox(ClosureNode.bridgeJSLiftParameter(borrowed))
    let ref = _BridgeJSNoncopyableBox(JSUniqueRef.bridgeJSLiftParameter(ref))
    return _bjs_makePromise(resolve: Promise_resolve_11JSUniqueRefV, reject: Promise_reject) {
        return await exportAsync(_: ref.take(), borrowed: borrowed.take())
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportOptionalAsync")
@_cdecl("bjs_10TestModule_exportOptionalAsync")
public func _bjs_10TestModule_exportOptionalAsync(_ nodeIsSome: Int32, _ nodeValue: Int32) -> Int32 {
    #if arch(wasm32)
    let node = _BridgeJSNoncopyableBox(Optional<ClosureNode>.bridgeJSLiftParameter(nodeIsSome, nodeValue))
    return _bjs_makePromise(resolve: Promise_resolve_Sq11ClosureNodeV, reject: Promise_reject) { () async throws(JSException) -> Optional<ClosureNode> in
        return try await exportOptionalAsync(_: node.take())
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportVoidAsync")
@_cdecl("bjs_10TestModule_exportVoidAsync")
public func _bjs_10TestModule_exportVoidAsync(_ ref: Int32) -> Int32 {
    #if arch(wasm32)
    let ref = _BridgeJSNoncopyableBox(JSUniqueRef.bridgeJSLiftParameter(ref))
    return _bjs_makePromise(resolve: Promise_resolve_y, reject: Promise_reject) {
        await exportVoidAsync(_: ref.take())
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportClosure")
@_cdecl("bjs_10TestModule_exportClosure")
public func _bjs_10TestModule_exportClosure(_ body: Int32) -> Void {
    #if arch(wasm32)
    let body = _BJS_Closure_10TestModuleK11JSUniqueRefV_11JSUniqueRefV.bridgeJSLift(body)
    exportClosure(_: body)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportAsyncClosure")
@_cdecl("bjs_10TestModule_exportAsyncClosure")
public func _bjs_10TestModule_exportAsyncClosure(_ body: Int32) -> Void {
    #if arch(wasm32)
    let body = _BJS_Closure_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV.bridgeJSLift(body)
    exportAsyncClosure(_: body)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@JSFunction func Promise_reject(_ promise: JSObject, _ value: JSValue) throws(JSException)

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "promise_reject_TestModule")
fileprivate func promise_reject_TestModule_extern(_ promise: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func promise_reject_TestModule_extern(_ promise: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func promise_reject_TestModule(_ promise: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return promise_reject_TestModule_extern(promise, valueKind, valuePayload1, valuePayload2)
}

func _$Promise_reject(_ promise: JSObject, _ value: JSValue) throws(JSException) -> Void {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let promiseValue = promise.bridgeJSLowerParameter()
    promise_reject_TestModule(promiseValue, valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() { throw error }
}

@JSFunction func Promise_resolve_11JSUniqueRefV(_ promise: JSObject, _ value: borrowing JSUniqueRef) throws(JSException)

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "promise_resolve_10TestModule_11JSUniqueRefV")
fileprivate func promise_resolve_10TestModule_11JSUniqueRefV_extern(_ promise: Int32, _ value: Int32) -> Void
#else
fileprivate func promise_resolve_10TestModule_11JSUniqueRefV_extern(_ promise: Int32, _ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func promise_resolve_10TestModule_11JSUniqueRefV(_ promise: Int32, _ value: Int32) -> Void {
    return promise_resolve_10TestModule_11JSUniqueRefV_extern(promise, value)
}

func _$Promise_resolve_11JSUniqueRefV(_ promise: JSObject, _ value: borrowing JSUniqueRef) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let promiseValue = promise.bridgeJSLowerParameter()
    promise_resolve_10TestModule_11JSUniqueRefV(promiseValue, valueValue)
    if let error = _swift_js_take_exception() { throw error }
}

@JSFunction func Promise_resolve_Sq11ClosureNodeV(_ promise: JSObject, _ value: borrowing Optional<ClosureNode>) throws(JSException)

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "promise_resolve_10TestModule_Sq11ClosureNodeV")
fileprivate func promise_resolve_10TestModule_Sq11ClosureNodeV_extern(_ promise: Int32, _ valueIsSome: Int32, _ valueValue: Int32) -> Void
#else
fileprivate func promise_resolve_10TestModule_Sq11ClosureNodeV_extern(_ promise: Int32, _ valueIsSome: Int32, _ valueValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func promise_resolve_10TestModule_Sq11ClosureNodeV(_ promise: Int32, _ valueIsSome: Int32, _ valueValue: Int32) -> Void {
    return promise_resolve_10TestModule_Sq11ClosureNodeV_extern(promise, valueIsSome, valueValue)
}

func _$Promise_resolve_Sq11ClosureNodeV(_ promise: JSObject, _ value: borrowing Optional<ClosureNode>) throws(JSException) -> Void {
    let (valueIsSome, valueValue) = value.bridgeJSLowerParameter()
    let promiseValue = promise.bridgeJSLowerParameter()
    promise_resolve_10TestModule_Sq11ClosureNodeV(promiseValue, valueIsSome, valueValue)
    if let error = _swift_js_take_exception() { throw error }
}

@JSFunction func Promise_resolve_y(_ promise: JSObject) throws(JSException)

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "promise_resolve_10TestModule_y")
fileprivate func promise_resolve_10TestModule_y_extern(_ promise: Int32) -> Void
#else
fileprivate func promise_resolve_10TestModule_y_extern(_ promise: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func promise_resolve_10TestModule_y(_ promise: Int32) -> Void {
    return promise_resolve_10TestModule_y_extern(promise)
}

func _$Promise_resolve_y(_ promise: JSObject) throws(JSException) -> Void {
    let promiseValue = promise.bridgeJSLowerParameter()
    promise_resolve_10TestModule_y(promiseValue)
    if let error = _swift_js_take_exception() { throw error }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importAsync")
fileprivate func bjs_importAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32) -> Void
#else
fileprivate func bjs_importAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importAsync(_ resolveRef: Int32, _ rejectRef: Int32) -> Void {
    return bjs_importAsync_extern(resolveRef, rejectRef)
}

func _$importAsync() async throws(JSException) -> JSUniqueRef {
    let resolved = try await _bjs_awaitNoncopyablePromise(makeResolveClosure: {
            JSTypedClosure<(consuming sending JSUniqueRef) -> Void>.sending($0)
        }, makeRejectClosure: {
            JSTypedClosure<(sending JSValue) -> Void>.sending($0)
        }) { resolveRef, rejectRef in
        bjs_importAsync(resolveRef, rejectRef)
    }
    return resolved
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importOptionalAsync")
fileprivate func bjs_importOptionalAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32) -> Void
#else
fileprivate func bjs_importOptionalAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importOptionalAsync(_ resolveRef: Int32, _ rejectRef: Int32) -> Void {
    return bjs_importOptionalAsync_extern(resolveRef, rejectRef)
}

func _$importOptionalAsync() async throws(JSException) -> Optional<ClosureNode> {
    let resolved = try await _bjs_awaitNoncopyablePromise(makeResolveClosure: {
            JSTypedClosure<(consuming sending Optional<ClosureNode>) -> Void>.sending($0)
        }, makeRejectClosure: {
            JSTypedClosure<(sending JSValue) -> Void>.sending($0)
        }) { resolveRef, rejectRef in
        bjs_importOptionalAsync(resolveRef, rejectRef)
    }
    return resolved
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importBorrowingClosure")
fileprivate func bjs_importBorrowingClosure_extern(_ body: Int32) -> Void
#else
fileprivate func bjs_importBorrowingClosure_extern(_ body: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importBorrowingClosure(_ body: Int32) -> Void {
    return bjs_importBorrowingClosure_extern(body)
}

func _$importBorrowingClosure(_ body: JSTypedClosure<(borrowing JSUniqueRef) -> Void>) throws(JSException) -> Void {
    let bodyFuncRef = body.bridgeJSLowerParameter()
    bjs_importBorrowingClosure(bodyFuncRef)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importConsumingClosure")
fileprivate func bjs_importConsumingClosure_extern(_ body: Int32) -> Void
#else
fileprivate func bjs_importConsumingClosure_extern(_ body: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importConsumingClosure(_ body: Int32) -> Void {
    return bjs_importConsumingClosure_extern(body)
}

func _$importConsumingClosure(_ body: JSTypedClosure<(consuming JSUniqueRef, borrowing Optional<ClosureNode>) -> Optional<ClosureNode>>) throws(JSException) -> Void {
    let bodyFuncRef = body.bridgeJSLowerParameter()
    bjs_importConsumingClosure(bodyFuncRef)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importEscapingClosure")
fileprivate func bjs_importEscapingClosure_extern(_ body: Int32) -> Void
#else
fileprivate func bjs_importEscapingClosure_extern(_ body: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importEscapingClosure(_ body: Int32) -> Void {
    return bjs_importEscapingClosure_extern(body)
}

func _$importEscapingClosure(_ body: @escaping (consuming ClosureNode) -> Void) throws(JSException) -> Void {
    let body = JSTypedClosure<(consuming ClosureNode) -> Void>(body)
    let bodyFuncRef = body.bridgeJSLowerParameter()
    withExtendedLifetime((body)) {
        bjs_importEscapingClosure(bodyFuncRef)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importReturnedClosure")
fileprivate func bjs_importReturnedClosure_extern() -> Int32
#else
fileprivate func bjs_importReturnedClosure_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importReturnedClosure() -> Int32 {
    return bjs_importReturnedClosure_extern()
}

func _$importReturnedClosure() throws(JSException) -> (borrowing ClosureNode) -> JSUniqueRef {
    let ret = bjs_importReturnedClosure()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _BJS_Closure_10TestModule11ClosureNodeV_11JSUniqueRefV.bridgeJSLift(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ClosureNode_load")
fileprivate func bjs_ClosureNode_load_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void
#else
fileprivate func bjs_ClosureNode_load_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ClosureNode_load(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void {
    return bjs_ClosureNode_load_extern(resolveRef, rejectRef, self)
}

func _$ClosureNode_load(_ self: borrowing JSUniqueRef) async throws(JSException) -> ClosureNode {
    let resolved = try await _bjs_awaitNoncopyablePromise(makeResolveClosure: {
            JSTypedClosure<(consuming sending ClosureNode) -> Void>.sending($0)
        }, makeRejectClosure: {
            JSTypedClosure<(sending JSValue) -> Void>.sending($0)
        }) { resolveRef, rejectRef in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_ClosureNode_load(resolveRef, rejectRef, selfValue)
    }
    return resolved
}