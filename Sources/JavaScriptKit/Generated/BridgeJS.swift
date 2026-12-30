// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV")
fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(_ callback: Int32) -> Void
#else
fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(_ callback: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV(_ callback: Int32) -> Void {
    return invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(callback)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV")
fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV_extern(boxPtr, file, line)
}

private enum _BJS_Closure_13JavaScriptKitKSa7JSValueV_7JSValueV {
    static func bridgeJSLift(_ callbackId: Int32) -> ([JSValue]) throws(JSException) -> JSValue {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] (param0: [JSValue]) throws(JSException) -> JSValue in
            #if arch(wasm32)
            let _ = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV(callbackValue)
            if let error = _swift_js_take_exception() {
                throw error
            }
            return JSValue.bridgeJSLiftReturn()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == ([JSValue]) throws(JSException) -> JSValue {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping ([JSValue]) throws(JSException) -> JSValue) {
        self.init(
            makeClosure: make_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV")
@_cdecl("invoke_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV")
public func _invoke_swift_closure_JavaScriptKit_13JavaScriptKitKSa7JSValueV_7JSValueV(_ boxPtr: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let param0 = [JSValue].bridgeJSStackPop()
    let closure = Unmanaged<_BridgeJSTypedClosureBox<([JSValue]) throws(JSException) -> JSValue>>.fromOpaque(boxPtr).takeUnretainedValue().closure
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
        return
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_dateConstructor_get")
fileprivate func bjs_dateConstructor_get_extern() -> Int32
#else
fileprivate func bjs_dateConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_dateConstructor_get() -> Int32 {
    return bjs_dateConstructor_get_extern()
}

func _$dateConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_dateConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_arrayConstructor_get")
fileprivate func bjs_arrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_arrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_arrayConstructor_get() -> Int32 {
    return bjs_arrayConstructor_get_extern()
}

func _$arrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_arrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_errorConstructor_get")
fileprivate func bjs_errorConstructor_get_extern() -> Int32
#else
fileprivate func bjs_errorConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_errorConstructor_get() -> Int32 {
    return bjs_errorConstructor_get_extern()
}

func _$errorConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_errorConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_promiseConstructor_get")
fileprivate func bjs_promiseConstructor_get_extern() -> Int32
#else
fileprivate func bjs_promiseConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_promiseConstructor_get() -> Int32 {
    return bjs_promiseConstructor_get_extern()
}

func _$promiseConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_promiseConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int8ArrayConstructor_get")
fileprivate func bjs_int8ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int8ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int8ArrayConstructor_get() -> Int32 {
    return bjs_int8ArrayConstructor_get_extern()
}

func _$int8ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int8ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint8ArrayConstructor_get")
fileprivate func bjs_uint8ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint8ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint8ArrayConstructor_get() -> Int32 {
    return bjs_uint8ArrayConstructor_get_extern()
}

func _$uint8ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint8ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint8ClampedArrayConstructor_get")
fileprivate func bjs_uint8ClampedArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint8ClampedArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint8ClampedArrayConstructor_get() -> Int32 {
    return bjs_uint8ClampedArrayConstructor_get_extern()
}

func _$uint8ClampedArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint8ClampedArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int16ArrayConstructor_get")
fileprivate func bjs_int16ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int16ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int16ArrayConstructor_get() -> Int32 {
    return bjs_int16ArrayConstructor_get_extern()
}

func _$int16ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int16ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint16ArrayConstructor_get")
fileprivate func bjs_uint16ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint16ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint16ArrayConstructor_get() -> Int32 {
    return bjs_uint16ArrayConstructor_get_extern()
}

func _$uint16ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint16ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int32ArrayConstructor_get")
fileprivate func bjs_int32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int32ArrayConstructor_get() -> Int32 {
    return bjs_int32ArrayConstructor_get_extern()
}

func _$int32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint32ArrayConstructor_get")
fileprivate func bjs_uint32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint32ArrayConstructor_get() -> Int32 {
    return bjs_uint32ArrayConstructor_get_extern()
}

func _$uint32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_float32ArrayConstructor_get")
fileprivate func bjs_float32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_float32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_float32ArrayConstructor_get() -> Int32 {
    return bjs_float32ArrayConstructor_get_extern()
}

func _$float32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_float32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_float64ArrayConstructor_get")
fileprivate func bjs_float64ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_float64ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_float64ArrayConstructor_get() -> Int32 {
    return bjs_float64ArrayConstructor_get_extern()
}

func _$float64ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_float64ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_symbolConstructor_get")
fileprivate func bjs_symbolConstructor_get_extern() -> Int32
#else
fileprivate func bjs_symbolConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_symbolConstructor_get() -> Int32 {
    return bjs_symbolConstructor_get_extern()
}

func _$symbolConstructor_get() throws(JSException) -> HostSymbolConstructor {
    let ret = bjs_symbolConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return HostSymbolConstructor.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getProperty")
fileprivate func bjs_getProperty_extern(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32) -> Void
#else
fileprivate func bjs_getProperty_extern(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getProperty(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32) -> Void {
    return bjs_getProperty_extern(object, keyWord0, keyWord1, keyWord2)
}

func _$getProperty(_ object: JSObject, _ key: String) throws(JSException) -> JSValue {
    key.bridgeJSWithLoweredParameter { (keyWord0, keyWord1, keyWord2) in
        let objectValue = object.bridgeJSLowerParameter()
        bjs_getProperty(objectValue, keyWord0, keyWord1, keyWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getKeyedProperty")
fileprivate func bjs_getKeyedProperty_extern(_ object: Int32, _ key: Int32) -> Void
#else
fileprivate func bjs_getKeyedProperty_extern(_ object: Int32, _ key: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getKeyedProperty(_ object: Int32, _ key: Int32) -> Void {
    return bjs_getKeyedProperty_extern(object, key)
}

func _$getKeyedProperty(_ object: JSObject, _ key: JSObject) throws(JSException) -> JSValue {
    let keyValue = key.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_getKeyedProperty(objectValue, keyValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getElement")
fileprivate func bjs_getElement_extern(_ object: Int32, _ index: Int32) -> Void
#else
fileprivate func bjs_getElement_extern(_ object: Int32, _ index: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getElement(_ object: Int32, _ index: Int32) -> Void {
    return bjs_getElement_extern(object, index)
}

func _$getElement(_ object: JSObject, _ index: Int32) throws(JSException) -> JSValue {
    let indexValue = index.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_getElement(objectValue, indexValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setProperty")
fileprivate func bjs_setProperty_extern(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_setProperty_extern(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setProperty(_ object: Int32, _ keyWord0: Int32, _ keyWord1: Int32, _ keyWord2: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_setProperty_extern(object, keyWord0, keyWord1, keyWord2, valueKind, valuePayload1, valuePayload2)
}

func _$setProperty(_ object: JSObject, _ key: String, _ value: JSValue) throws(JSException) -> Void {
    key.bridgeJSWithLoweredParameter { (keyWord0, keyWord1, keyWord2) in
        let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
        let objectValue = object.bridgeJSLowerParameter()
        bjs_setProperty(objectValue, keyWord0, keyWord1, keyWord2, valueKind, valuePayload1, valuePayload2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setKeyedProperty")
fileprivate func bjs_setKeyedProperty_extern(_ object: Int32, _ key: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_setKeyedProperty_extern(_ object: Int32, _ key: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setKeyedProperty(_ object: Int32, _ key: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_setKeyedProperty_extern(object, key, valueKind, valuePayload1, valuePayload2)
}

func _$setKeyedProperty(_ object: JSObject, _ key: JSObject, _ value: JSValue) throws(JSException) -> Void {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let keyValue = key.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_setKeyedProperty(objectValue, keyValue, valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setElement")
fileprivate func bjs_setElement_extern(_ object: Int32, _ index: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_setElement_extern(_ object: Int32, _ index: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setElement(_ object: Int32, _ index: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_setElement_extern(object, index, valueKind, valuePayload1, valuePayload2)
}

func _$setElement(_ object: JSObject, _ index: Int32, _ value: JSValue) throws(JSException) -> Void {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let indexValue = index.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_setElement(objectValue, indexValue, valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isInstance")
fileprivate func bjs_isInstance_extern(_ object: Int32, _ constructor: Int32) -> Int32
#else
fileprivate func bjs_isInstance_extern(_ object: Int32, _ constructor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isInstance(_ object: Int32, _ constructor: Int32) -> Int32 {
    return bjs_isInstance_extern(object, constructor)
}

func _$isInstance(_ object: JSObject, _ constructor: JSObject) throws(JSException) -> Bool {
    let constructorValue = constructor.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    let ret = bjs_isInstance(objectValue, constructorValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_strictEquals")
fileprivate func bjs_strictEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32
#else
fileprivate func bjs_strictEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_strictEquals(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    return bjs_strictEquals_extern(lhs, rhs)
}

func _$strictEquals(_ lhs: JSObject, _ rhs: JSObject) throws(JSException) -> Bool {
    let rhsValue = rhs.bridgeJSLowerParameter()
    let lhsValue = lhs.bridgeJSLowerParameter()
    let ret = bjs_strictEquals(lhsValue, rhsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_looseEquals")
fileprivate func bjs_looseEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32
#else
fileprivate func bjs_looseEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_looseEquals(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    return bjs_looseEquals_extern(lhs, rhs)
}

func _$looseEquals(_ lhs: JSObject, _ rhs: JSObject) throws(JSException) -> Bool {
    let rhsValue = rhs.bridgeJSLowerParameter()
    let lhsValue = lhs.bridgeJSLowerParameter()
    let ret = bjs_looseEquals(lhsValue, rhsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_createObject")
fileprivate func bjs_createObject_extern() -> Int32
#else
fileprivate func bjs_createObject_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_createObject() -> Int32 {
    return bjs_createObject_extern()
}

func _$createObject() throws(JSException) -> JSUniqueRef {
    let ret = bjs_createObject()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_variadic")
fileprivate func bjs_variadic_extern(_ body: Int32) -> Int32
#else
fileprivate func bjs_variadic_extern(_ body: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_variadic(_ body: Int32) -> Int32 {
    return bjs_variadic_extern(body)
}

func _$variadic(_ body: JSTypedClosure<([JSValue]) throws(JSException) -> JSValue>) throws(JSException) -> JSObject {
    let bodyFuncRef = body.bridgeJSLowerParameter()
    let ret = bjs_variadic(bodyFuncRef)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeJSString")
fileprivate func bjs_makeJSString_extern(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32
#else
fileprivate func bjs_makeJSString_extern(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeJSString(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32 {
    return bjs_makeJSString_extern(stringWord0, stringWord1, stringWord2)
}

func _$makeJSString(_ string: String) throws(JSException) -> JSObject {
    let ret0 = string.bridgeJSWithLoweredParameter { (stringWord0, stringWord1, stringWord2) in
        let ret = bjs_makeJSString(stringWord0, stringWord1, stringWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSwiftString")
fileprivate func bjs_makeSwiftString_extern(_ string: Int32) -> Int32
#else
fileprivate func bjs_makeSwiftString_extern(_ string: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSwiftString(_ string: Int32) -> Int32 {
    return bjs_makeSwiftString_extern(string)
}

func _$makeSwiftString(_ string: JSObject) throws(JSException) -> String {
    let stringValue = string.bridgeJSLowerParameter()
    let ret = bjs_makeSwiftString(stringValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeJSArray")
fileprivate func bjs_makeJSArray_extern() -> Int32
#else
fileprivate func bjs_makeJSArray_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeJSArray() -> Int32 {
    return bjs_makeJSArray_extern()
}

func _$makeJSArray(_ values: [JSValue]) throws(JSException) -> JSObject {
    let _ = values.bridgeJSLowerParameter()
    let ret = bjs_makeJSArray()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSwiftArray")
fileprivate func bjs_makeSwiftArray_extern(_ array: Int32) -> Void
#else
fileprivate func bjs_makeSwiftArray_extern(_ array: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSwiftArray(_ array: Int32) -> Void {
    return bjs_makeSwiftArray_extern(array)
}

func _$makeSwiftArray(_ array: JSObject) throws(JSException) -> [JSValue] {
    let arrayValue = array.bridgeJSLowerParameter()
    bjs_makeSwiftArray(arrayValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [JSValue].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeJSValue")
fileprivate func bjs_makeJSValue_extern(_ reference: Int32) -> Void
#else
fileprivate func bjs_makeJSValue_extern(_ reference: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeJSValue(_ reference: Int32) -> Void {
    return bjs_makeJSValue_extern(reference)
}

func _$makeJSValue(_ reference: JSObject) throws(JSException) -> JSValue {
    let referenceValue = reference.bridgeJSLowerParameter()
    bjs_makeJSValue(referenceValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_describe")
fileprivate func bjs_describe_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32
#else
fileprivate func bjs_describe_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_describe(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32 {
    return bjs_describe_extern(valueKind, valuePayload1, valuePayload2)
}

func _$describe(_ value: JSValue) throws(JSException) -> String {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let ret = bjs_describe(valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_bigIntFromParts")
fileprivate func bjs_bigIntFromParts_extern(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32
#else
fileprivate func bjs_bigIntFromParts_extern(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_bigIntFromParts(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32 {
    return bjs_bigIntFromParts_extern(lower, upper, isSigned)
}

func _$bigIntFromParts(_ lower: UInt32, _ upper: UInt32, _ isSigned: Bool) throws(JSException) -> JSUniqueRef {
    let isSignedValue = isSigned.bridgeJSLowerParameter()
    let upperValue = upper.bridgeJSLowerParameter()
    let lowerValue = lower.bridgeJSLowerParameter()
    let ret = bjs_bigIntFromParts(lowerValue, upperValue, isSignedValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSymbol")
fileprivate func bjs_makeSymbol_extern(_ descriptionKind: Int32, _ descriptionPayload1: Int32, _ descriptionPayload2: Float64) -> Void
#else
fileprivate func bjs_makeSymbol_extern(_ descriptionKind: Int32, _ descriptionPayload1: Int32, _ descriptionPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSymbol(_ descriptionKind: Int32, _ descriptionPayload1: Int32, _ descriptionPayload2: Float64) -> Void {
    return bjs_makeSymbol_extern(descriptionKind, descriptionPayload1, descriptionPayload2)
}

func _$makeSymbol(_ description: JSValue) throws(JSException) -> JSValue {
    let (descriptionKind, descriptionPayload1, descriptionPayload2) = description.bridgeJSLowerParameter()
    bjs_makeSymbol(descriptionKind, descriptionPayload1, descriptionPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setTimeout")
fileprivate func bjs_setTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Void
#else
fileprivate func bjs_setTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setTimeout(_ callback: Int32, _ milliseconds: Float64) -> Void {
    return bjs_setTimeout_extern(callback, milliseconds)
}

func _$setTimeout(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let callbackValue = callback.bridgeJSLowerParameter()
    bjs_setTimeout(callbackValue, millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setInterval")
fileprivate func bjs_setInterval_extern(_ callback: Int32, _ milliseconds: Float64) -> Void
#else
fileprivate func bjs_setInterval_extern(_ callback: Int32, _ milliseconds: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setInterval(_ callback: Int32, _ milliseconds: Float64) -> Void {
    return bjs_setInterval_extern(callback, milliseconds)
}

func _$setInterval(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let callbackValue = callback.bridgeJSLowerParameter()
    bjs_setInterval(callbackValue, millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_clearTimeout")
fileprivate func bjs_clearTimeout_extern(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void
#else
fileprivate func bjs_clearTimeout_extern(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_clearTimeout(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void {
    return bjs_clearTimeout_extern(timerKind, timerPayload1, timerPayload2)
}

func _$clearTimeout(_ timer: JSValue) throws(JSException) -> Void {
    let (timerKind, timerPayload1, timerPayload2) = timer.bridgeJSLowerParameter()
    bjs_clearTimeout(timerKind, timerPayload1, timerPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_clearInterval")
fileprivate func bjs_clearInterval_extern(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void
#else
fileprivate func bjs_clearInterval_extern(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_clearInterval(_ timerKind: Int32, _ timerPayload1: Int32, _ timerPayload2: Float64) -> Void {
    return bjs_clearInterval_extern(timerKind, timerPayload1, timerPayload2)
}

func _$clearInterval(_ timer: JSValue) throws(JSException) -> Void {
    let (timerKind, timerPayload1, timerPayload2) = timer.bridgeJSLowerParameter()
    bjs_clearInterval(timerKind, timerPayload1, timerPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostReflect_apply_static")
fileprivate func bjs_HostReflect_apply_static_extern(_ function: Int32, _ thisKind: Int32, _ thisPayload1: Int32, _ thisPayload2: Float64) -> Void
#else
fileprivate func bjs_HostReflect_apply_static_extern(_ function: Int32, _ thisKind: Int32, _ thisPayload1: Int32, _ thisPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostReflect_apply_static(_ function: Int32, _ thisKind: Int32, _ thisPayload1: Int32, _ thisPayload2: Float64) -> Void {
    return bjs_HostReflect_apply_static_extern(function, thisKind, thisPayload1, thisPayload2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostReflect_construct_static")
fileprivate func bjs_HostReflect_construct_static_extern(_ constructor: Int32) -> Int32
#else
fileprivate func bjs_HostReflect_construct_static_extern(_ constructor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostReflect_construct_static(_ constructor: Int32) -> Int32 {
    return bjs_HostReflect_construct_static_extern(constructor)
}

func _$HostReflect_apply(_ function: JSObject, _ this: JSValue, _ arguments: [JSValue]) throws(JSException) -> JSValue {
    let _ = arguments.bridgeJSLowerParameter()
    let (thisKind, thisPayload1, thisPayload2) = this.bridgeJSLowerParameter()
    let functionValue = function.bridgeJSLowerParameter()
    bjs_HostReflect_apply_static(functionValue, thisKind, thisPayload1, thisPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostReflect_construct(_ constructor: JSObject, _ arguments: [JSValue]) throws(JSException) -> JSObject {
    let _ = arguments.bridgeJSLowerParameter()
    let constructorValue = constructor.bridgeJSLowerParameter()
    let ret = bjs_HostReflect_construct_static(constructorValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostObject_keys_static")
fileprivate func bjs_HostObject_keys_static_extern(_ object: Int32) -> Void
#else
fileprivate func bjs_HostObject_keys_static_extern(_ object: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostObject_keys_static(_ object: Int32) -> Void {
    return bjs_HostObject_keys_static_extern(object)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostObject_toString")
fileprivate func bjs_HostObject_toString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostObject_toString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostObject_toString(_ self: Int32) -> Int32 {
    return bjs_HostObject_toString_extern(self)
}

func _$HostObject_keys(_ object: JSObject) throws(JSException) -> [String] {
    let objectValue = object.bridgeJSLowerParameter()
    bjs_HostObject_keys_static(objectValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [String].bridgeJSLiftReturn()
}

func _$HostObject_toString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostObject_toString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_asyncIterator_get")
fileprivate func bjs_HostSymbolConstructor_asyncIterator_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_asyncIterator_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_asyncIterator_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_asyncIterator_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_hasInstance_get")
fileprivate func bjs_HostSymbolConstructor_hasInstance_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_hasInstance_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_hasInstance_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_hasInstance_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_isConcatSpreadable_get")
fileprivate func bjs_HostSymbolConstructor_isConcatSpreadable_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_isConcatSpreadable_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_isConcatSpreadable_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_isConcatSpreadable_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_iterator_get")
fileprivate func bjs_HostSymbolConstructor_iterator_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_iterator_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_iterator_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_iterator_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_match_get")
fileprivate func bjs_HostSymbolConstructor_match_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_match_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_match_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_match_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_matchAll_get")
fileprivate func bjs_HostSymbolConstructor_matchAll_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_matchAll_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_matchAll_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_matchAll_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_replace_get")
fileprivate func bjs_HostSymbolConstructor_replace_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_replace_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_replace_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_replace_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_search_get")
fileprivate func bjs_HostSymbolConstructor_search_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_search_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_search_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_search_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_species_get")
fileprivate func bjs_HostSymbolConstructor_species_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_species_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_species_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_species_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_split_get")
fileprivate func bjs_HostSymbolConstructor_split_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_split_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_split_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_split_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_toPrimitive_get")
fileprivate func bjs_HostSymbolConstructor_toPrimitive_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_toPrimitive_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_toPrimitive_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_toPrimitive_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_toStringTag_get")
fileprivate func bjs_HostSymbolConstructor_toStringTag_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_toStringTag_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_toStringTag_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_toStringTag_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_unscopables_get")
fileprivate func bjs_HostSymbolConstructor_unscopables_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_unscopables_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_unscopables_get(_ self: Int32) -> Void {
    return bjs_HostSymbolConstructor_unscopables_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_symbol")
fileprivate func bjs_HostSymbolConstructor_symbol_extern(_ self: Int32, _ keyKind: Int32, _ keyPayload1: Int32, _ keyPayload2: Float64) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_symbol_extern(_ self: Int32, _ keyKind: Int32, _ keyPayload1: Int32, _ keyPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_symbol(_ self: Int32, _ keyKind: Int32, _ keyPayload1: Int32, _ keyPayload2: Float64) -> Void {
    return bjs_HostSymbolConstructor_symbol_extern(self, keyKind, keyPayload1, keyPayload2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostSymbolConstructor_keyFor")
fileprivate func bjs_HostSymbolConstructor_keyFor_extern(_ self: Int32, _ symbolKind: Int32, _ symbolPayload1: Int32, _ symbolPayload2: Float64) -> Void
#else
fileprivate func bjs_HostSymbolConstructor_keyFor_extern(_ self: Int32, _ symbolKind: Int32, _ symbolPayload1: Int32, _ symbolPayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSymbolConstructor_keyFor(_ self: Int32, _ symbolKind: Int32, _ symbolPayload1: Int32, _ symbolPayload2: Float64) -> Void {
    return bjs_HostSymbolConstructor_keyFor_extern(self, symbolKind, symbolPayload1, symbolPayload2)
}

func _$HostSymbolConstructor_asyncIterator_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_asyncIterator_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_hasInstance_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_hasInstance_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_isConcatSpreadable_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_isConcatSpreadable_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_iterator_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_iterator_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_match_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_match_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_matchAll_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_matchAll_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_replace_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_replace_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_search_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_search_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_species_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_species_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_split_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_split_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_toPrimitive_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_toPrimitive_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_toStringTag_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_toStringTag_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_unscopables_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_unscopables_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_symbol(_ self: JSObject, _ key: JSValue) throws(JSException) -> JSValue {
    let (keyKind, keyPayload1, keyPayload2) = key.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_symbol(selfValue, keyKind, keyPayload1, keyPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostSymbolConstructor_keyFor(_ self: JSObject, _ symbol: JSValue) throws(JSException) -> JSValue {
    let (symbolKind, symbolPayload1, symbolPayload2) = symbol.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostSymbolConstructor_keyFor(selfValue, symbolKind, symbolPayload1, symbolPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostBigInt_asIntN_static")
fileprivate func bjs_HostBigInt_asIntN_static_extern(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_HostBigInt_asIntN_static_extern(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostBigInt_asIntN_static(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_HostBigInt_asIntN_static_extern(bits, valueKind, valuePayload1, valuePayload2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostBigInt_asUintN_static")
fileprivate func bjs_HostBigInt_asUintN_static_extern(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_HostBigInt_asUintN_static_extern(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostBigInt_asUintN_static(_ bits: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_HostBigInt_asUintN_static_extern(bits, valueKind, valuePayload1, valuePayload2)
}

func _$HostBigInt_asIntN(_ bits: Int, _ value: JSValue) throws(JSException) -> JSValue {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let bitsValue = bits.bridgeJSLowerParameter()
    bjs_HostBigInt_asIntN_static(bitsValue, valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostBigInt_asUintN(_ bits: Int, _ value: JSValue) throws(JSException) -> JSValue {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let bitsValue = bits.bridgeJSLowerParameter()
    bjs_HostBigInt_asUintN_static(bitsValue, valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_init")
fileprivate func bjs_HostDate_init_extern(_ milliseconds: Float64) -> Int32
#else
fileprivate func bjs_HostDate_init_extern(_ milliseconds: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_init(_ milliseconds: Float64) -> Int32 {
    return bjs_HostDate_init_extern(milliseconds)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_now_static")
fileprivate func bjs_HostDate_now_static_extern() -> Float64
#else
fileprivate func bjs_HostDate_now_static_extern() -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_now_static() -> Float64 {
    return bjs_HostDate_now_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getFullYear")
fileprivate func bjs_HostDate_getFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getFullYear(_ self: Int32) -> Float64 {
    return bjs_HostDate_getFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setFullYear")
fileprivate func bjs_HostDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMonth")
fileprivate func bjs_HostDate_getMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMonth(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMonth")
fileprivate func bjs_HostDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getDate")
fileprivate func bjs_HostDate_getDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getDate(_ self: Int32) -> Float64 {
    return bjs_HostDate_getDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setDate")
fileprivate func bjs_HostDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getDay")
fileprivate func bjs_HostDate_getDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getDay(_ self: Int32) -> Float64 {
    return bjs_HostDate_getDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getHours")
fileprivate func bjs_HostDate_getHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getHours(_ self: Int32) -> Float64 {
    return bjs_HostDate_getHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setHours")
fileprivate func bjs_HostDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMinutes")
fileprivate func bjs_HostDate_getMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMinutes(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMinutes")
fileprivate func bjs_HostDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getSeconds")
fileprivate func bjs_HostDate_getSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getSeconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setSeconds")
fileprivate func bjs_HostDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMilliseconds")
fileprivate func bjs_HostDate_getMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMilliseconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMilliseconds")
fileprivate func bjs_HostDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCFullYear")
fileprivate func bjs_HostDate_getUTCFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCFullYear(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCFullYear")
fileprivate func bjs_HostDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMonth")
fileprivate func bjs_HostDate_getUTCMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMonth(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMonth")
fileprivate func bjs_HostDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCDate")
fileprivate func bjs_HostDate_getUTCDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCDate(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCDate")
fileprivate func bjs_HostDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCDay")
fileprivate func bjs_HostDate_getUTCDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCDay(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCHours")
fileprivate func bjs_HostDate_getUTCHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCHours(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCHours")
fileprivate func bjs_HostDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMinutes")
fileprivate func bjs_HostDate_getUTCMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMinutes(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMinutes")
fileprivate func bjs_HostDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCSeconds")
fileprivate func bjs_HostDate_getUTCSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCSeconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCSeconds")
fileprivate func bjs_HostDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMilliseconds")
fileprivate func bjs_HostDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMilliseconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMilliseconds")
fileprivate func bjs_HostDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getTimezoneOffset")
fileprivate func bjs_HostDate_getTimezoneOffset_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getTimezoneOffset_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getTimezoneOffset(_ self: Int32) -> Float64 {
    return bjs_HostDate_getTimezoneOffset_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toISOString")
fileprivate func bjs_HostDate_toISOString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toISOString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toISOString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toISOString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toLocaleDateString")
fileprivate func bjs_HostDate_toLocaleDateString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toLocaleDateString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toLocaleDateString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toLocaleDateString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toLocaleTimeString")
fileprivate func bjs_HostDate_toLocaleTimeString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toLocaleTimeString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toLocaleTimeString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toLocaleTimeString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toUTCString")
fileprivate func bjs_HostDate_toUTCString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toUTCString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toUTCString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toUTCString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_valueOf")
fileprivate func bjs_HostDate_valueOf_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_valueOf_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_valueOf(_ self: Int32) -> Float64 {
    return bjs_HostDate_valueOf_extern(self)
}

func _$HostDate_init(_ milliseconds: Double) throws(JSException) -> JSObject {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let ret = bjs_HostDate_init(millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostDate_now() throws(JSException) -> Double {
    let ret = bjs_HostDate_now_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getUTCHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getTimezoneOffset(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getTimezoneOffset(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_toISOString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toISOString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toLocaleDateString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toLocaleDateString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toLocaleTimeString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toLocaleTimeString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toUTCString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toUTCString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_valueOf(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_valueOf(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_isArray_static")
fileprivate func bjs_HostArray_isArray_static_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_HostArray_isArray_static_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_isArray_static(_ value: Int32) -> Int32 {
    return bjs_HostArray_isArray_static_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_length_get")
fileprivate func bjs_HostArray_length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostArray_length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_length_get(_ self: Int32) -> Float64 {
    return bjs_HostArray_length_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_hasOwnProperty")
fileprivate func bjs_HostArray_hasOwnProperty_extern(_ self: Int32, _ index: Int32) -> Int32
#else
fileprivate func bjs_HostArray_hasOwnProperty_extern(_ self: Int32, _ index: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_hasOwnProperty(_ self: Int32, _ index: Int32) -> Int32 {
    return bjs_HostArray_hasOwnProperty_extern(self, index)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_filter")
fileprivate func bjs_HostArray_filter_extern(_ self: Int32, _ callback: Int32) -> Int32
#else
fileprivate func bjs_HostArray_filter_extern(_ self: Int32, _ callback: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_filter(_ self: Int32, _ callback: Int32) -> Int32 {
    return bjs_HostArray_filter_extern(self, callback)
}

func _$HostArray_isArray(_ value: JSObject) throws(JSException) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_HostArray_isArray_static(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

func _$HostArray_length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostArray_length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostArray_hasOwnProperty(_ self: JSObject, _ index: Int) throws(JSException) -> Bool {
    let indexValue = index.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostArray_hasOwnProperty(selfValue, indexValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

func _$HostArray_filter(_ self: JSObject, _ callback: JSObject) throws(JSException) -> JSObject {
    let callbackValue = callback.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostArray_filter(selfValue, callbackValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostTypedArray_byteLength_get")
fileprivate func bjs_HostTypedArray_byteLength_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostTypedArray_byteLength_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostTypedArray_byteLength_get(_ self: Int32) -> Float64 {
    return bjs_HostTypedArray_byteLength_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostTypedArray_length_get")
fileprivate func bjs_HostTypedArray_length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostTypedArray_length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostTypedArray_length_get(_ self: Int32) -> Float64 {
    return bjs_HostTypedArray_length_get_extern(self)
}

func _$HostTypedArray_byteLength_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostTypedArray_byteLength_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostTypedArray_length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostTypedArray_length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_init")
fileprivate func bjs_HostError_init_extern(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32
#else
fileprivate func bjs_HostError_init_extern(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_init(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32 {
    return bjs_HostError_init_extern(messageWord0, messageWord1, messageWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_stack_get")
fileprivate func bjs_HostError_stack_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_HostError_stack_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_stack_get(_ self: Int32) -> Void {
    return bjs_HostError_stack_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_message_get")
fileprivate func bjs_HostError_message_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostError_message_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_message_get(_ self: Int32) -> Int32 {
    return bjs_HostError_message_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_name_get")
fileprivate func bjs_HostError_name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostError_name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_name_get(_ self: Int32) -> Int32 {
    return bjs_HostError_name_get_extern(self)
}

func _$HostError_init(_ message: String) throws(JSException) -> JSObject {
    let ret0 = message.bridgeJSWithLoweredParameter { (messageWord0, messageWord1, messageWord2) in
        let ret = bjs_HostError_init(messageWord0, messageWord1, messageWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostError_stack_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostError_stack_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

func _$HostError_message_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostError_message_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostError_name_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostError_name_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_init")
fileprivate func bjs_HostPromise_init_extern(_ executor: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_init_extern(_ executor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_init(_ executor: Int32) -> Int32 {
    return bjs_HostPromise_init_extern(executor)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_resolve_static")
fileprivate func bjs_HostPromise_resolve_static_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32
#else
fileprivate func bjs_HostPromise_resolve_static_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_resolve_static(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Int32 {
    return bjs_HostPromise_resolve_static_extern(valueKind, valuePayload1, valuePayload2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_reject_static")
fileprivate func bjs_HostPromise_reject_static_extern(_ reasonKind: Int32, _ reasonPayload1: Int32, _ reasonPayload2: Float64) -> Int32
#else
fileprivate func bjs_HostPromise_reject_static_extern(_ reasonKind: Int32, _ reasonPayload1: Int32, _ reasonPayload2: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_reject_static(_ reasonKind: Int32, _ reasonPayload1: Int32, _ reasonPayload2: Float64) -> Int32 {
    return bjs_HostPromise_reject_static_extern(reasonKind, reasonPayload1, reasonPayload2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_then")
fileprivate func bjs_HostPromise_then_extern(_ self: Int32, _ success: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_then_extern(_ self: Int32, _ success: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_then(_ self: Int32, _ success: Int32) -> Int32 {
    return bjs_HostPromise_then_extern(self, success)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_thenEither")
fileprivate func bjs_HostPromise_thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_thenEither(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    return bjs_HostPromise_thenEither_extern(self, success, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_onFailure")
fileprivate func bjs_HostPromise_onFailure_extern(_ self: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_onFailure_extern(_ self: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_onFailure(_ self: Int32, _ failure: Int32) -> Int32 {
    return bjs_HostPromise_onFailure_extern(self, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_finally")
fileprivate func bjs_HostPromise_finally_extern(_ self: Int32, _ body: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_finally_extern(_ self: Int32, _ body: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_finally(_ self: Int32, _ body: Int32) -> Int32 {
    return bjs_HostPromise_finally_extern(self, body)
}

func _$HostPromise_init(_ executor: JSObject) throws(JSException) -> JSObject {
    let executorValue = executor.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_init(executorValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_resolve(_ value: JSValue) throws(JSException) -> JSObject {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_resolve_static(valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_reject(_ reason: JSValue) throws(JSException) -> JSObject {
    let (reasonKind, reasonPayload1, reasonPayload2) = reason.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_reject_static(reasonKind, reasonPayload1, reasonPayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_then(_ self: JSObject, _ success: JSObject) throws(JSException) -> JSObject {
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_then(selfValue, successValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_thenEither(_ self: JSObject, _ success: JSObject, _ failure: JSObject) throws(JSException) -> JSObject {
    let failureValue = failure.bridgeJSLowerParameter()
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_thenEither(selfValue, successValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_onFailure(_ self: JSObject, _ failure: JSObject) throws(JSException) -> JSObject {
    let failureValue = failure.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_onFailure(selfValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_finally(_ self: JSObject, _ body: JSObject) throws(JSException) -> JSObject {
    let bodyValue = body.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_finally(selfValue, bodyValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}