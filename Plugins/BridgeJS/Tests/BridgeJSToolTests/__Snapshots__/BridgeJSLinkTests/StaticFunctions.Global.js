// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const CalculatorValues = {
    Scientific: 0,
    Basic: 1,
};

export const APIResultValues = {
    Tag: {
        Success: 0,
        Failure: 1,
    },
};
export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let strStack = [];
    let i32Stack = [];
    const enumHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createEnumHelpers_M10TestModuleT9APIResult = () => ({
        lower: (value) => {
            const enumTag = value.tag;
            switch (enumTag) {
                case APIResultValues.Tag.Success: {
                    const bytes = textEncoder.encode(value.param0);
                    const id = swift.memory.retain(bytes);
                    i32Stack.push(bytes.length);
                    i32Stack.push(id);
                    return APIResultValues.Tag.Success;
                }
                case APIResultValues.Tag.Failure: {
                    i32Stack.push((value.param0 | 0));
                    return APIResultValues.Tag.Failure;
                }
                default: throw new Error("Unknown APIResultValues tag: " + String(enumTag));
            }
        },
        lift: (tag) => {
            tag = tag | 0;
            switch (tag) {
                case APIResultValues.Tag.Success: {
                    const string = strStack.pop();
                    return { tag: APIResultValues.Tag.Success, param0: string };
                }
                case APIResultValues.Tag.Failure: {
                    const int = i32Stack.pop();
                    return { tag: APIResultValues.Tag.Failure, param0: int };
                }
                default: throw new Error("Unknown APIResultValues tag returned from Swift: " + String(tag));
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
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_MathUtils_wrap"] = function(pointer) {
                const obj = _exports['MathUtils'].__construct(pointer);
                return swift.memory.retain(obj);
            };
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;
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
            class MathUtils extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_MathUtils_deinit, MathUtils.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_MathUtils_init();
                    return MathUtils.__construct(ret);
                }
                static subtract(a, b) {
                    const ret = instance.exports.bjs_MathUtils_static_subtract(a, b);
                    return ret;
                }
                static add(a, b) {
                    const ret = instance.exports.bjs_MathUtils_static_add(a, b);
                    return ret;
                }
                multiply(x, y) {
                    const ret = instance.exports.bjs_MathUtils_multiply(this.pointer, x, y);
                    return ret;
                }
                static divide(a, b) {
                    const ret = instance.exports.bjs_MathUtils_static_divide(a, b);
                    return ret;
                }
                static get pi() {
                    const ret = instance.exports.bjs_MathUtils_static_pi_get();
                    return ret;
                }
            }
            const __bjs_helpers_M10TestModuleT9APIResult = __bjs_createEnumHelpers_M10TestModuleT9APIResult();
            enumHelpers.M10TestModuleT9APIResult = __bjs_helpers_M10TestModuleT9APIResult;

            if (typeof globalThis.Utils === 'undefined') {
                globalThis.Utils = {};
            }
            if (typeof globalThis.Utils.String === 'undefined') {
                globalThis.Utils.String = {};
            }
            const exports = {
                Calculator: {
                    ...CalculatorValues,
                    square: function(value) {
                        const ret = instance.exports.bjs_Calculator_static_square(value);
                        return ret;
                    },
                    cube: function(value) {
                        const ret = instance.exports.bjs_Calculator_static_cube(value);
                        return ret;
                    },
                    get version() {
                        instance.exports.bjs_Calculator_static_version_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    }
                },
                APIResult: {
                    ...APIResultValues,
                    roundtrip: function(value) {
                        const valueCaseId = enumHelpers.M10TestModuleT9APIResult.lower(value);
                        instance.exports.bjs_APIResult_static_roundtrip(valueCaseId);
                        const ret = enumHelpers.M10TestModuleT9APIResult.lift(i32Stack.pop());
                        return ret;
                    }
                },
                MathUtils,
                Utils: {
                    String: {
                        uppercase: function bjs_Utils_String_static_uppercase(text) {
                            const textBytes = textEncoder.encode(text);
                            const textId = swift.memory.retain(textBytes);
                            instance.exports.bjs_Utils_String_static_uppercase(textId, textBytes.length);
                            const ret = tmpRetString;
                            tmpRetString = undefined;
                            return ret;
                        },
                    },
                },
            };
            _exports = exports;
            globalThis.Utils.String.uppercase = exports.Utils.String.uppercase;
            return exports;
        },
    }
}