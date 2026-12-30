// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    let decodeUTF8;
    const textDecoder = new TextDecoder("utf-8", { ignoreBOM: true });
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetException;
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

    const swiftClosureRegistry = (typeof FinalizationRegistry === "undefined") ? { register: () => {}, unregister: () => {} } : new FinalizationRegistry((state) => {
        if (state.unregistered) { return; }
        instance?.exports?.bjs_release_swift_closure(state.pointer);
    });
    const makeClosure = (pointer, file, line, func) => {
        const state = { pointer, file, line, unregistered: false };
        const real = (...args) => {
            if (state.unregistered) {
                const bytes = new Uint8Array(memory.buffer, state.file >>> 0);
                let length = 0;
                while (bytes[length] !== 0) { length += 1; }
                const fileID = decodeUTF8(state.file, length);
                throw new Error(`Attempted to call a released JSTypedClosure created at ${fileID}:${state.line}`);
            }
            return func(...args);
        };
        real.__unregister = () => {
            if (state.unregistered) { return; }
            state.unregistered = true;
            swiftClosureRegistry.unregister(state);
        };
        swiftClosureRegistry.register(real, state, state);
        return swift.memory.retain(real);
    };

    const __bjs_codec_ClosureNode = {
        lower: (v) => {
            const objId = swift.memory.retain(v);
            i32Stack.push(objId);
        },
        lift: () => {
            const objId = i32Stack.pop();
            const obj = swift.memory.getObject(objId);
            swift.memory.release(objId);
            return obj;
        },
    };
    const __bjs_codec_Optional_ClosureNode = __bjs_optionalCodec(__bjs_codec_ClosureNode);


    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            const imports = options.getImports(importsContext);
            bjs["bjs_core_register_type_handles"] = function() {};
            const __bjs_promiseSettlers = Symbol("JavaScriptKit.promiseSettlers");
            bjs["promise_resolve_TestModule_11JSUniqueRefV"] = function(promise, value) {
                try {
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].resolve(swift.memory.getObject(value));
                } catch (error) {
                    setException(error);
                }
            }
            bjs["promise_resolve_TestModule_Sq11ClosureNodeV"] = function(promise, valueIsSome, valueObjectId) {
                try {
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].resolve(valueIsSome ? swift.memory.getObject(valueObjectId) : null);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["promise_resolve_TestModule_y"] = function(promise) {
                try {
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].resolve();
                } catch (error) {
                    setException(error);
                }
            }
            bjs["promise_reject_TestModule"] = function(promise, valueKind, valuePayload1, valuePayload2) {
                try {
                    const jsValue = __bjs_jsValueLift(valueKind, valuePayload1, valuePayload2);
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].reject(jsValue);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["swift_js_closure_unregister"] = function(funcRef) {
                const func = swift.memory.getObject(funcRef);
                func.__unregister();
            }
            bjs["invoke_js_callback_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    let ret = callback(swift.memory.getObject(param0));
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            bjs["make_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV = function(param0) {
                    const ret = instance.exports.invoke_swift_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModule11ClosureNodeV_11JSUniqueRefV);
            }
            bjs["invoke_js_callback_TestModule_10TestModule11ClosureNodeVn_y"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    callback(swift.memory.getObject(param0));
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModule11ClosureNodeVn_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModule11ClosureNodeVn_y = function(param0) {
                    instance.exports.invoke_swift_closure_TestModule_10TestModule11ClosureNodeVn_y(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModule11ClosureNodeVn_y);
            }
            bjs["invoke_js_callback_TestModule_10TestModule11JSUniqueRefV_y"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    callback(swift.memory.getObject(param0));
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModule11JSUniqueRefV_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModule11JSUniqueRefV_y = function(param0) {
                    instance.exports.invoke_swift_closure_TestModule_10TestModule11JSUniqueRefV_y(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModule11JSUniqueRefV_y);
            }
            bjs["invoke_js_callback_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV"] = function(callbackId, param0, param1IsSome, param1ObjectId) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    let ret = callback(swift.memory.getObject(param0), param1IsSome ? swift.memory.getObject(param1ObjectId) : null);
                    __bjs_codec_Optional_ClosureNode.lower(ret);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV = function(param0, param1) {
                    const isSome = param1 != null;
                    let result;
                    if (isSome) {
                        result = swift.memory.retain(param1);
                    } else {
                        result = 0;
                    }
                    instance.exports.invoke_swift_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV(boxPtr, swift.memory.retain(param0), +isSome, result);
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                    const optValue = __bjs_codec_Optional_ClosureNode.lift();
                    return optValue;
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModule11JSUniqueRefVnSq11ClosureNodeV_Sq11ClosureNodeV);
            }
            bjs["invoke_js_callback_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    let ret = callback(swift.memory.getObject(param0));
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            bjs["make_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV = function(param0) {
                    const ret = instance.exports.invoke_swift_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModuleK11JSUniqueRefV_11JSUniqueRefV);
            }
            bjs["invoke_js_callback_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV"] = function(resolveRef, rejectRef, callbackId, param0) {
                const resolve = swift.memory.getObject(resolveRef);
                const reject = swift.memory.getObject(rejectRef);
                try {
                    const callback = swift.memory.getObject(callbackId);
                    Promise.resolve(callback(swift.memory.getObject(param0))).then(resolve).catch(reject);
                } catch (error) {
                    reject(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV = function(param0) {
                    const ret = instance.exports.invoke_swift_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModuleYaK11JSUniqueRefVn_11JSUniqueRefV);
            }
            bjs["invoke_js_callback_TestModule_10TestModules11ClosureNodeV_y"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    callback(swift.memory.getObject(param0));
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModules11ClosureNodeV_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModules11ClosureNodeV_y = function(param0) {
                    instance.exports.invoke_swift_closure_TestModule_10TestModules11ClosureNodeV_y(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModules11ClosureNodeV_y);
            }
            bjs["invoke_js_callback_TestModule_10TestModules11JSUniqueRefV_y"] = function(callbackId, param0) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    callback(swift.memory.getObject(param0));
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModules11JSUniqueRefV_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModules11JSUniqueRefV_y = function(param0) {
                    instance.exports.invoke_swift_closure_TestModule_10TestModules11JSUniqueRefV_y(boxPtr, swift.memory.retain(param0));
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModules11JSUniqueRefV_y);
            }
            bjs["invoke_js_callback_TestModule_10TestModules7JSValueV_y"] = function(callbackId, param0Kind, param0Payload1, param0Payload2) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    const jsValue = __bjs_jsValueLift(param0Kind, param0Payload1, param0Payload2);
                    callback(jsValue);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModules7JSValueV_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModules7JSValueV_y = function(param0) {
                    const [param0Kind, param0Payload1, param0Payload2] = __bjs_jsValueLower(param0);
                    instance.exports.invoke_swift_closure_TestModule_10TestModules7JSValueV_y(boxPtr, param0Kind, param0Payload1, param0Payload2);
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModules7JSValueV_y);
            }
            bjs["invoke_js_callback_TestModule_10TestModulesSq11ClosureNodeV_y"] = function(callbackId, param0IsSome, param0ObjectId) {
                try {
                    const callback = swift.memory.getObject(callbackId);
                    callback(param0IsSome ? swift.memory.getObject(param0ObjectId) : null);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["make_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y"] = function(boxPtr, file, line) {
                const lower_closure_TestModule_10TestModulesSq11ClosureNodeV_y = function(param0) {
                    const isSome = param0 != null;
                    let result;
                    if (isSome) {
                        result = swift.memory.retain(param0);
                    } else {
                        result = 0;
                    }
                    instance.exports.invoke_swift_closure_TestModule_10TestModulesSq11ClosureNodeV_y(boxPtr, +isSome, result);
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                };
                return makeClosure(boxPtr, file, line, lower_closure_TestModule_10TestModulesSq11ClosureNodeV_y);
            }
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_importAsync"] = function bjs_importAsync(resolveRef, rejectRef) {
                const resolve = swift.memory.getObject(resolveRef);
                const reject = swift.memory.getObject(rejectRef);
                try {
                    Promise.resolve(imports.importAsync()).then(resolve).catch(reject);
                } catch (error) {
                    reject(error);
                }
            }
            TestModule["bjs_importOptionalAsync"] = function bjs_importOptionalAsync(resolveRef, rejectRef) {
                const resolve = swift.memory.getObject(resolveRef);
                const reject = swift.memory.getObject(rejectRef);
                try {
                    Promise.resolve(imports.importOptionalAsync()).then(resolve).catch(reject);
                } catch (error) {
                    reject(error);
                }
            }
            TestModule["bjs_importBorrowingClosure"] = function bjs_importBorrowingClosure(body) {
                try {
                    imports.importBorrowingClosure(swift.memory.getObject(body));
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_importConsumingClosure"] = function bjs_importConsumingClosure(body) {
                try {
                    imports.importConsumingClosure(swift.memory.getObject(body));
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_importEscapingClosure"] = function bjs_importEscapingClosure(body) {
                try {
                    imports.importEscapingClosure(swift.memory.getObject(body));
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_importReturnedClosure"] = function bjs_importReturnedClosure() {
                try {
                    let ret = imports.importReturnedClosure();
                    if (typeof ret !== "function") {
                        throw new TypeError("Expected a function")
                    }
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_ClosureNode_load"] = function bjs_ClosureNode_load(resolveRef, rejectRef, self) {
                const resolve = swift.memory.getObject(resolveRef);
                const reject = swift.memory.getObject(rejectRef);
                try {
                    Promise.resolve(swift.memory.getObject(self).load()).then(resolve).catch(reject);
                } catch (error) {
                    reject(error);
                }
            }
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;

            setException = (error) => {
                instance.exports._swift_js_exception.value = swift.memory.retain(error)
            }
            decodeUTF8 = (ptr, len) => { const bytes = new Uint8Array(memory.buffer, ptr >>> 0, len >>> 0); return textDecoder.decode(bytes); }
        },
        /** @param {WebAssembly.Instance} instance */
        createExports: (instance) => {
            const js = swift.memory.heap;
            const exports = {
                exportAsync: function bjs_exportAsync(ref, borrowed) {
                    const ret = instance.exports.bjs_exportAsync(swift.memory.retain(ref), swift.memory.retain(borrowed));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                exportOptionalAsync: function bjs_exportOptionalAsync(node) {
                    const isSome = node != null;
                    let result;
                    if (isSome) {
                        result = swift.memory.retain(node);
                    } else {
                        result = 0;
                    }
                    const ret = instance.exports.bjs_exportOptionalAsync(+isSome, result);
                    if (tmpRetException) {
                        const error = swift.memory.getObject(tmpRetException);
                        swift.memory.release(tmpRetException);
                        tmpRetException = undefined;
                        throw error;
                    }
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                exportVoidAsync: function bjs_exportVoidAsync(ref) {
                    const ret = instance.exports.bjs_exportVoidAsync(swift.memory.retain(ref));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                exportClosure: function bjs_exportClosure(body) {
                    const callbackId = swift.memory.retain(body);
                    instance.exports.bjs_exportClosure(callbackId);
                },
                exportAsyncClosure: function bjs_exportAsyncClosure(body) {
                    const callbackId = swift.memory.retain(body);
                    instance.exports.bjs_exportAsyncClosure(callbackId);
                },
            };
            _exports = exports;
            return exports;
        },
    }
}