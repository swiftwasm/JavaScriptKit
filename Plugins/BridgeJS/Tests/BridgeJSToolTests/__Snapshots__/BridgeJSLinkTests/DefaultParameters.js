// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const StatusValues = {
    Active: 0,
    Inactive: 1,
    Pending: 2,
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let decodeString;
    let decodeUTF8;
    const immortalStrings = new Map();
    const textDecoder = new TextDecoder("utf-8", { ignoreBOM: true });
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let tmpRetBytes;
    let tmpRetJSValue;
    let tmpRetException;
    let tmpRetOptionalBool;
    let tmpRetOptionalInt;
    let tmpRetOptionalFloat;
    let tmpRetOptionalDouble;
    let tmpRetOptionalHeapObject;
    let strStack = [];
    let i32Stack = [];
    let i64Stack = [];
    let f32Stack = [];
    let f64Stack = [];
    let ptrStack = [];
    let taStack = [];
    const structHelpers = {};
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

    const __bjs_codec_M10TestModuleT6Config = {
        lower: (v) => {
            structHelpers.M10TestModuleT6Config.lower(v);
        },
        lift: () => {
            const struct = structHelpers.M10TestModuleT6Config.lift();
            return struct;
        },
    };
    const __bjs_codec_Optional_M10TestModuleT6Config = __bjs_optionalCodec(__bjs_codec_M10TestModuleT6Config);
    const __bjs_codec_Array_Int = __bjs_arrayCodec(__bjs_primitiveCodecs.Int);
    const __bjs_codec_Array_String = __bjs_arrayCodec(__bjs_stringCodec);
    const __bjs_codec_Array_Double = __bjs_arrayCodec(__bjs_primitiveCodecs.Double);
    const __bjs_codec_Array_Bool = __bjs_arrayCodec(__bjs_primitiveCodecs.Bool);

    const __bjs_createStructHelpers_M10TestModuleT6Config = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.name);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
            i32Stack.push((value.value | 0));
            i32Stack.push(value.enabled ? 1 : 0);
        },
        lift: () => {
            const bool = i32Stack.pop() !== 0;
            const int = i32Stack.pop();
            const string = strStack.pop();
            return { name: string, value: int, enabled: bool };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT14MathOperations = () => ({
        lower: (value) => {
            f64Stack.push(value.baseValue);
        },
        lift: () => {
            const f64 = f64Stack.pop();
            const instance1 = { baseValue: f64 };
            instance1.add = function(a, b = 10.0) {
                structHelpers.M10TestModuleT14MathOperations.lower(this);
                const ret = instance.exports.bjs_10TestModule_MathOperations_add(a, b);
                return ret;
            }.bind(instance1);
            instance1.multiply = function(a, b) {
                structHelpers.M10TestModuleT14MathOperations.lower(this);
                const ret = instance.exports.bjs_10TestModule_MathOperations_multiply(a, b);
                return ret;
            }.bind(instance1);
            return instance1;
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_return_string"] = function(word0, word1, word2) {
                tmpRetString = decodeString(word0, word1, word2);
            }
            bjs["swift_js_init_memory"] = function(sourceId, bytesPtr) {
                const source = swift.memory.getObject(sourceId);
                swift.memory.release(sourceId);
                const bytes = new Uint8Array(memory.buffer, bytesPtr >>> 0);
                bytes.set(source);
            }
            bjs["swift_js_make_js_string"] = function(word0, word1, word2) {
                return swift.memory.retain(decodeString(word0, word1, word2));
            }
            bjs["swift_js_init_memory_with_result"] = function(ptr, len) {
                const target = new Uint8Array(memory.buffer, ptr >>> 0, len >>> 0);
                target.set(tmpRetBytes);
                tmpRetBytes = undefined;
            }
            bjs["swift_js_throw"] = function(id) {
                tmpRetException = swift.memory.retainByRef(id);
            }
            bjs["swift_js_retain"] = function(id) {
                return swift.memory.retainByRef(id);
            }
            bjs["swift_js_release"] = function(id) {
                swift.memory.release(id);
            }
            bjs["swift_js_push_i32"] = function(v) {
                i32Stack.push(v | 0);
            }
            bjs["swift_js_push_f32"] = function(v) {
                f32Stack.push(Math.fround(v));
            }
            bjs["swift_js_push_f64"] = function(v) {
                f64Stack.push(v);
            }
            bjs["swift_js_push_string"] = function(word0, word1, word2) {
                const value = decodeString(word0, word1, word2);
                strStack.push(value);
            }
            bjs["swift_js_pop_i32"] = function() {
                return i32Stack.pop();
            }
            bjs["swift_js_pop_f32"] = function() {
                return f32Stack.pop();
            }
            bjs["swift_js_pop_f64"] = function() {
                return f64Stack.pop();
            }
            bjs["swift_js_push_pointer"] = function(pointer) {
                ptrStack.push(pointer);
            }
            bjs["swift_js_pop_pointer"] = function() {
                return ptrStack.pop();
            }
            bjs["swift_js_push_i64"] = function(v) {
                i64Stack.push(v);
            }
            bjs["swift_js_pop_i64"] = function() {
                return i64Stack.pop();
            }
            bjs["swift_js_push_jsvalue"] = function(kind, payload1, payload2) {
                if (kind === 1 || kind === 3 || kind === 7 || kind === 8) { swift.memory.retainByRef(payload1); }
                i32Stack.push(kind, payload1);
                f64Stack.push(payload2);
            }
            bjs["swift_js_take_jsvalue"] = function(payloadPtr) {
                const value = tmpRetJSValue;
                tmpRetJSValue = undefined;
                if (value === null) { return 4; }
                switch (typeof value) {
                    case "undefined":
                        return 5;
                    case "number":
                        swift.getDataView().setFloat64(payloadPtr >>> 0, value, true);
                        return 2;
                    case "boolean":
                        swift.getDataView().setInt32(payloadPtr >>> 0, value ? 1 : 0, true);
                        return 0;
                    case "object":
                        swift.getDataView().setInt32(payloadPtr >>> 0, swift.memory.retain(value), true);
                        return 3;
                    case "function":
                        swift.getDataView().setInt32(payloadPtr >>> 0, swift.memory.retain(value), true);
                        return 3;
                    case "string":
                        swift.getDataView().setInt32(payloadPtr >>> 0, swift.memory.retain(value), true);
                        return 1;
                    case "symbol":
                        swift.getDataView().setInt32(payloadPtr >>> 0, swift.memory.retain(value), true);
                        return 7;
                    case "bigint":
                        swift.getDataView().setInt32(payloadPtr >>> 0, swift.memory.retain(value), true);
                        return 8;
                    default:
                        throw new TypeError("Unsupported JSValue type");
                }
            }
            bjs["swift_js_push_jsvalues"] = function(ptr, count) {
                const view = swift.getDataView();
                const values = new Array(count);
                for (let i = 0, base = ptr >>> 0; i < count; i++, base += 16) {
                    values[i] = __bjs_jsValueLift(view.getUint32(base, true), view.getInt32(base + 4, true), view.getFloat64(base + 8, true));
                }
                taStack.push(values);
                i32Stack.push(-1);
            }
            bjs["swift_js_pop_jsvalues"] = function(ptr, count) {
                const view = swift.getDataView();
                for (let i = count - 1, base = (ptr >>> 0) + 16 * i; i >= 0; i--, base -= 16) {
                    view.setFloat64(base + 8, f64Stack.pop(), true);
                    view.setInt32(base + 4, i32Stack.pop(), true);
                    view.setUint32(base, i32Stack.pop(), true);
                }
            }
            const taCtors = [Int8Array, Uint8Array, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array];
            bjs["swift_js_push_typed_array"] = function(kind, ptr, count) {
                const Ctor = taCtors[kind];
                const byteLen = count * Ctor.BYTES_PER_ELEMENT;
                const start = ptr >>> 0;
                const copy = memory.buffer.slice(start, start + byteLen);
                taStack.push(Array.from(new Ctor(copy)));
            }
            bjs["swift_js_struct_lower_10TestModule_Config"] = function(objectId) {
                structHelpers.M10TestModuleT6Config.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Config"] = function() {
                const value = structHelpers.M10TestModuleT6Config.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_MathOperations"] = function(objectId) {
                structHelpers.M10TestModuleT14MathOperations.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_MathOperations"] = function() {
                const value = structHelpers.M10TestModuleT14MathOperations.lift();
                return swift.memory.retain(value);
            }
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            const __bjs_promiseSettlers = Symbol("JavaScriptKit.promiseSettlers");
            bjs["swift_js_make_promise"] = function() {
                let resolve, reject;
                const promise = new Promise((res, rej) => { resolve = res; reject = rej; });
                promise[__bjs_promiseSettlers] = { resolve, reject };
                return swift.memory.retain(promise);
            }
            bjs["swift_js_return_optional_bool"] = function(isSome, value) {
                if (isSome === 0) {
                    tmpRetOptionalBool = null;
                } else {
                    tmpRetOptionalBool = value !== 0;
                }
            }
            bjs["swift_js_return_optional_int"] = function(isSome, value) {
                if (isSome === 0) {
                    tmpRetOptionalInt = null;
                } else {
                    tmpRetOptionalInt = value | 0;
                }
            }
            bjs["swift_js_return_optional_float"] = function(isSome, value) {
                if (isSome === 0) {
                    tmpRetOptionalFloat = null;
                } else {
                    tmpRetOptionalFloat = Math.fround(value);
                }
            }
            bjs["swift_js_return_optional_double"] = function(isSome, value) {
                if (isSome === 0) {
                    tmpRetOptionalDouble = null;
                } else {
                    tmpRetOptionalDouble = value;
                }
            }
            bjs["swift_js_return_optional_string"] = function(isSome, word0, word1, word2) {
                if (isSome === 0) {
                    tmpRetString = null;
                } else {
                    tmpRetString = decodeString(word0, word1, word2);
                }
            }
            bjs["swift_js_return_optional_object"] = function(isSome, objectId) {
                if (isSome === 0) {
                    tmpRetString = null;
                } else {
                    tmpRetString = swift.memory.getObject(objectId);
                }
            }
            bjs["swift_js_return_optional_heap_object"] = function(isSome, pointer) {
                if (isSome === 0) {
                    tmpRetOptionalHeapObject = null;
                } else {
                    tmpRetOptionalHeapObject = pointer;
                }
            }
            bjs["swift_js_get_optional_int_presence"] = function() {
                return tmpRetOptionalInt != null ? 1 : 0;
            }
            bjs["swift_js_get_optional_int_value"] = function() {
                const value = tmpRetOptionalInt;
                tmpRetOptionalInt = undefined;
                return value;
            }
            bjs["swift_js_get_optional_string"] = function() {
                const str = tmpRetString;
                tmpRetString = undefined;
                if (str == null) {
                    return -1;
                } else {
                    const bytes = textEncoder.encode(str);
                    tmpRetBytes = bytes;
                    return bytes.length;
                }
            }
            bjs["swift_js_get_optional_float_presence"] = function() {
                return tmpRetOptionalFloat != null ? 1 : 0;
            }
            bjs["swift_js_get_optional_float_value"] = function() {
                const value = tmpRetOptionalFloat;
                tmpRetOptionalFloat = undefined;
                return value;
            }
            bjs["swift_js_get_optional_double_presence"] = function() {
                return tmpRetOptionalDouble != null ? 1 : 0;
            }
            bjs["swift_js_get_optional_double_value"] = function() {
                const value = tmpRetOptionalDouble;
                tmpRetOptionalDouble = undefined;
                return value;
            }
            bjs["swift_js_get_optional_heap_object_pointer"] = function() {
                const pointer = tmpRetOptionalHeapObject;
                tmpRetOptionalHeapObject = undefined;
                return pointer || 0;
            }
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_ConstructorDefaults_wrap"] = function(pointer) {
                const obj = _exports['ConstructorDefaults'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_DefaultGreeter_wrap"] = function(pointer) {
                const obj = _exports['DefaultGreeter'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_EmptyGreeter_wrap"] = function(pointer) {
                const obj = _exports['EmptyGreeter'].__construct(pointer);
                return swift.memory.retain(obj);
            };
        },
        setInstance: (i) => {
            if (memory !== i.exports.memory) immortalStrings.clear();
            instance = i;
            memory = instance.exports.memory;

            decodeString = (() => {
                const byteAt = (word0, word1, byteIndex) =>
                    byteIndex < 4
                        ? (word0 >>> (byteIndex * 8)) & 255
                        : (word1 >>> ((byteIndex - 4) * 8)) & 255;
                // Valid small Swift strings need at most eight UTF-16 code units.
                const decodeSmallUTF8 = (word0, word1, count) => {
                    if (count > 8) {
                        throw new Error(`Unsupported Swift inline String length: ${count} UTF-8 bytes (maximum 8). The Swift String layout may have changed; update JavaScriptKit and regenerate BridgeJS glue.`);
                    }
                    let byteIndex = 0,
                        unitCount = 0,
                        u0 = 0,
                        u1 = 0,
                        u2 = 0,
                        u3 = 0,
                        u4 = 0,
                        u5 = 0,
                        u6 = 0,
                        u7 = 0;
                    while (byteIndex < count) {
                        const b0 = byteAt(word0, word1, byteIndex++);
                        let codePoint;
                        if (b0 < 128) codePoint = b0;
                        else if (b0 < 224) codePoint = ((b0 & 31) << 6) | (byteAt(word0, word1, byteIndex++) & 63);
                        else if (b0 < 240) {
                            const b1 = byteAt(word0, word1, byteIndex++),
                                b2 = byteAt(word0, word1, byteIndex++);
                            codePoint = ((b0 & 15) << 12) | ((b1 & 63) << 6) | (b2 & 63);
                        } else {
                            const b1 = byteAt(word0, word1, byteIndex++),
                                b2 = byteAt(word0, word1, byteIndex++),
                                b3 = byteAt(word0, word1, byteIndex++);
                            codePoint = ((b0 & 7) << 18) | ((b1 & 63) << 12) | ((b2 & 63) << 6) | (b3 & 63);
                        }
                        const supplementary = codePoint > 0xffff;
                        const codeUnit = supplementary
                            ? 0xd800 + ((codePoint - 0x10000) >>> 10)
                            : codePoint;
                        switch (unitCount++) {
                            case 0:
                                u0 = codeUnit;
                                break;
                            case 1:
                                u1 = codeUnit;
                                break;
                            case 2:
                                u2 = codeUnit;
                                break;
                            case 3:
                                u3 = codeUnit;
                                break;
                            case 4:
                                u4 = codeUnit;
                                break;
                            case 5:
                                u5 = codeUnit;
                                break;
                            case 6:
                                u6 = codeUnit;
                                break;
                            case 7:
                                u7 = codeUnit;
                                break;
                        }
                        if (supplementary) {
                            const lowSurrogate = 0xdc00 + ((codePoint - 0x10000) & 1023);
                            switch (unitCount++) {
                                case 0:
                                    u0 = lowSurrogate;
                                    break;
                                case 1:
                                    u1 = lowSurrogate;
                                    break;
                                case 2:
                                    u2 = lowSurrogate;
                                    break;
                                case 3:
                                    u3 = lowSurrogate;
                                    break;
                                case 4:
                                    u4 = lowSurrogate;
                                    break;
                                case 5:
                                    u5 = lowSurrogate;
                                    break;
                                case 6:
                                    u6 = lowSurrogate;
                                    break;
                                case 7:
                                    u7 = lowSurrogate;
                                    break;
                            }
                        }
                    }
                    switch (unitCount) {
                        case 0:
                            return "";
                        case 1:
                            return String.fromCharCode(u0);
                        case 2:
                            return String.fromCharCode(u0, u1);
                        case 3:
                            return String.fromCharCode(u0, u1, u2);
                        case 4:
                            return String.fromCharCode(u0, u1, u2, u3);
                        case 5:
                            return String.fromCharCode(u0, u1, u2, u3, u4);
                        case 6:
                            return String.fromCharCode(u0, u1, u2, u3, u4, u5);
                        case 7:
                            return String.fromCharCode(u0, u1, u2, u3, u4, u5, u6);
                        case 8:
                            return String.fromCharCode(u0, u1, u2, u3, u4, u5, u6, u7);
                    }
                };
                const decodeSmall = (word0, word1, word2) => {
                    const count = (word2 >>> 8) & 0x0f;
                    if ((word2 & 0x4000 /* ASCII */) === 0) return decodeSmallUTF8(word0, word1, count);
                    const char = String.fromCharCode;
                    switch (count) {
                        case 0: return "";
                        case 1: return char(word0 & 0xff);
                        case 2: return char(word0 & 0xff, (word0 >>> 8) & 0xff);
                        case 3: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff);
                        case 4: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24);
                        case 5: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff);
                        case 6: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff);
                        case 7: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff, (word1 >>> 16) & 0xff);
                        case 8: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff, (word1 >>> 16) & 0xff, word1 >>> 24);
                        default:
                            throw new Error(`Unsupported Swift inline String length: ${count} UTF-8 bytes (maximum 8). The Swift String layout may have changed; update JavaScriptKit and regenerate BridgeJS glue.`);
                    }
                };
                return (word0, word1, word2) => {
                    if (word2 & 0x2000 /* small */) return decodeSmall(word0, word1, word2);
                    const ptr = (word1 + 20 /* nativeBias */) >>> 0;
                    const len = word0 >>> 0;
                    if ((word2 & 0x8000 /* immortal */) === 0 || len >= 0x200000 /* 2^21 Number key */) return decodeUTF8(ptr, len);
                    const key = ptr + len * 0x100000000;
                    const cached = immortalStrings.get(key);
                    if (cached !== undefined) return cached;
                    const value = decodeUTF8(ptr, len);
                    immortalStrings.set(key, value);
                    return value;
                };
            })();
            decodeUTF8 = (ptr, len) => { const bytes = new Uint8Array(memory.buffer, ptr >>> 0, len >>> 0); return textDecoder.decode(bytes); }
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
            class DefaultGreeter extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_10TestModule_DefaultGreeter_deinit, DefaultGreeter.prototype, null);
                }

                constructor(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const ret = instance.exports.bjs_10TestModule_DefaultGreeter_init(nameId, nameBytes.length);
                    return DefaultGreeter.__construct(ret);
                }
                get name() {
                    instance.exports.bjs_10TestModule_DefaultGreeter_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_10TestModule_DefaultGreeter_name_set(this.pointer, valueId, valueBytes.length);
                }
            }
            class EmptyGreeter extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_10TestModule_EmptyGreeter_deinit, EmptyGreeter.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_10TestModule_EmptyGreeter_init();
                    return EmptyGreeter.__construct(ret);
                }
            }
            class ConstructorDefaults extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_10TestModule_ConstructorDefaults_deinit, ConstructorDefaults.prototype, null);
                }

                constructor(name = "Default", count = 42, enabled = true, status = StatusValues.Active, tag = null) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const isSome = tag != null;
                    let result, result1;
                    if (isSome) {
                        const tagBytes = textEncoder.encode(tag);
                        const tagId = swift.memory.retain(tagBytes);
                        result = tagId;
                        result1 = tagBytes.length;
                    } else {
                        result = 0;
                        result1 = 0;
                    }
                    const ret = instance.exports.bjs_10TestModule_ConstructorDefaults_init(nameId, nameBytes.length, count, enabled, status, +isSome, result, result1);
                    return ConstructorDefaults.__construct(ret);
                }
                get name() {
                    instance.exports.bjs_10TestModule_ConstructorDefaults_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_10TestModule_ConstructorDefaults_name_set(this.pointer, valueId, valueBytes.length);
                }
                get count() {
                    const ret = instance.exports.bjs_10TestModule_ConstructorDefaults_count_get(this.pointer);
                    return ret;
                }
                set count(value) {
                    instance.exports.bjs_10TestModule_ConstructorDefaults_count_set(this.pointer, value);
                }
                get enabled() {
                    const ret = instance.exports.bjs_10TestModule_ConstructorDefaults_enabled_get(this.pointer);
                    return ret !== 0;
                }
                set enabled(value) {
                    instance.exports.bjs_10TestModule_ConstructorDefaults_enabled_set(this.pointer, value);
                }
                get status() {
                    const ret = instance.exports.bjs_10TestModule_ConstructorDefaults_status_get(this.pointer);
                    return ret;
                }
                set status(value) {
                    instance.exports.bjs_10TestModule_ConstructorDefaults_status_set(this.pointer, value);
                }
                get tag() {
                    instance.exports.bjs_10TestModule_ConstructorDefaults_tag_get(this.pointer);
                    const optResult = tmpRetString;
                    tmpRetString = undefined;
                    return optResult;
                }
                set tag(value) {
                    const isSome = value != null;
                    let result, result1;
                    if (isSome) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        result = valueId;
                        result1 = valueBytes.length;
                    } else {
                        result = 0;
                        result1 = 0;
                    }
                    instance.exports.bjs_10TestModule_ConstructorDefaults_tag_set(this.pointer, +isSome, result, result1);
                }
            }
            const __bjs_helpers_M10TestModuleT6Config = __bjs_createStructHelpers_M10TestModuleT6Config();
            structHelpers.M10TestModuleT6Config = __bjs_helpers_M10TestModuleT6Config;

            const __bjs_helpers_M10TestModuleT14MathOperations = __bjs_createStructHelpers_M10TestModuleT14MathOperations();
            structHelpers.M10TestModuleT14MathOperations = __bjs_helpers_M10TestModuleT14MathOperations;

            const exports = {
                testStringDefault: function bjs_10TestModule_testStringDefault(message = "Hello World") {
                    const messageBytes = textEncoder.encode(message);
                    const messageId = swift.memory.retain(messageBytes);
                    instance.exports.bjs_10TestModule_testStringDefault(messageId, messageBytes.length);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                testNegativeIntDefault: function bjs_10TestModule_testNegativeIntDefault(value = -42) {
                    const ret = instance.exports.bjs_10TestModule_testNegativeIntDefault(value);
                    return ret;
                },
                testBoolDefault: function bjs_10TestModule_testBoolDefault(flag = true) {
                    const ret = instance.exports.bjs_10TestModule_testBoolDefault(flag);
                    return ret !== 0;
                },
                testNegativeFloatDefault: function bjs_10TestModule_testNegativeFloatDefault(temp = -273.15) {
                    const ret = instance.exports.bjs_10TestModule_testNegativeFloatDefault(temp);
                    return ret;
                },
                testDoubleDefault: function bjs_10TestModule_testDoubleDefault(precision = 2.718) {
                    const ret = instance.exports.bjs_10TestModule_testDoubleDefault(precision);
                    return ret;
                },
                testOptionalDefault: function bjs_10TestModule_testOptionalDefault(name = null) {
                    const isSome = name != null;
                    let result, result1;
                    if (isSome) {
                        const nameBytes = textEncoder.encode(name);
                        const nameId = swift.memory.retain(nameBytes);
                        result = nameId;
                        result1 = nameBytes.length;
                    } else {
                        result = 0;
                        result1 = 0;
                    }
                    instance.exports.bjs_10TestModule_testOptionalDefault(+isSome, result, result1);
                    const optResult = tmpRetString;
                    tmpRetString = undefined;
                    return optResult;
                },
                testOptionalStringDefault: function bjs_10TestModule_testOptionalStringDefault(greeting = "Hi") {
                    const isSome = greeting != null;
                    let result, result1;
                    if (isSome) {
                        const greetingBytes = textEncoder.encode(greeting);
                        const greetingId = swift.memory.retain(greetingBytes);
                        result = greetingId;
                        result1 = greetingBytes.length;
                    } else {
                        result = 0;
                        result1 = 0;
                    }
                    instance.exports.bjs_10TestModule_testOptionalStringDefault(+isSome, result, result1);
                    const optResult = tmpRetString;
                    tmpRetString = undefined;
                    return optResult;
                },
                testMultipleDefaults: function bjs_10TestModule_testMultipleDefaults(title = "Default Title", count = 10, enabled = false) {
                    const titleBytes = textEncoder.encode(title);
                    const titleId = swift.memory.retain(titleBytes);
                    instance.exports.bjs_10TestModule_testMultipleDefaults(titleId, titleBytes.length, count, enabled);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                testEnumDefault: function bjs_10TestModule_testEnumDefault(status = StatusValues.Active) {
                    const ret = instance.exports.bjs_10TestModule_testEnumDefault(status);
                    return ret;
                },
                testComplexInit: function bjs_10TestModule_testComplexInit(greeter = new DefaultGreeter("DefaultUser")) {
                    const ret = instance.exports.bjs_10TestModule_testComplexInit(greeter.pointer);
                    return DefaultGreeter.__construct(ret);
                },
                testEmptyInit: function bjs_10TestModule_testEmptyInit(greeter = new EmptyGreeter()) {
                    const ret = instance.exports.bjs_10TestModule_testEmptyInit(greeter.pointer);
                    return EmptyGreeter.__construct(ret);
                },
                testOptionalStructDefault: function bjs_10TestModule_testOptionalStructDefault(point = null) {
                    __bjs_codec_Optional_M10TestModuleT6Config.lower(point);
                    instance.exports.bjs_10TestModule_testOptionalStructDefault();
                    const optValue = __bjs_codec_Optional_M10TestModuleT6Config.lift();
                    return optValue;
                },
                testOptionalStructWithValueDefault: function bjs_10TestModule_testOptionalStructWithValueDefault(point = { name: "default", value: 42, enabled: true }) {
                    __bjs_codec_Optional_M10TestModuleT6Config.lower(point);
                    instance.exports.bjs_10TestModule_testOptionalStructWithValueDefault();
                    const optValue = __bjs_codec_Optional_M10TestModuleT6Config.lift();
                    return optValue;
                },
                testIntArrayDefault: function bjs_10TestModule_testIntArrayDefault(values = [1, 2, 3]) {
                    __bjs_codec_Array_Int.lower(values);
                    instance.exports.bjs_10TestModule_testIntArrayDefault();
                    const arrayResult = __bjs_codec_Array_Int.lift();
                    return arrayResult;
                },
                testStringArrayDefault: function bjs_10TestModule_testStringArrayDefault(names = ["a", "b", "c"]) {
                    __bjs_codec_Array_String.lower(names);
                    instance.exports.bjs_10TestModule_testStringArrayDefault();
                    const arrayResult = __bjs_codec_Array_String.lift();
                    return arrayResult;
                },
                testDoubleArrayDefault: function bjs_10TestModule_testDoubleArrayDefault(values = [1.5, 2.5, 3.5]) {
                    __bjs_codec_Array_Double.lower(values);
                    instance.exports.bjs_10TestModule_testDoubleArrayDefault();
                    const arrayResult = __bjs_codec_Array_Double.lift();
                    return arrayResult;
                },
                testBoolArrayDefault: function bjs_10TestModule_testBoolArrayDefault(flags = [true, false, true]) {
                    __bjs_codec_Array_Bool.lower(flags);
                    instance.exports.bjs_10TestModule_testBoolArrayDefault();
                    const arrayResult = __bjs_codec_Array_Bool.lift();
                    return arrayResult;
                },
                testEmptyArrayDefault: function bjs_10TestModule_testEmptyArrayDefault(items = []) {
                    __bjs_codec_Array_Int.lower(items);
                    instance.exports.bjs_10TestModule_testEmptyArrayDefault();
                    const arrayResult = __bjs_codec_Array_Int.lift();
                    return arrayResult;
                },
                testMixedWithArrayDefault: function bjs_10TestModule_testMixedWithArrayDefault(name = "test", values = [10, 20, 30], enabled = true) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    __bjs_codec_Array_Int.lower(values);
                    instance.exports.bjs_10TestModule_testMixedWithArrayDefault(nameId, nameBytes.length, enabled);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                Status: StatusValues,
                ConstructorDefaults,
                DefaultGreeter,
                EmptyGreeter,
                MathOperations: {
                    init: function(baseValue = 0.0) {
                        instance.exports.bjs_10TestModule_MathOperations_init(baseValue);
                        const structValue = structHelpers.M10TestModuleT14MathOperations.lift();
                        return structValue;
                    },
                    subtract: function(a, b = 5.0) {
                        const ret = instance.exports.bjs_10TestModule_MathOperations_static_subtract(a, b);
                        return ret;
                    },
                },
            };
            _exports = exports;
            return exports;
        },
    }
}