// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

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
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_CachedModel_wrap"] = function(pointer) {
                const obj = _exports['CachedModel'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_ExplicitlyUncachedModel_wrap"] = function(pointer) {
                const obj = _exports['ExplicitlyUncachedModel'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_UncachedModel_wrap"] = function(pointer) {
                const obj = _exports['UncachedModel'].__construct(pointer);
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
            class CachedModel extends SwiftHeapObject {
                static __identityCache = new Map();

                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_CachedModel_deinit, CachedModel.prototype, CachedModel.__identityCache);
                }

                constructor(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const ret = instance.exports.bjs_CachedModel_init(nameId, nameBytes.length);
                    return CachedModel.__construct(ret);
                }
                get name() {
                    instance.exports.bjs_CachedModel_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_CachedModel_name_set(this.pointer, valueId, valueBytes.length);
                }
            }
            class UncachedModel extends SwiftHeapObject {
                static __identityCache = new Map();

                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_UncachedModel_deinit, UncachedModel.prototype, UncachedModel.__identityCache);
                }

                constructor(value) {
                    const ret = instance.exports.bjs_UncachedModel_init(value);
                    return UncachedModel.__construct(ret);
                }
                get value() {
                    const ret = instance.exports.bjs_UncachedModel_value_get(this.pointer);
                    return ret;
                }
                set value(value) {
                    instance.exports.bjs_UncachedModel_value_set(this.pointer, value);
                }
            }
            class ExplicitlyUncachedModel extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_ExplicitlyUncachedModel_deinit, ExplicitlyUncachedModel.prototype, null);
                }

                constructor(count) {
                    const ret = instance.exports.bjs_ExplicitlyUncachedModel_init(count);
                    return ExplicitlyUncachedModel.__construct(ret);
                }
                get count() {
                    const ret = instance.exports.bjs_ExplicitlyUncachedModel_count_get(this.pointer);
                    return ret;
                }
                set count(value) {
                    instance.exports.bjs_ExplicitlyUncachedModel_count_set(this.pointer, value);
                }
            }
            const exports = {
                CachedModel,
                ExplicitlyUncachedModel,
                UncachedModel,
            };
            _exports = exports;
            return exports;
        },
    }
}