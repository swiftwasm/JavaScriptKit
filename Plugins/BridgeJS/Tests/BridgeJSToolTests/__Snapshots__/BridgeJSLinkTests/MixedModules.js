// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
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
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: GlobalModule
            if (!importObject["GlobalModule"]) {
                importObject["GlobalModule"] = {};
            }
            importObject["GlobalModule"]["bjs_GlobalAPI_GlobalClass_wrap"] = function(pointer) {
                const obj = _exports.GlobalAPI.GlobalClass.__construct(pointer);
                return swift.memory.retain(obj);
            };
            // Wrapper functions for module: PrivateModule
            if (!importObject["PrivateModule"]) {
                importObject["PrivateModule"] = {};
            }
            importObject["PrivateModule"]["bjs_PrivateAPI_PrivateClass_wrap"] = function(pointer) {
                const obj = _exports.PrivateAPI.PrivateClass.__construct(pointer);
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
            class GlobalClass extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_GlobalAPI_GlobalClass_deinit, GlobalClass.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_GlobalAPI_GlobalClass_init();
                    return GlobalClass.__construct(ret);
                }
                greet() {
                    instance.exports.bjs_GlobalAPI_GlobalClass_greet(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
            }
            class PrivateClass extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_PrivateAPI_PrivateClass_deinit, PrivateClass.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_PrivateAPI_PrivateClass_init();
                    return PrivateClass.__construct(ret);
                }
                greet() {
                    instance.exports.bjs_PrivateAPI_PrivateClass_greet(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
            }
            if (typeof globalThis.GlobalAPI === 'undefined') {
                globalThis.GlobalAPI = {};
            }
            const exports = {
                GlobalAPI: {
                    globalFunction: function bjs_GlobalAPI_globalFunction() {
                        instance.exports.bjs_GlobalAPI_globalFunction();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    GlobalClass,
                },
                PrivateAPI: {
                    privateFunction: function bjs_PrivateAPI_privateFunction() {
                        instance.exports.bjs_PrivateAPI_privateFunction();
                        const ret = tmpRetString;
                        tmpRetString = undefined;
                        return ret;
                    },
                    PrivateClass,
                },
            };
            _exports = exports;
            globalThis.GlobalAPI.GlobalClass = exports.GlobalAPI.GlobalClass;
            globalThis.GlobalAPI.globalFunction = exports.GlobalAPI.globalFunction;
            return exports;
        },
    }
}