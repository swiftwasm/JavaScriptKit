// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const AsyncPayloadResultValues = {
    Tag: {
        Success: 0,
        Failure: 1,
        Idle: 2,
    },
};
export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    const textEncoder = new TextEncoder("utf-8");
    let strStack = [];
    let i32Stack = [];
    const enumHelpers = {};
    let bjs = null;

    let _exports = null;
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

    const __bjs_createEnumHelpers_M10TestModuleT18AsyncPayloadResult = () => ({
        lower: (value) => {
            const enumTag = value.tag;
            switch (enumTag) {
                case AsyncPayloadResultValues.Tag.Success: {
                    const bytes = textEncoder.encode(value.param0);
                    const id = swift.memory.retain(bytes);
                    i32Stack.push(bytes.length);
                    i32Stack.push(id);
                    return AsyncPayloadResultValues.Tag.Success;
                }
                case AsyncPayloadResultValues.Tag.Failure: {
                    i32Stack.push((value.param0 | 0));
                    return AsyncPayloadResultValues.Tag.Failure;
                }
                case AsyncPayloadResultValues.Tag.Idle: {
                    return AsyncPayloadResultValues.Tag.Idle;
                }
                default: throw new Error("Unknown AsyncPayloadResultValues tag: " + String(enumTag));
            }
        },
        lift: (tag) => {
            tag = tag | 0;
            switch (tag) {
                case AsyncPayloadResultValues.Tag.Success: {
                    const string = strStack.pop();
                    return { tag: AsyncPayloadResultValues.Tag.Success, param0: string };
                }
                case AsyncPayloadResultValues.Tag.Failure: {
                    const int = i32Stack.pop();
                    return { tag: AsyncPayloadResultValues.Tag.Failure, param0: int };
                }
                case AsyncPayloadResultValues.Tag.Idle: return { tag: AsyncPayloadResultValues.Tag.Idle };
                default: throw new Error("Unknown AsyncPayloadResultValues tag returned from Swift: " + String(tag));
            }
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            const __bjs_promiseSettlers = Symbol("JavaScriptKit.promiseSettlers");
            bjs["promise_resolve_TestModule_18AsyncPayloadResultO"] = function(promise, value) {
                try {
                    const enumValue = enumHelpers.M10TestModuleT18AsyncPayloadResult.lift(value);
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].resolve(enumValue);
                } catch (error) {
                    setException(error);
                }
            }
            bjs["promise_resolve_TestModule_Sq18AsyncPayloadResultO"] = function(promise, valueIsSome, valueCaseId) {
                try {
                    let optResult;
                    if (valueIsSome) {
                        const enumValue = enumHelpers.M10TestModuleT18AsyncPayloadResult.lift(valueCaseId);
                        optResult = enumValue;
                    } else {
                        optResult = null;
                    }
                    swift.memory.getObject(promise)[__bjs_promiseSettlers].resolve(optResult);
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
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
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
            const __bjs_helpers_M10TestModuleT18AsyncPayloadResult = __bjs_createEnumHelpers_M10TestModuleT18AsyncPayloadResult();
            enumHelpers.M10TestModuleT18AsyncPayloadResult = __bjs_helpers_M10TestModuleT18AsyncPayloadResult;

            const exports = {
                asyncRoundTripAssociatedValueEnum: function bjs_asyncRoundTripAssociatedValueEnum(value) {
                    const valueCaseId = enumHelpers.M10TestModuleT18AsyncPayloadResult.lower(value);
                    const ret = instance.exports.bjs_asyncRoundTripAssociatedValueEnum(valueCaseId);
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                asyncRoundTripOptionalAssociatedValueEnum: function bjs_asyncRoundTripOptionalAssociatedValueEnum(value) {
                    const isSome = value != null;
                    let result;
                    if (isSome) {
                        const valueCaseId = enumHelpers.M10TestModuleT18AsyncPayloadResult.lower(value);
                        result = valueCaseId;
                    } else {
                        result = 0;
                    }
                    const ret = instance.exports.bjs_asyncRoundTripOptionalAssociatedValueEnum(+isSome, result);
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                AsyncPayloadResult: AsyncPayloadResultValues,
            };
            _exports = exports;
            return exports;
        },
    }
}