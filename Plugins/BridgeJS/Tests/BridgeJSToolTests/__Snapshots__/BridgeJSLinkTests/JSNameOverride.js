// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const RenamedEnumMembersValues = {
    Active: 0,
    Inactive: 1,
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let f64Stack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT13RenamedVector = () => ({
        lower: (value) => {
            f64Stack.push(value.dx);
            f64Stack.push(value.dy);
        },
        lift: () => {
            const f64 = f64Stack.pop();
            const f641 = f64Stack.pop();
            const instance1 = { dx: f641, dy: f64 };
            instance1.magnitude = function() {
                structHelpers.M10TestModuleT13RenamedVector.lower(this);
                const ret = instance.exports.bjs_RenamedVector_magnitude();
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
            bjs["swift_js_struct_lower_RenamedVector"] = function(objectId) {
                structHelpers.M10TestModuleT13RenamedVector.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_RenamedVector"] = function() {
                const value = structHelpers.M10TestModuleT13RenamedVector.lift();
                return swift.memory.retain(value);
            }
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_RenamedMembers_wrap"] = function(pointer) {
                const obj = _exports['RenamedMembers'].__construct(pointer);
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
            class RenamedMembers extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_RenamedMembers_deinit, RenamedMembers.prototype, null);
                }

                constructor(title, count) {
                    const titleBytes = textEncoder.encode(title);
                    const titleId = swift.memory.retain(titleBytes);
                    const ret = instance.exports.bjs_RenamedMembers_init(titleId, titleBytes.length, count);
                    return RenamedMembers.__construct(ret);
                }
                makeGreeting() {
                    instance.exports.bjs_RenamedMembers_makeGreeting(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                static makeDefault() {
                    const ret = instance.exports.bjs_RenamedMembers_static_makeDefault();
                    return RenamedMembers.__construct(ret);
                }
                get label() {
                    instance.exports.bjs_RenamedMembers_title_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set label(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_RenamedMembers_title_set(this.pointer, valueId, valueBytes.length);
                }
                get total() {
                    const ret = instance.exports.bjs_RenamedMembers_count_get(this.pointer);
                    return ret;
                }
                static get sharedTotal() {
                    const ret = instance.exports.bjs_RenamedMembers_static_sharedCount_get();
                    return ret;
                }
                static set sharedTotal(value) {
                    instance.exports.bjs_RenamedMembers_static_sharedCount_set(value);
                }
                static get readOnlyLimit() {
                    const ret = instance.exports.bjs_RenamedMembers_static_limit_get();
                    return ret;
                }
            }
            const __bjs_helpers_M10TestModuleT13RenamedVector = __bjs_createStructHelpers_M10TestModuleT13RenamedVector();
            structHelpers.M10TestModuleT13RenamedVector = __bjs_helpers_M10TestModuleT13RenamedVector;

            const exports = {
                makeGreeting: function bjs_makeGreeting(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    instance.exports.bjs_makeGreeting(nameId, nameBytes.length);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                greetName: function bjs_greetName(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    instance.exports.bjs_greetName(nameId, nameBytes.length);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                greetCount: function bjs_greetCount(count) {
                    instance.exports.bjs_greetCount(count);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                },
                RenamedEnumMembers: {
                    ...RenamedEnumMembersValues,
                    describeCase: function() {
                        instance.exports.bjs_RenamedEnumMembers_static_describeCase();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    get currentDefault() {
                        instance.exports.bjs_RenamedEnumMembers_static_defaultValue_get();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    set currentDefault(value) {
                        const valueBytes = textEncoder.encode(value);
                        const valueId = swift.memory.retain(valueBytes);
                        instance.exports.bjs_RenamedEnumMembers_static_defaultValue_set(valueId, valueBytes.length);
                    }
                },
                RenamedMembers,
                RenamedNamespaceMembers: {
                    get theAnswer() {
                        const ret = instance.exports.bjs_RenamedNamespaceMembers_static_answer_get();
                        return ret;
                    },
                    set theAnswer(value) {
                        instance.exports.bjs_RenamedNamespaceMembers_static_answer_set(value);
                    },
                    plus: function bjs_RenamedNamespaceMembers_static_plus(a, b) {
                        const ret = instance.exports.bjs_RenamedNamespaceMembers_static_plus(a, b);
                        return ret;
                    },
                },
                RenamedVector: {
                    get originVector() {
                        instance.exports.bjs_RenamedVector_static_origin_get();
                        const structValue = structHelpers.M10TestModuleT13RenamedVector.lift();
                        return structValue;
                    },
                    fromPolar: function(radius, angle) {
                        instance.exports.bjs_RenamedVector_static_fromPolar(radius, angle);
                        const structValue = structHelpers.M10TestModuleT13RenamedVector.lift();
                        return structValue;
                    },
                },
                Utils: {
                    Text: {
                        namespacedRenamed: function bjs_Utils_Text_namespacedRenamed() {
                            const ret = instance.exports.bjs_Utils_Text_namespacedRenamed();
                            return ret;
                        },
                    },
                },
            };
            _exports = exports;
            return exports;
        },
    }
}