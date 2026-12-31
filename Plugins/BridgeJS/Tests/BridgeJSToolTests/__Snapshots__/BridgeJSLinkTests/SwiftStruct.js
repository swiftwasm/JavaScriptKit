// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const PrecisionValues = {
    Rough: 0.1,
    Fine: 0.001,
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

    const __bjs_codec_Optional_Int = __bjs_optionalCodec(__bjs_primitiveCodecs.Int);
    const __bjs_codec_Optional_Bool = __bjs_optionalCodec(__bjs_primitiveCodecs.Bool);
    const __bjs_codec_Optional_String = __bjs_optionalCodec(__bjs_stringCodec);
    const __bjs_codec_M10TestModuleT9Precision = {
        lower: (v) => {
            f32Stack.push(Math.fround(v));
        },
        lift: () => {
            const rawValue = f32Stack.pop();
            return rawValue;
        },
    };
    const __bjs_codec_Optional_M10TestModuleT9Precision = __bjs_optionalCodec(__bjs_codec_M10TestModuleT9Precision);
    const __bjs_codec_JSObject = {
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
    const __bjs_codec_Optional_JSObject = __bjs_optionalCodec(__bjs_codec_JSObject);
    const __bjs_codec_Array_Double = __bjs_arrayCodec(__bjs_primitiveCodecs.Double);

    const __bjs_createStructHelpers_M10TestModuleT9DataPoint = () => ({
        lower: (value) => {
            f64Stack.push(value.x);
            f64Stack.push(value.y);
            const bytes = textEncoder.encode(value.label);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
            __bjs_codec_Optional_Int.lower(value.optCount);
            __bjs_codec_Optional_Bool.lower(value.optFlag);
        },
        lift: () => {
            const optValue = __bjs_codec_Optional_Bool.lift();
            const optValue1 = __bjs_codec_Optional_Int.lift();
            const string = strStack.pop();
            const f64 = f64Stack.pop();
            const f641 = f64Stack.pop();
            return { x: f641, y: f64, label: string, optCount: optValue1, optFlag: optValue };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT7Address = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.street);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
            const bytes1 = textEncoder.encode(value.city);
            const id1 = swift.memory.retain(bytes1);
            i32Stack.push(bytes1.length);
            i32Stack.push(id1);
            __bjs_codec_Optional_Int.lower(value.zipCode);
        },
        lift: () => {
            const optValue = __bjs_codec_Optional_Int.lift();
            const string = strStack.pop();
            const string1 = strStack.pop();
            return { street: string1, city: string, zipCode: optValue };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT6Person = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.name);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
            i32Stack.push((value.age | 0));
            structHelpers.M10TestModuleT7Address.lower(value.address);
            __bjs_codec_Optional_String.lower(value.email);
        },
        lift: () => {
            const optValue = __bjs_codec_Optional_String.lift();
            const struct = structHelpers.M10TestModuleT7Address.lift();
            const int = i32Stack.pop();
            const string = strStack.pop();
            return { name: string, age: int, address: struct, email: optValue };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT7Session = () => ({
        lower: (value) => {
            i32Stack.push((value.id | 0));
            ptrStack.push(value.owner.pointer);
        },
        lift: () => {
            const ptr = ptrStack.pop();
            const obj = _exports['Greeter'].__construct(ptr);
            const int = i32Stack.pop();
            return { id: int, owner: obj };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT11Measurement = () => ({
        lower: (value) => {
            f64Stack.push(value.value);
            f32Stack.push(Math.fround(value.precision));
            __bjs_codec_Optional_M10TestModuleT9Precision.lower(value.optionalPrecision);
        },
        lift: () => {
            const optValue = __bjs_codec_Optional_M10TestModuleT9Precision.lift();
            const rawValue = f32Stack.pop();
            const f64 = f64Stack.pop();
            return { value: f64, precision: rawValue, optionalPrecision: optValue };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT12ConfigStruct = () => ({
        lower: (value) => {
        },
        lift: () => {
            return {  };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT9Container = () => ({
        lower: (value) => {
            let id;
            if (value.object != null) {
                id = swift.memory.retain(value.object);
            } else {
                id = undefined;
            }
            i32Stack.push(id !== undefined ? id : 0);
            __bjs_codec_Optional_JSObject.lower(value.optionalObject);
        },
        lift: () => {
            const optValue = __bjs_codec_Optional_JSObject.lift();
            const objectId = i32Stack.pop();
            let value;
            if (objectId !== 0) {
                value = swift.memory.getObject(objectId);
                swift.memory.release(objectId);
            } else {
                value = null;
            }
            return { object: value, optionalObject: optValue };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT8Vector2D = () => ({
        lower: (value) => {
            f64Stack.push(value.dx);
            f64Stack.push(value.dy);
        },
        lift: () => {
            const f64 = f64Stack.pop();
            const f641 = f64Stack.pop();
            const instance1 = { dx: f641, dy: f64 };
            instance1.magnitude = function() {
                structHelpers.M10TestModuleT8Vector2D.lower(this);
                const ret = instance.exports.bjs_10TestModule_Vector2D_magnitude();
                return ret;
            }.bind(instance1);
            instance1.scaled = function(factor) {
                structHelpers.M10TestModuleT8Vector2D.lower(this);
                instance.exports.bjs_10TestModule_Vector2D_scaled(factor);
                const structValue = structHelpers.M10TestModuleT8Vector2D.lift();
                return structValue;
            }.bind(instance1);
            instance1.describe = function() {
                structHelpers.M10TestModuleT8Vector2D.lower(this);
                instance.exports.bjs_10TestModule_Vector2D_describe();
                const ret = tmpRetString;
                tmpRetString = undefined;
                return ret;
            }.bind(instance1);
            instance1.dot = function(components) {
                structHelpers.M10TestModuleT8Vector2D.lower(this);
                __bjs_codec_Array_Double.lower(components);
                const ret = instance.exports.bjs_10TestModule_Vector2D_dot();
                return ret;
            }.bind(instance1);
            return instance1;
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT10PublicSize = () => ({
        lower: (value) => {
            f64Stack.push(value.width);
            f64Stack.push(value.height);
        },
        lift: () => {
            const f64 = f64Stack.pop();
            const f641 = f64Stack.pop();
            return { width: f641, height: f64 };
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
            bjs["swift_js_struct_lower_10TestModule_DataPoint"] = function(objectId) {
                structHelpers.M10TestModuleT9DataPoint.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_DataPoint"] = function() {
                const value = structHelpers.M10TestModuleT9DataPoint.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Address"] = function(objectId) {
                structHelpers.M10TestModuleT7Address.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Address"] = function() {
                const value = structHelpers.M10TestModuleT7Address.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Person"] = function(objectId) {
                structHelpers.M10TestModuleT6Person.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Person"] = function() {
                const value = structHelpers.M10TestModuleT6Person.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Session"] = function(objectId) {
                structHelpers.M10TestModuleT7Session.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Session"] = function() {
                const value = structHelpers.M10TestModuleT7Session.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Measurement"] = function(objectId) {
                structHelpers.M10TestModuleT11Measurement.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Measurement"] = function() {
                const value = structHelpers.M10TestModuleT11Measurement.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_ConfigStruct"] = function(objectId) {
                structHelpers.M10TestModuleT12ConfigStruct.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_ConfigStruct"] = function() {
                const value = structHelpers.M10TestModuleT12ConfigStruct.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Container"] = function(objectId) {
                structHelpers.M10TestModuleT9Container.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Container"] = function() {
                const value = structHelpers.M10TestModuleT9Container.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_Vector2D"] = function(objectId) {
                structHelpers.M10TestModuleT8Vector2D.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_Vector2D"] = function() {
                const value = structHelpers.M10TestModuleT8Vector2D.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_10TestModule_PublicSize"] = function(objectId) {
                structHelpers.M10TestModuleT10PublicSize.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_10TestModule_PublicSize"] = function() {
                const value = structHelpers.M10TestModuleT10PublicSize.lift();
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
            importObject["TestModule"]["bjs_Greeter_wrap"] = function(pointer) {
                const obj = _exports['Greeter'].__construct(pointer);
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
            class Greeter extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_10TestModule_Greeter_deinit, Greeter.prototype, null);
                }

                constructor(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const ret = instance.exports.bjs_10TestModule_Greeter_init(nameId, nameBytes.length);
                    return Greeter.__construct(ret);
                }
                greet() {
                    instance.exports.bjs_10TestModule_Greeter_greet(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                get name() {
                    instance.exports.bjs_10TestModule_Greeter_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_10TestModule_Greeter_name_set(this.pointer, valueId, valueBytes.length);
                }
            }
            const __bjs_helpers_M10TestModuleT9DataPoint = __bjs_createStructHelpers_M10TestModuleT9DataPoint();
            structHelpers.M10TestModuleT9DataPoint = __bjs_helpers_M10TestModuleT9DataPoint;

            const __bjs_helpers_M10TestModuleT7Address = __bjs_createStructHelpers_M10TestModuleT7Address();
            structHelpers.M10TestModuleT7Address = __bjs_helpers_M10TestModuleT7Address;

            const __bjs_helpers_M10TestModuleT6Person = __bjs_createStructHelpers_M10TestModuleT6Person();
            structHelpers.M10TestModuleT6Person = __bjs_helpers_M10TestModuleT6Person;

            const __bjs_helpers_M10TestModuleT7Session = __bjs_createStructHelpers_M10TestModuleT7Session();
            structHelpers.M10TestModuleT7Session = __bjs_helpers_M10TestModuleT7Session;

            const __bjs_helpers_M10TestModuleT11Measurement = __bjs_createStructHelpers_M10TestModuleT11Measurement();
            structHelpers.M10TestModuleT11Measurement = __bjs_helpers_M10TestModuleT11Measurement;

            const __bjs_helpers_M10TestModuleT12ConfigStruct = __bjs_createStructHelpers_M10TestModuleT12ConfigStruct();
            structHelpers.M10TestModuleT12ConfigStruct = __bjs_helpers_M10TestModuleT12ConfigStruct;

            const __bjs_helpers_M10TestModuleT9Container = __bjs_createStructHelpers_M10TestModuleT9Container();
            structHelpers.M10TestModuleT9Container = __bjs_helpers_M10TestModuleT9Container;

            const __bjs_helpers_M10TestModuleT8Vector2D = __bjs_createStructHelpers_M10TestModuleT8Vector2D();
            structHelpers.M10TestModuleT8Vector2D = __bjs_helpers_M10TestModuleT8Vector2D;

            const __bjs_helpers_M10TestModuleT10PublicSize = __bjs_createStructHelpers_M10TestModuleT10PublicSize();
            structHelpers.M10TestModuleT10PublicSize = __bjs_helpers_M10TestModuleT10PublicSize;

            const exports = {
                roundtrip: function bjs_10TestModule_roundtrip(session) {
                    structHelpers.M10TestModuleT6Person.lower(session);
                    instance.exports.bjs_10TestModule_roundtrip();
                    const structValue = structHelpers.M10TestModuleT6Person.lift();
                    return structValue;
                },
                roundtripContainer: function bjs_10TestModule_roundtripContainer(container) {
                    structHelpers.M10TestModuleT9Container.lower(container);
                    instance.exports.bjs_10TestModule_roundtripContainer();
                    const structValue = structHelpers.M10TestModuleT9Container.lift();
                    return structValue;
                },
                Precision: PrecisionValues,
                ConfigStruct: {
                    get maxRetries() {
                        const ret = instance.exports.bjs_10TestModule_ConfigStruct_static_maxRetries_get();
                        return ret;
                    },
                    get defaultConfig() {
                        instance.exports.bjs_10TestModule_ConfigStruct_static_defaultConfig_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    set defaultConfig(value) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        instance.exports.bjs_10TestModule_ConfigStruct_static_defaultConfig_set(valueId, valueBytes.length);
                    },
                    get timeout() {
                        const ret = instance.exports.bjs_10TestModule_ConfigStruct_static_timeout_get();
                        return ret;
                    },
                    set timeout(value) {
                        instance.exports.bjs_10TestModule_ConfigStruct_static_timeout_set(value);
                    },
                    get computedSetting() {
                        instance.exports.bjs_10TestModule_ConfigStruct_static_computedSetting_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    update: function(timeout) {
                        const ret = instance.exports.bjs_10TestModule_ConfigStruct_static_update(timeout);
                        return ret;
                    },
                },
                DataPoint: {
                    init: function(x, y, label, optCount, optFlag) {
                        const labelBytes = textEncoder.encode(label);
                        const labelId = swift.memory.retain(labelBytes);
                        const isSome = optCount != null;
                        const isSome1 = optFlag != null;
                        instance.exports.bjs_10TestModule_DataPoint_init(x, y, labelId, labelBytes.length, +isSome, isSome ? optCount : 0, +isSome1, isSome1 ? optFlag ? 1 : 0 : 0);
                        const structValue = structHelpers.M10TestModuleT9DataPoint.lift();
                        return structValue;
                    },
                    get dimensions() {
                        const ret = instance.exports.bjs_10TestModule_DataPoint_static_dimensions_get();
                        return ret;
                    },
                    origin: function() {
                        instance.exports.bjs_10TestModule_DataPoint_static_origin();
                        const structValue = structHelpers.M10TestModuleT9DataPoint.lift();
                        return structValue;
                    },
                },
                Greeter,
            };
            _exports = exports;
            return exports;
        },
    }
}