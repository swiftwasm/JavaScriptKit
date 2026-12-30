// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let i32Stack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT7LibraryT5Shelf = () => ({
        lower: (value) => {
        },
        lift: () => {
            return {  };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT7LibraryT5ShelfT7Divider = () => ({
        lower: (value) => {
            i32Stack.push((value.slot | 0));
        },
        lift: () => {
            const int = i32Stack.pop();
            return { slot: int };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT5OuterT5Inner = () => ({
        lower: (value) => {
        },
        lift: () => {
            const instance1 = {  };
            instance1.marker = function() {
                structHelpers.M10TestModuleT5OuterT5Inner.lower(this);
                const ret = instance.exports.bjs_Outer_Inner_marker();
                return ret;
            }.bind(instance1);
            return instance1;
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT5OuterT5InnerT5Outer = () => ({
        lower: (value) => {
        },
        lift: () => {
            return {  };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT5OuterT5InnerT5OuterT5Inner = () => ({
        lower: (value) => {
        },
        lift: () => {
            return {  };
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_struct_lower_Library_Shelf"] = function(objectId) {
                structHelpers.M10TestModuleT7LibraryT5Shelf.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Library_Shelf"] = function() {
                const value = structHelpers.M10TestModuleT7LibraryT5Shelf.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Library_Shelf_Divider"] = function(objectId) {
                structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Library_Shelf_Divider"] = function() {
                const value = structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Outer_Inner"] = function(objectId) {
                structHelpers.M10TestModuleT5OuterT5Inner.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Outer_Inner"] = function() {
                const value = structHelpers.M10TestModuleT5OuterT5Inner.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Outer_Inner_Outer"] = function(objectId) {
                structHelpers.M10TestModuleT5OuterT5InnerT5Outer.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Outer_Inner_Outer"] = function() {
                const value = structHelpers.M10TestModuleT5OuterT5InnerT5Outer.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Outer_Inner_Outer_Inner"] = function(objectId) {
                structHelpers.M10TestModuleT5OuterT5InnerT5OuterT5Inner.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Outer_Inner_Outer_Inner"] = function() {
                const value = structHelpers.M10TestModuleT5OuterT5InnerT5OuterT5Inner.lift();
                return swift.memory.retain(value);
            }
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_Library_wrap"] = function(pointer) {
                const obj = _exports['Library'].__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_Outer_wrap"] = function(pointer) {
                const obj = _exports['Outer'].__construct(pointer);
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
            class Library extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Library_deinit, Library.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Library_init();
                    return Library.__construct(ret);
                }
                divider(value) {
                    structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lower(value);
                    instance.exports.bjs_Library_divider(this.pointer);
                    const structValue = structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lift();
                    return structValue;
                }
            }
            class Outer extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Outer_deinit, Outer.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Outer_init();
                    return Outer.__construct(ret);
                }
            }
            const __bjs_helpers_M10TestModuleT7LibraryT5Shelf = __bjs_createStructHelpers_M10TestModuleT7LibraryT5Shelf();
            structHelpers.M10TestModuleT7LibraryT5Shelf = __bjs_helpers_M10TestModuleT7LibraryT5Shelf;

            const __bjs_helpers_M10TestModuleT7LibraryT5ShelfT7Divider = __bjs_createStructHelpers_M10TestModuleT7LibraryT5ShelfT7Divider();
            structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider = __bjs_helpers_M10TestModuleT7LibraryT5ShelfT7Divider;

            const __bjs_helpers_M10TestModuleT5OuterT5Inner = __bjs_createStructHelpers_M10TestModuleT5OuterT5Inner();
            structHelpers.M10TestModuleT5OuterT5Inner = __bjs_helpers_M10TestModuleT5OuterT5Inner;

            const __bjs_helpers_M10TestModuleT5OuterT5InnerT5Outer = __bjs_createStructHelpers_M10TestModuleT5OuterT5InnerT5Outer();
            structHelpers.M10TestModuleT5OuterT5InnerT5Outer = __bjs_helpers_M10TestModuleT5OuterT5InnerT5Outer;

            const __bjs_helpers_M10TestModuleT5OuterT5InnerT5OuterT5Inner = __bjs_createStructHelpers_M10TestModuleT5OuterT5InnerT5OuterT5Inner();
            structHelpers.M10TestModuleT5OuterT5InnerT5OuterT5Inner = __bjs_helpers_M10TestModuleT5OuterT5InnerT5OuterT5Inner;

            const exports = {
                Library: Object.assign(Library, {
                    Shelf: {
                        Divider: {
                            init: function(slot) {
                                instance.exports.bjs_Library_Shelf_Divider_init(slot);
                                const structValue = structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lift();
                                return structValue;
                            },
                        },
                    },
                }),
                Outer: Object.assign(Outer, {
                    Inner: {
                        init: function() {
                            instance.exports.bjs_Outer_Inner_init();
                            const structValue = structHelpers.M10TestModuleT5OuterT5Inner.lift();
                            return structValue;
                        },
                        Outer: {
                            Inner: {
                                init: function() {
                                    instance.exports.bjs_Outer_Inner_Outer_Inner_init();
                                    const structValue = structHelpers.M10TestModuleT5OuterT5InnerT5OuterT5Inner.lift();
                                    return structValue;
                                },
                            },
                        },
                    },
                }),
            };
            _exports = exports;
            return exports;
        },
    }
}