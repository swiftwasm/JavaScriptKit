// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const RoleValues = {
    Admin: "admin",
    Guest: "guest",
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetString;
    let strStack = [];
    let i32Stack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT7AccountT11Credentials = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.token);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            return { token: string };
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_struct_lower_Account_Credentials"] = function(objectId) {
                structHelpers.M10TestModuleT7AccountT11Credentials.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Account_Credentials"] = function() {
                const value = structHelpers.M10TestModuleT7AccountT11Credentials.lift();
                return swift.memory.retain(value);
            }
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            // Wrapper functions for module: TestModule
            if (!importObject["TestModule"]) {
                importObject["TestModule"] = {};
            }
            importObject["TestModule"]["bjs_Account_wrap"] = function(pointer) {
                const obj = _exports['Account'].__construct(pointer);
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
            class Account extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Account_deinit, Account.prototype, null);
                }

                constructor(name) {
                    const nameBytes = textEncoder.encode(name);
                    const nameId = swift.memory.retain(nameBytes);
                    const ret = instance.exports.bjs_Account_init(nameId, nameBytes.length);
                    return Account.__construct(ret);
                }
                describe() {
                    instance.exports.bjs_Account_describe(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                get name() {
                    instance.exports.bjs_Account_name_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                set name(value) {
                    const valueBytes = textEncoder.encode(value);
                    const valueId = swift.memory.retain(valueBytes);
                    instance.exports.bjs_Account_name_set(this.pointer, valueId, valueBytes.length);
                }
                get role() {
                    instance.exports.bjs_Account_role_get(this.pointer);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                static get defaultRole() {
                    instance.exports.bjs_Account_static_defaultRole_get();
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
            }
            const __bjs_helpers_M10TestModuleT7AccountT11Credentials = __bjs_createStructHelpers_M10TestModuleT7AccountT11Credentials();
            structHelpers.M10TestModuleT7AccountT11Credentials = __bjs_helpers_M10TestModuleT7AccountT11Credentials;

            const exports = {
                Account: Object.assign(Account, {
                    Role: RoleValues,
                    Credentials: {
                        init: function(token) {
                            const tokenBytes = textEncoder.encode(token);
                            const tokenId = swift.memory.retain(tokenBytes);
                            instance.exports.bjs_Account_Credentials_init(tokenId, tokenBytes.length);
                            const structValue = structHelpers.M10TestModuleT7AccountT11Credentials.lift();
                            return structValue;
                        },
                        get maxLength() {
                            const ret = instance.exports.bjs_Account_Credentials_static_maxLength_get();
                            return ret;
                        },
                        empty: function() {
                            instance.exports.bjs_Account_Credentials_static_empty();
                            const structValue = structHelpers.M10TestModuleT7AccountT11Credentials.lift();
                            return structValue;
                        },
                    },
                }),
            };
            _exports = exports;
            return exports;
        },
    }
}