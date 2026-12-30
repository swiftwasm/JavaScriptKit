// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    const textEncoder = new TextEncoder("utf-8");
    let strStack = [];
    let i32Stack = [];
    let i64Stack = [];
    let f32Stack = [];
    let f64Stack = [];
    let taStack = [];
    let bjs = null;

    let _exports = null;
    const __bjs_arrayCodecCache = new WeakMap();
    function __bjs_arrayCodec(elementCodec) {
        let codec = __bjs_arrayCodecCache.get(elementCodec);
        if (codec !== undefined) {
            return codec;
        }
        codec = {
            lower(value) {
                for (let i = 0; i < value.length; i++) {
                    elementCodec.lower(value[i]);
                }
                i32Stack.push(value.length);
            },
            lift() {
                const count = i32Stack.pop();
                if (count === -1) {
                    return taStack.pop();
                }
                const result = new Array(count);
                for (let i = count - 1; i >= 0; i--) {
                    result[i] = elementCodec.lift();
                }
                return result;
            },
        };
        __bjs_arrayCodecCache.set(elementCodec, codec);
        return codec;
    }
    const __bjs_optionalCodecCache = new WeakMap();
    const __bjs_optionalCodecUndefinedOrCache = new WeakMap();
    function __bjs_optionalCodec(elementCodec, isUndefinedOr = false) {
        const cache = isUndefinedOr ? __bjs_optionalCodecUndefinedOrCache : __bjs_optionalCodecCache;
        let codec = cache.get(elementCodec);
        if (codec !== undefined) {
            return codec;
        }
        codec = {
            lower(value) {
                const isSome = isUndefinedOr ? value !== undefined : value != null;
                if (isSome) {
                    elementCodec.lower(value);
                    i32Stack.push(1);
                } else {
                    i32Stack.push(0);
                }
            },
            lift() {
                if (i32Stack.pop() === 0) {
                    return isUndefinedOr ? undefined : null;
                }
                return elementCodec.lift();
            },
        };
        cache.set(elementCodec, codec);
        return codec;
    }
    const __bjs_dictCodecCache = new WeakMap();
    function __bjs_dictCodec(valueCodec) {
        let codec = __bjs_dictCodecCache.get(valueCodec);
        if (codec !== undefined) {
            return codec;
        }
        codec = {
            lower(value) {
                const keys = Object.keys(value);
                for (let i = 0; i < keys.length; i++) {
                    __bjs_stringCodec.lower(keys[i]);
                    valueCodec.lower(value[keys[i]]);
                }
                i32Stack.push(keys.length);
            },
            lift() {
                const count = i32Stack.pop();
                const result = {};
                for (let i = 0; i < count; i++) {
                    const value = valueCodec.lift();
                    const key = __bjs_stringCodec.lift();
                    result[key] = value;
                }
                return result;
            },
        };
        __bjs_dictCodecCache.set(valueCodec, codec);
        return codec;
    }

    const __bjs_stringCodec = {
        lower: (v) => {
            const bytes = textEncoder.encode(v);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            return string;
        },
    };
    const __bjs_primitiveCodecs = {
        Bool: {
            lower: (v) => {
                i32Stack.push(v ? 1 : 0);
            },
            lift: () => {
                const bool = i32Stack.pop() !== 0;
                return bool;
            },
        },
        Int: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop();
                return int;
            },
        },
        Int8: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop();
                return int;
            },
        },
        UInt8: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop() >>> 0;
                return int;
            },
        },
        Int16: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop();
                return int;
            },
        },
        UInt16: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop() >>> 0;
                return int;
            },
        },
        Int32: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop();
                return int;
            },
        },
        UInt32: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop() >>> 0;
                return int;
            },
        },
        UInt: {
            lower: (v) => {
                i32Stack.push((v | 0));
            },
            lift: () => {
                const int = i32Stack.pop() >>> 0;
                return int;
            },
        },
        Int64: {
            lower: (v) => {
                i64Stack.push(v);
            },
            lift: () => {
                const int = i64Stack.pop();
                return int;
            },
        },
        UInt64: {
            lower: (v) => {
                i64Stack.push(v);
            },
            lift: () => {
                const int = BigInt.asUintN(64, i64Stack.pop());
                return int;
            },
        },
        Float: {
            lower: (v) => {
                f32Stack.push(Math.fround(v));
            },
            lift: () => {
                const f32 = f32Stack.pop();
                return f32;
            },
        },
        Double: {
            lower: (v) => {
                f64Stack.push(v);
            },
            lift: () => {
                const f64 = f64Stack.pop();
                return f64;
            },
        },
        String: __bjs_stringCodec,
        JSValue: {
            lower: (v) => {
                const [vKind, vPayload1, vPayload2] = __bjs_jsValueLower(v);
                i32Stack.push(vKind);
                i32Stack.push(vPayload1);
                f64Stack.push(vPayload2);
            },
            lift: () => {
                const jsValuePayload2 = f64Stack.pop();
                const jsValuePayload1 = i32Stack.pop();
                const jsValueKind = i32Stack.pop();
                const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                return jsValue;
            },
        },
    };

    function __bjs_jsValueLower(value) {
        let kind;
        let payload1;
        let payload2;
        if (value === null) {
            kind = 4;
            payload1 = 0;
            payload2 = 0;
        } else {
            switch (typeof value) {
                case "boolean":
                    kind = 0;
                    payload1 = value ? 1 : 0;
                    payload2 = 0;
                    break;
                case "number":
                    kind = 2;
                    payload1 = 0;
                    payload2 = value;
                    break;
                case "string":
                    kind = 1;
                    payload1 = swift.memory.retain(value);
                    payload2 = 0;
                    break;
                case "undefined":
                    kind = 5;
                    payload1 = 0;
                    payload2 = 0;
                    break;
                case "object":
                    kind = 3;
                    payload1 = swift.memory.retain(value);
                    payload2 = 0;
                    break;
                case "function":
                    kind = 3;
                    payload1 = swift.memory.retain(value);
                    payload2 = 0;
                    break;
                case "symbol":
                    kind = 7;
                    payload1 = swift.memory.retain(value);
                    payload2 = 0;
                    break;
                case "bigint":
                    kind = 8;
                    payload1 = swift.memory.retain(value);
                    payload2 = 0;
                    break;
                default:
                    throw new TypeError("Unsupported JSValue type");
            }
        }
        return [kind, payload1, payload2];
    }
    function __bjs_jsValueLift(kind, payload1, payload2) {
        let jsValue;
        switch (kind) {
            case 0:
                jsValue = payload1 !== 0;
                break;
            case 1:
                jsValue = swift.memory.getObject(payload1);
                break;
            case 2:
                jsValue = payload2;
                break;
            case 3:
                jsValue = swift.memory.getObject(payload1);
                break;
            case 4:
                jsValue = null;
                break;
            case 5:
                jsValue = undefined;
                break;
            case 7:
                jsValue = swift.memory.getObject(payload1);
                break;
            case 8:
                jsValue = swift.memory.getObject(payload1);
                break;
            default:
                throw new TypeError("Unsupported JSValue kind " + kind);
        }
        return jsValue;
    }
    function __bjs_jsValueTake(kind, payload1, payload2) {
        const value = __bjs_jsValueLift(kind, payload1, payload2);
        if (kind === 1 || kind === 3 || kind === 7 || kind === 8) {
            swift.memory.release(payload1);
        }
        return value;
    }

    const __bjs_codec_Array_JSValue = __bjs_arrayCodec(__bjs_primitiveCodecs.JSValue);
    const __bjs_codec_Optional_Array_JSValue = __bjs_optionalCodec(__bjs_codec_Array_JSValue);


    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            const imports = options.getImports(importsContext);
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_JSValueHolder_wrap"] = function(pointer) {
                const obj = _exports['JSValueHolder'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_jsEchoJSValue"] = function bjs_jsEchoJSValue(valueKind, valuePayload1, valuePayload2) {
                try {
                    const jsValue = __bjs_jsValueLift(valueKind, valuePayload1, valuePayload2);
                    let ret = imports.jsEchoJSValue(jsValue);
                    const [retKind, retPayload1, retPayload2] = __bjs_jsValueLower(ret);
                    i32Stack.push(retKind);
                    i32Stack.push(retPayload1);
                    f64Stack.push(retPayload2);
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_jsEchoJSValueArray"] = function bjs_jsEchoJSValueArray() {
                try {
                    const arrayResult = __bjs_codec_Array_JSValue.lift();
                    let ret = imports.jsEchoJSValueArray(arrayResult);
                    __bjs_codec_Array_JSValue.lower(ret);
                } catch (error) {
                    setException(error);
                }
            }
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;

            setException = (error) => {
                instance.exports._swift_js_exception.value = swift.memory.retain(error)
            }
        },
        /** @param {WebAssembly.Instance} instance */
        createExports: (instance) => {
            const js = swift.memory.heap;
            const swiftHeapObjectFinalizationRegistry = (typeof FinalizationRegistry === "undefined") ? { register: () => {}, unregister: () => {} } : new FinalizationRegistry((state) => {
                if (state.hasReleased) {
                    return;
                }
                state.hasReleased = true;
                state.identityMap?.delete(state.pointer);
                state.deinit(state.pointer);
            });

            /// Represents a Swift heap object like a class instance or an actor instance.
            class SwiftHeapObject {
                static __wrap(pointer, deinit, prototype, identityCache) {
                    pointer = pointer >>> 0;
                    const makeFresh = (identityMap) => {
                        const obj = Object.create(prototype);
                        const state = { pointer, deinit, hasReleased: false, identityMap };
                        obj.pointer = pointer;
                        obj.__swiftHeapObjectState = state;
                        swiftHeapObjectFinalizationRegistry.register(obj, state, state);
                        if (identityMap) {
                            identityMap.set(pointer, new WeakRef(obj));
                        }
                        return obj;
                    };

                    if (!identityCache) {
                        return makeFresh(null);
                    }

                    const cached = identityCache.get(pointer)?.deref();
                    if (cached && !cached.__swiftHeapObjectState.hasReleased) {
                        deinit(pointer);
                        return cached;
                    }
                    if (identityCache.has(pointer)) {
                        identityCache.delete(pointer);
                    }

                    return makeFresh(identityCache);
                }

                release() {
                    const state = this.__swiftHeapObjectState;
                    if (state.hasReleased) {
                        return;
                    }
                    state.hasReleased = true;
                    swiftHeapObjectFinalizationRegistry.unregister(state);
                    state.identityMap?.delete(state.pointer);
                    state.deinit(state.pointer);
                }
            }
            class JSValueHolder extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_JSValueHolder_deinit, JSValueHolder.prototype, null);
                }

                constructor(value, optionalValue) {
                    const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                    const isSome = optionalValue != null;
                    let result, result1, result2;
                    if (isSome) {
                        const [optionalValueKind, optionalValuePayload1, optionalValuePayload2] = __bjs_jsValueLower(optionalValue);
                        result = optionalValueKind;
                        result1 = optionalValuePayload1;
                        result2 = optionalValuePayload2;
                    } else {
                        result = 0;
                        result1 = 0;
                        result2 = 0.0;
                    }
                    const ret = instance.exports.bjs_JSValueHolder_init(valueKind, valuePayload1, valuePayload2, +isSome, result, result1, result2);
                    return JSValueHolder.__construct(ret);
                }
                update(value, optionalValue) {
                    const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                    const isSome = optionalValue != null;
                    let result, result1, result2;
                    if (isSome) {
                        const [optionalValueKind, optionalValuePayload1, optionalValuePayload2] = __bjs_jsValueLower(optionalValue);
                        result = optionalValueKind;
                        result1 = optionalValuePayload1;
                        result2 = optionalValuePayload2;
                    } else {
                        result = 0;
                        result1 = 0;
                        result2 = 0.0;
                    }
                    instance.exports.bjs_JSValueHolder_update(this.pointer, valueKind, valuePayload1, valuePayload2, +isSome, result, result1, result2);
                }
                echo(value) {
                    const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                    instance.exports.bjs_JSValueHolder_echo(this.pointer, valueKind, valuePayload1, valuePayload2);
                    const jsValuePayload2 = f64Stack.pop();
                    const jsValuePayload1 = i32Stack.pop();
                    const jsValueKind = i32Stack.pop();
                    const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                    return jsValue;
                }
                echoOptional(value) {
                    const isSome = value != null;
                    let result, result1, result2;
                    if (isSome) {
                        const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                        result = valueKind;
                        result1 = valuePayload1;
                        result2 = valuePayload2;
                    } else {
                        result = 0;
                        result1 = 0;
                        result2 = 0.0;
                    }
                    instance.exports.bjs_JSValueHolder_echoOptional(this.pointer, +isSome, result, result1, result2);
                    const isSome1 = i32Stack.pop();
                    let optResult;
                    if (isSome1) {
                        const jsValuePayload2 = f64Stack.pop();
                        const jsValuePayload1 = i32Stack.pop();
                        const jsValueKind = i32Stack.pop();
                        const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                        optResult = jsValue;
                    } else {
                        optResult = null;
                    }
                    return optResult;
                }
                get value() {
                    instance.exports.bjs_JSValueHolder_value_get(this.pointer);
                    const jsValuePayload2 = f64Stack.pop();
                    const jsValuePayload1 = i32Stack.pop();
                    const jsValueKind = i32Stack.pop();
                    const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                    return jsValue;
                }
                set value(value) {
                    const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                    instance.exports.bjs_JSValueHolder_value_set(this.pointer, valueKind, valuePayload1, valuePayload2);
                }
                get optionalValue() {
                    instance.exports.bjs_JSValueHolder_optionalValue_get(this.pointer);
                    const isSome = i32Stack.pop();
                    let optResult;
                    if (isSome) {
                        const jsValuePayload2 = f64Stack.pop();
                        const jsValuePayload1 = i32Stack.pop();
                        const jsValueKind = i32Stack.pop();
                        const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                        optResult = jsValue;
                    } else {
                        optResult = null;
                    }
                    return optResult;
                }
                set optionalValue(value) {
                    const isSome = value != null;
                    let result, result1, result2;
                    if (isSome) {
                        const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                        result = valueKind;
                        result1 = valuePayload1;
                        result2 = valuePayload2;
                    } else {
                        result = 0;
                        result1 = 0;
                        result2 = 0.0;
                    }
                    instance.exports.bjs_JSValueHolder_optionalValue_set(this.pointer, +isSome, result, result1, result2);
                }
            }
            const exports = {
                roundTripJSValue: function bjs_roundTripJSValue(value) {
                    const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                    instance.exports.bjs_roundTripJSValue(valueKind, valuePayload1, valuePayload2);
                    const jsValuePayload2 = f64Stack.pop();
                    const jsValuePayload1 = i32Stack.pop();
                    const jsValueKind = i32Stack.pop();
                    const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                    return jsValue;
                },
                roundTripOptionalJSValue: function bjs_roundTripOptionalJSValue(value) {
                    const isSome = value != null;
                    let result, result1, result2;
                    if (isSome) {
                        const [valueKind, valuePayload1, valuePayload2] = __bjs_jsValueLower(value);
                        result = valueKind;
                        result1 = valuePayload1;
                        result2 = valuePayload2;
                    } else {
                        result = 0;
                        result1 = 0;
                        result2 = 0.0;
                    }
                    instance.exports.bjs_roundTripOptionalJSValue(+isSome, result, result1, result2);
                    const isSome1 = i32Stack.pop();
                    let optResult;
                    if (isSome1) {
                        const jsValuePayload2 = f64Stack.pop();
                        const jsValuePayload1 = i32Stack.pop();
                        const jsValueKind = i32Stack.pop();
                        const jsValue = __bjs_jsValueTake(jsValueKind, jsValuePayload1, jsValuePayload2);
                        optResult = jsValue;
                    } else {
                        optResult = null;
                    }
                    return optResult;
                },
                roundTripJSValueArray: function bjs_roundTripJSValueArray(values) {
                    __bjs_codec_Array_JSValue.lower(values);
                    instance.exports.bjs_roundTripJSValueArray();
                    const arrayResult = __bjs_codec_Array_JSValue.lift();
                    return arrayResult;
                },
                roundTripOptionalJSValueArray: function bjs_roundTripOptionalJSValueArray(values) {
                    __bjs_codec_Optional_Array_JSValue.lower(values);
                    instance.exports.bjs_roundTripOptionalJSValueArray();
                    const optValue = __bjs_codec_Optional_Array_JSValue.lift();
                    return optValue;
                },
                JSValueHolder,
            };
            _exports = exports;
            return exports;
        },
    }
}