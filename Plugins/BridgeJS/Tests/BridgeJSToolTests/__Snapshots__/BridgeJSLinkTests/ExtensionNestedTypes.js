// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const MessageValues = {
    Tag: {
        Update: 0,
        Delete: 1,
    },
};
export const GenreValues = {
    Fiction: "fiction",
    Reference: "reference",
};

export const UpdateValues = {
    Flip: 0,
    Rotate: 1,
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let strStack = [];
    let i32Stack = [];
    const enumHelpers = {};
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT7LibraryT5Shelf = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.label);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            const instance1 = { label: string };
            instance1.describeShelf = function() {
                structHelpers.M10TestModuleT7LibraryT5Shelf.lower(this);
                instance.exports.bjs_Library_Shelf_describeShelf();
                const ret = tmpRetString;
                tmpRetString = undefined;
                return ret;
            }.bind(instance1);
            return instance1;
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
    const __bjs_createEnumHelpers_M10TestModuleT7Message = () => ({
        lower: (value) => {
            const enumTag = value.tag;
            switch (enumTag) {
                case MessageValues.Tag.Update: {
                    i32Stack.push((value.param0 | 0));
                    return MessageValues.Tag.Update;
                }
                case MessageValues.Tag.Delete: {
                    return MessageValues.Tag.Delete;
                }
                default: throw new Error("Unknown MessageValues tag: " + String(enumTag));
            }
        },
        lift: (tag) => {
            tag = tag | 0;
            switch (tag) {
                case MessageValues.Tag.Update: {
                    const caseId = i32Stack.pop();
                    return { tag: MessageValues.Tag.Update, param0: caseId };
                }
                case MessageValues.Tag.Delete: return { tag: MessageValues.Tag.Delete };
                default: throw new Error("Unknown MessageValues tag returned from Swift: " + String(tag));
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

                constructor(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const ret = instance.exports.bjs_Library_init(nameId, nameBytes.length);
                    return Library.__construct(ret);
                }
                describe() {
                    instance.exports.bjs_Library_describe(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                rename(title) {
                    const titleBytes = textEncoder.encode(title);
                    const titleId = swift.memory.retain(titleBytes);
                    instance.exports.bjs_Library_rename(this.pointer, titleId, titleBytes.length);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                shelf(label) {
                    const labelBytes = textEncoder.encode(label);
                    const labelId = swift.memory.retain(labelBytes);
                    instance.exports.bjs_Library_shelf(this.pointer, labelId, labelBytes.length);
                    const structValue = structHelpers.M10TestModuleT7LibraryT5Shelf.lift();
                    return structValue;
                }
                get name() {
                    instance.exports.bjs_Library_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_Library_name_set(this.pointer, valueId, valueBytes.length);
                }
            }
            const __bjs_helpers_M10TestModuleT7LibraryT5Shelf = __bjs_createStructHelpers_M10TestModuleT7LibraryT5Shelf();
            structHelpers.M10TestModuleT7LibraryT5Shelf = __bjs_helpers_M10TestModuleT7LibraryT5Shelf;

            const __bjs_helpers_M10TestModuleT7LibraryT5ShelfT7Divider = __bjs_createStructHelpers_M10TestModuleT7LibraryT5ShelfT7Divider();
            structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider = __bjs_helpers_M10TestModuleT7LibraryT5ShelfT7Divider;

            const __bjs_helpers_M10TestModuleT7Message = __bjs_createEnumHelpers_M10TestModuleT7Message();
            enumHelpers.M10TestModuleT7Message = __bjs_helpers_M10TestModuleT7Message;

            const exports = {
                roundTripMessage: function bjs_roundTripMessage(message) {
                    const messageCaseId = enumHelpers.M10TestModuleT7Message.lower(message);
                    instance.exports.bjs_roundTripMessage(messageCaseId);
                    const ret = enumHelpers.M10TestModuleT7Message.lift(i32Stack.pop());
                    return ret;
                },
                Message: MessageValues,
                Update: UpdateValues,
                Library: Object.assign(Library, {
                    Genre: GenreValues,
                    Shelf: {
                        init: function(label) {
                            const labelBytes = textEncoder.encode(label);
                            const labelId = swift.memory.retain(labelBytes);
                            instance.exports.bjs_Library_Shelf_init(labelId, labelBytes.length);
                            const structValue = structHelpers.M10TestModuleT7LibraryT5Shelf.lift();
                            return structValue;
                        },
                        get capacity() {
                            const ret = instance.exports.bjs_Library_Shelf_static_capacity_get();
                            return ret;
                        },
                        Divider: {
                            init: function(slot) {
                                instance.exports.bjs_Library_Shelf_Divider_init(slot);
                                const structValue = structHelpers.M10TestModuleT7LibraryT5ShelfT7Divider.lift();
                                return structValue;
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