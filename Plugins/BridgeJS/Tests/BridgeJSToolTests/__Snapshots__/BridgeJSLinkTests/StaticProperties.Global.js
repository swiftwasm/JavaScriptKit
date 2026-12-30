// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const PropertyEnumValues = {
    Value1: 0,
    Value2: 1,
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let bjs = null;

    let _exports = null;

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
            importObject["TestModule"]["bjs_PropertyClass_wrap"] = function(pointer) {
                const obj = _exports['PropertyClass'].__construct(pointer);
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
            class PropertyClass extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_PropertyClass_deinit, PropertyClass.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_PropertyClass_init();
                    return PropertyClass.__construct(ret);
                }
                static get staticConstant() {
                    instance.exports.bjs_PropertyClass_static_staticConstant_get();
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                static get staticVariable() {
                    const ret = instance.exports.bjs_PropertyClass_static_staticVariable_get();
                    return ret;
                }
                static set staticVariable(value) {
                    instance.exports.bjs_PropertyClass_static_staticVariable_set(value);
                }
                static get jsObjectProperty() {
                    const ret = instance.exports.bjs_PropertyClass_static_jsObjectProperty_get();
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                }
                static set jsObjectProperty(value) {
                    instance.exports.bjs_PropertyClass_static_jsObjectProperty_set(swift.memory.retain(value));
                }
                static get classVariable() {
                    instance.exports.bjs_PropertyClass_static_classVariable_get();
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                static set classVariable(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_PropertyClass_static_classVariable_set(valueId, valueBytes.length);
                }
                static get computedProperty() {
                    instance.exports.bjs_PropertyClass_static_computedProperty_get();
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                static set computedProperty(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_PropertyClass_static_computedProperty_set(valueId, valueBytes.length);
                }
                static get readOnlyComputed() {
                    const ret = instance.exports.bjs_PropertyClass_static_readOnlyComputed_get();
                    return ret;
                }
                static get optionalProperty() {
                    instance.exports.bjs_PropertyClass_static_optionalProperty_get();
                    const optResult = tmpRetString;
                    tmpRetString = undefined;
                    return optResult;
                }
                static set optionalProperty(value) {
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
                    instance.exports.bjs_PropertyClass_static_optionalProperty_set(+isSome, result, result1);
                }
            }
            if (typeof globalThis.PropertyNamespace === 'undefined') {
                globalThis.PropertyNamespace = {};
            }
            if (typeof globalThis.PropertyNamespace.Nested === 'undefined') {
                globalThis.PropertyNamespace.Nested = {};
            }
            const exports = {
                PropertyEnum: {
                    ...PropertyEnumValues,
                    get enumProperty() {
                        instance.exports.bjs_PropertyEnum_static_enumProperty_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    set enumProperty(value) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        instance.exports.bjs_PropertyEnum_static_enumProperty_set(valueId, valueBytes.length);
                    },
                    get enumConstant() {
                        const ret = instance.exports.bjs_PropertyEnum_static_enumConstant_get();
                        return ret;
                    },
                    get computedEnum() {
                        instance.exports.bjs_PropertyEnum_static_computedEnum_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    set computedEnum(value) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        instance.exports.bjs_PropertyEnum_static_computedEnum_set(valueId, valueBytes.length);
                    }
                },
                PropertyClass,
                PropertyNamespace: {
                    get namespaceProperty() {
                        instance.exports.bjs_PropertyNamespace_static_namespaceProperty_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    set namespaceProperty(value) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        instance.exports.bjs_PropertyNamespace_static_namespaceProperty_set(valueId, valueBytes.length);
                    },
                    get namespaceConstant() {
                        instance.exports.bjs_PropertyNamespace_static_namespaceConstant_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    Nested: {
                        get nestedProperty() {
                            const ret = instance.exports.bjs_PropertyNamespace_Nested_static_nestedProperty_get();
                            return ret;
                        },
                        set nestedProperty(value) {
                            instance.exports.bjs_PropertyNamespace_Nested_static_nestedProperty_set(value);
                        },
                        get nestedConstant() {
                            instance.exports.bjs_PropertyNamespace_Nested_static_nestedConstant_get();
                            const ret = tmpRetString;
                            tmpRetString = undefined;
                            return ret;
                        },
                        get nestedDouble() {
                            const ret = instance.exports.bjs_PropertyNamespace_Nested_static_nestedDouble_get();
                            return ret;
                        },
                        set nestedDouble(value) {
                            instance.exports.bjs_PropertyNamespace_Nested_static_nestedDouble_set(value);
                        },
                    },
                },
            };
            _exports = exports;
            Object.defineProperty(globalThis.PropertyNamespace, 'namespaceProperty', {
                get: () => exports.PropertyNamespace.namespaceProperty,
                set: (value) => { exports.PropertyNamespace.namespaceProperty = value; }
            });
            Object.defineProperty(globalThis.PropertyNamespace, 'namespaceConstant', {
                get: () => exports.PropertyNamespace.namespaceConstant,
            });
            Object.defineProperty(globalThis.PropertyNamespace.Nested, 'nestedProperty', {
                get: () => exports.PropertyNamespace.Nested.nestedProperty,
                set: (value) => { exports.PropertyNamespace.Nested.nestedProperty = value; }
            });
            Object.defineProperty(globalThis.PropertyNamespace.Nested, 'nestedConstant', {
                get: () => exports.PropertyNamespace.Nested.nestedConstant,
            });
            Object.defineProperty(globalThis.PropertyNamespace.Nested, 'nestedDouble', {
                get: () => exports.PropertyNamespace.Nested.nestedDouble,
                set: (value) => { exports.PropertyNamespace.Nested.nestedDouble = value; }
            });
            return exports;
        },
    }
}