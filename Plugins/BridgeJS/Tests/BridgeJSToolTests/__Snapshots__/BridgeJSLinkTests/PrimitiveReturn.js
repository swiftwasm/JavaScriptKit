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
            TestModule["bjs_checkNumber"] = function bjs_checkNumber() {
                try {
                    let ret = imports.checkNumber();
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_checkBoolean"] = function bjs_checkBoolean() {
                try {
                    let ret = imports.checkBoolean();
                    return ret ? 1 : 0;
                } catch (error) {
                    setException(error);
                    return 0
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
                checkInt: function bjs_checkInt() {
                    const ret = instance.exports.bjs_checkInt();
                    return ret;
                },
                checkUInt: function bjs_checkUInt() {
                    const ret = instance.exports.bjs_checkUInt();
                    return ret >>> 0;
                },
                checkFloat: function bjs_checkFloat() {
                    const ret = instance.exports.bjs_checkFloat();
                    return ret;
                },
                checkDouble: function bjs_checkDouble() {
                    const ret = instance.exports.bjs_checkDouble();
                    return ret;
                },
                checkBool: function bjs_checkBool() {
                    const ret = instance.exports.bjs_checkBool();
                    return ret !== 0;
                },
            };
            _exports = exports;
            return exports;
        },
    }
}