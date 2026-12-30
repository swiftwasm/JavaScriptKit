// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    let bjs = null;

    let _exports = null;

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            const imports = options.getImports(importsContext);
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_roundTripInt8"] = function bjs_roundTripInt8(v) {
                try {
                    let ret = imports.roundTripInt8(v);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripUInt8"] = function bjs_roundTripUInt8(v) {
                try {
                    let ret = imports.roundTripUInt8(v >>> 0);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripInt16"] = function bjs_roundTripInt16(v) {
                try {
                    let ret = imports.roundTripInt16(v);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripUInt16"] = function bjs_roundTripUInt16(v) {
                try {
                    let ret = imports.roundTripUInt16(v >>> 0);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripInt32"] = function bjs_roundTripInt32(v) {
                try {
                    let ret = imports.roundTripInt32(v);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripUInt32"] = function bjs_roundTripUInt32(v) {
                try {
                    let ret = imports.roundTripUInt32(v >>> 0);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_roundTripInt64"] = function bjs_roundTripInt64(v) {
                try {
                    let ret = imports.roundTripInt64(v);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0n
                }
            }
            TestModule["bjs_roundTripUInt64"] = function bjs_roundTripUInt64(v) {
                try {
                    let ret = imports.roundTripUInt64(BigInt.asUintN(64, v));
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0n
                }
            }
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
            const exports = {
                roundTripInt8: function bjs_roundTripInt8(v) {
                    const ret = instance.exports.bjs_roundTripInt8(v);
                    return ret;
                },
                roundTripUInt8: function bjs_roundTripUInt8(v) {
                    const ret = instance.exports.bjs_roundTripUInt8(v);
                    return ret >>> 0;
                },
                roundTripInt16: function bjs_roundTripInt16(v) {
                    const ret = instance.exports.bjs_roundTripInt16(v);
                    return ret;
                },
                roundTripUInt16: function bjs_roundTripUInt16(v) {
                    const ret = instance.exports.bjs_roundTripUInt16(v);
                    return ret >>> 0;
                },
                roundTripInt32: function bjs_roundTripInt32(v) {
                    const ret = instance.exports.bjs_roundTripInt32(v);
                    return ret;
                },
                roundTripUInt32: function bjs_roundTripUInt32(v) {
                    const ret = instance.exports.bjs_roundTripUInt32(v);
                    return ret >>> 0;
                },
                roundTripInt64: function bjs_roundTripInt64(v) {
                    const ret = instance.exports.bjs_roundTripInt64(v);
                    return ret;
                },
                roundTripUInt64: function bjs_roundTripUInt64(v) {
                    const ret = instance.exports.bjs_roundTripUInt64(v);
                    return BigInt.asUintN(64, ret);
                },
            };
            _exports = exports;
            return exports;
        },
    }
}