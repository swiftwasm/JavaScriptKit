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
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModulesSS_y")
fileprivate func invoke_js_callback_TestModule_10TestModulesSS_y_extern(_ callback: Int32, _ param0Word0: Int32, _ param0Word1: Int32, _ param0Word2: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModulesSS_y_extern(_ callback: Int32, _ param0Word0: Int32, _ param0Word1: Int32, _ param0Word2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModulesSS_y(_ callback: Int32, _ param0Word0: Int32, _ param0Word1: Int32, _ param0Word2: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModulesSS_y_extern(callback, param0Word0, param0Word1, param0Word2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModulesSS_y")
fileprivate func make_swift_closure_TestModule_10TestModulesSS_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModulesSS_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModulesSS_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModulesSS_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModulesSS_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (sending String) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            param0.bridgeJSWithLoweredParameter { (param0Word0, param0Word1, param0Word2) in
                let callbackValue = callback.bridgeJSLowerParameter()
                invoke_js_callback_TestModule_10TestModulesSS_y(callbackValue, param0Word0, param0Word1, param0Word2)
            }
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (sending String) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (sending String) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModulesSS_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModulesSS_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModulesSS_y")
public func _invoke_swift_closure_TestModule_10TestModulesSS_y(_ boxPtr: UnsafeMutableRawPointer, _ param0Bytes: Int32, _ param0Length: Int32) -> Void {
    #if arch(wasm32)
    let param0 = String.bridgeJSLiftParameter(param0Bytes, param0Length)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(sending String) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportNode")
@_cdecl("bjs_10TestModule_exportNode")
public func _bjs_10TestModule_exportNode(_ node: Int32) -> Int32 {
    #if arch(wasm32)
    let node = UniqueNode.bridgeJSLiftParameter(node)
    let ret = exportNode(_: node)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportOptionalNode")
@_cdecl("bjs_10TestModule_exportOptionalNode")
public func _bjs_10TestModule_exportOptionalNode(_ nodeIsSome: Int32, _ nodeValue: Int32) -> Void {
    #if arch(wasm32)
    let node = Optional<UniqueNode>.bridgeJSLiftParameter(nodeIsSome, nodeValue)
    let ret = exportOptionalNode(_: node)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportBorrowedNode")
@_cdecl("bjs_10TestModule_exportBorrowedNode")
public func _bjs_10TestModule_exportBorrowedNode(_ node: Int32) -> Void {
    #if arch(wasm32)
    let node = UniqueNode.bridgeJSLiftParameter(node)
    exportBorrowedNode(_: node)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importNode")
fileprivate func bjs_importNode_extern(_ node: Int32) -> Int32
#else
fileprivate func bjs_importNode_extern(_ node: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importNode(_ node: Int32) -> Int32 {
    return bjs_importNode_extern(node)
}

func _$importNode(_ node: borrowing UniqueNode) throws(JSException) -> UniqueNode {
    let nodeValue = node.bridgeJSLowerParameter()
    let ret = bjs_importNode(nodeValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return UniqueNode.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_init")
fileprivate func bjs_UniqueNode_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_UniqueNode_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_init(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_UniqueNode_init_extern(nameWord0, nameWord1, nameWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_named_static")
fileprivate func bjs_UniqueNode_named_static_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_UniqueNode_named_static_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_named_static(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_UniqueNode_named_static_extern(nameWord0, nameWord1, nameWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_name_get")
fileprivate func bjs_UniqueNode_name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_UniqueNode_name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_name_get(_ self: Int32) -> Int32 {
    return bjs_UniqueNode_name_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_name_set")
fileprivate func bjs_UniqueNode_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void
#else
fileprivate func bjs_UniqueNode_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_name_set(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    return bjs_UniqueNode_name_set_extern(self, newValueWord0, newValueWord1, newValueWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_parent_set")
fileprivate func bjs_UniqueNode_parent_set_extern(_ self: Int32, _ newValue: Int32) -> Void
#else
fileprivate func bjs_UniqueNode_parent_set_extern(_ self: Int32, _ newValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_parent_set(_ self: Int32, _ newValue: Int32) -> Void {
    return bjs_UniqueNode_parent_set_extern(self, newValue)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_append")
fileprivate func bjs_UniqueNode_append_extern(_ self: Int32, _ child: Int32) -> Void
#else
fileprivate func bjs_UniqueNode_append_extern(_ self: Int32, _ child: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_append(_ self: Int32, _ child: Int32) -> Void {
    return bjs_UniqueNode_append_extern(self, child)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_replace")
fileprivate func bjs_UniqueNode_replace_extern(_ self: Int32, _ old: Int32, _ newIsSome: Int32, _ newValue: Int32) -> Void
#else
fileprivate func bjs_UniqueNode_replace_extern(_ self: Int32, _ old: Int32, _ newIsSome: Int32, _ newValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_replace(_ self: Int32, _ old: Int32, _ newIsSome: Int32, _ newValue: Int32) -> Void {
    return bjs_UniqueNode_replace_extern(self, old, newIsSome, newValue)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueNode_load")
fileprivate func bjs_UniqueNode_load_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void
#else
fileprivate func bjs_UniqueNode_load_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueNode_load(_ resolveRef: Int32, _ rejectRef: Int32, _ self: Int32) -> Void {
    return bjs_UniqueNode_load_extern(resolveRef, rejectRef, self)
}

func _$UniqueNode_init(_ name: String) throws(JSException) -> JSUniqueRef {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let ret = bjs_UniqueNode_init(nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

func _$UniqueNode_named(_ name: String) throws(JSException) -> UniqueNode {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let ret = bjs_UniqueNode_named_static(nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return UniqueNode.bridgeJSLiftReturn(ret)
}

func _$UniqueNode_name_get(_ self: borrowing JSUniqueRef) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_UniqueNode_name_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$UniqueNode_name_set(_ self: borrowing JSUniqueRef, _ newValue: String) throws(JSException) -> Void {
    newValue.bridgeJSWithLoweredParameter { (newValueWord0, newValueWord1, newValueWord2) in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_UniqueNode_name_set(selfValue, newValueWord0, newValueWord1, newValueWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$UniqueNode_parent_set(_ self: borrowing JSUniqueRef, _ newValue: borrowing UniqueNode) throws(JSException) -> Void {
    let newValueValue = newValue.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_UniqueNode_parent_set(selfValue, newValueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$UniqueNode_append(_ self: borrowing JSUniqueRef, _ child: borrowing UniqueNode) throws(JSException) -> Void {
    let childValue = child.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_UniqueNode_append(selfValue, childValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$UniqueNode_replace(_ self: borrowing JSUniqueRef, _ old: borrowing UniqueNode, _ new: borrowing Optional<UniqueNode>) throws(JSException) -> Optional<UniqueNode> {
    let (newIsSome, newValue) = new.bridgeJSLowerParameter()
    let oldValue = old.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_UniqueNode_replace(selfValue, oldValue, newIsSome, newValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<UniqueNode>.bridgeJSLiftReturn()
}

func _$UniqueNode_load(_ self: borrowing JSUniqueRef) async throws(JSException) -> String {
    let resolved = try await _bjs_awaitPromise(makeResolveClosure: {
            JSTypedClosure<(sending String) -> Void>.sending($0)
        }, makeRejectClosure: {
            JSTypedClosure<(sending JSValue) -> Void>.sending($0)
        }) { resolveRef, rejectRef in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_UniqueNode_load(resolveRef, rejectRef, selfValue)
    }
    return resolved
}