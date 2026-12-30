// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const MethodValues = {
    Get: 0,
    Post: 1,
    Put: 2,
    Delete: 3,
};

export const LogLevelValues = {
    Debug: "debug",
    Info: "info",
    Warning: "warning",
    Error: "error",
};

export const PortValues = {
    Http: 80,
    Https: 443,
    Development: 3000,
};

export const SupportedMethodValues = {
    Get: 0,
    Post: 1,
};

if (typeof globalThis.Configuration === 'undefined') {
    globalThis.Configuration = {};
}
if (typeof globalThis.Networking === 'undefined') {
    globalThis.Networking = {};
}
if (typeof globalThis.Networking.API === 'undefined') {
    globalThis.Networking.API = {};
}
if (typeof globalThis.Networking.APIV2 === 'undefined') {
    globalThis.Networking.APIV2 = {};
}
if (typeof globalThis.Networking.APIV2.Internal === 'undefined') {
    globalThis.Networking.APIV2.Internal = {};
}
globalThis.Networking.API.MethodValues = MethodValues;
globalThis.Configuration.LogLevelValues = LogLevelValues;
globalThis.Configuration.PortValues = PortValues;
globalThis.Networking.APIV2.Internal.SupportedMethodValues = SupportedMethodValues;
export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let tmpRetString;
    let tmpRetException;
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
            importObject["TestModule"]["bjs_Utils_Converter_wrap"] = function(pointer) {
                const obj = _exports.Utils.Converter.__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_Formatting_Converter_wrap"] = function(pointer) {
                const obj = _exports.Formatting.Converter.__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_Networking_API_HTTPServer_wrap"] = function(pointer) {
                const obj = _exports.Networking.API.HTTPServer.__construct(pointer);
                return swift.memory.retain(obj);
            };
            importObject["TestModule"]["bjs_Networking_APIV2_Internal_TestServer_wrap"] = function(pointer) {
                const obj = _exports.Networking.APIV2.Internal.TestServer.__construct(pointer);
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
            class Converter extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Utils_Converter_deinit, Converter.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Utils_Converter_init();
                    return Converter.__construct(ret);
                }
                toString(value) {
                    instance.exports.bjs_Utils_Converter_toString(this.pointer, value);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
                get precision() {
                    const ret = instance.exports.bjs_Utils_Converter_precision_get(this.pointer);
                    return ret;
                }
                set precision(value) {
                    instance.exports.bjs_Utils_Converter_precision_set(this.pointer, value);
                }
            }
            class HTTPServer extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Networking_API_HTTPServer_deinit, HTTPServer.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Networking_API_HTTPServer_init();
                    return HTTPServer.__construct(ret);
                }
                call(method) {
                    instance.exports.bjs_Networking_API_HTTPServer_call(this.pointer, method);
                }
            }
            class TestServer extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Networking_APIV2_Internal_TestServer_deinit, TestServer.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Networking_APIV2_Internal_TestServer_init();
                    return TestServer.__construct(ret);
                }
                call(method) {
                    instance.exports.bjs_Networking_APIV2_Internal_TestServer_call(this.pointer, method);
                }
            }
            class Converter extends SwiftHeapObject {
                static __construct(ptr) {
                    return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_Formatting_Converter_deinit, Converter.prototype, null);
                }

                constructor() {
                    const ret = instance.exports.bjs_Formatting_Converter_init();
                    return Converter.__construct(ret);
                }
                format(value) {
                    instance.exports.bjs_Formatting_Converter_format(this.pointer, value);
                    const ret = tmpRetString;
                    tmpRetString = undefined;
                    return ret;
                }
            }
            if (typeof globalThis.Configuration === 'undefined') {
                globalThis.Configuration = {};
            }
            if (typeof globalThis.Formatting === 'undefined') {
                globalThis.Formatting = {};
            }
            if (typeof globalThis.Networking === 'undefined') {
                globalThis.Networking = {};
            }
            if (typeof globalThis.Networking.API === 'undefined') {
                globalThis.Networking.API = {};
            }
            if (typeof globalThis.Networking.APIV2 === 'undefined') {
                globalThis.Networking.APIV2 = {};
            }
            if (typeof globalThis.Networking.APIV2.Internal === 'undefined') {
                globalThis.Networking.APIV2.Internal = {};
            }
            if (typeof globalThis.Services === 'undefined') {
                globalThis.Services = {};
            }
            if (typeof globalThis.Services.Graph === 'undefined') {
                globalThis.Services.Graph = {};
            }
            if (typeof globalThis.Services.Graph.GraphOperations === 'undefined') {
                globalThis.Services.Graph.GraphOperations = {};
            }
            if (typeof globalThis.Utils === 'undefined') {
                globalThis.Utils = {};
            }
            const exports = {
                Configuration: {
                    LogLevel: LogLevelValues,
                    Port: PortValues,
                },
                Formatting: {
                    Converter,
                },
                Networking: {
                    API: {
                        Method: MethodValues,
                        HTTPServer,
                    },
                    APIV2: {
                        Internal: {
                            SupportedMethod: SupportedMethodValues,
                            TestServer,
                        },
                    },
                },
                Services: {
                    Graph: {
                        GraphOperations: {
                            createGraph: function bjs_Services_Graph_GraphOperations_static_createGraph(rootId) {
                                const ret = instance.exports.bjs_Services_Graph_GraphOperations_static_createGraph(rootId);
                                return ret;
                            },
                            nodeCount: function bjs_Services_Graph_GraphOperations_static_nodeCount(graphId) {
                                const ret = instance.exports.bjs_Services_Graph_GraphOperations_static_nodeCount(graphId);
                                return ret;
                            },
                            validate: function bjs_Services_Graph_GraphOperations_static_validate(graphId) {
                                const ret = instance.exports.bjs_Services_Graph_GraphOperations_static_validate(graphId);
                                if (tmpRetException) {
                                    const error = swift.memory.getObject(tmpRetException);
                                    swift.memory.release(tmpRetException);
                                    tmpRetException = undefined;
                                    throw error;
                                }
                                return ret !== 0;
                            },
                        },
                    },
                },
                Utils: {
                    Converter,
                },
            };
            _exports = exports;
            globalThis.Utils.Converter = exports.Utils.Converter;
            globalThis.Networking.API.HTTPServer = exports.Networking.API.HTTPServer;
            globalThis.Networking.APIV2.Internal.TestServer = exports.Networking.APIV2.Internal.TestServer;
            globalThis.Formatting.Converter = exports.Formatting.Converter;
            globalThis.Services.Graph.GraphOperations.createGraph = exports.Services.Graph.GraphOperations.createGraph;
            globalThis.Services.Graph.GraphOperations.nodeCount = exports.Services.Graph.GraphOperations.nodeCount;
            globalThis.Services.Graph.GraphOperations.validate = exports.Services.Graph.GraphOperations.validate;
            return exports;
        },
    }
}