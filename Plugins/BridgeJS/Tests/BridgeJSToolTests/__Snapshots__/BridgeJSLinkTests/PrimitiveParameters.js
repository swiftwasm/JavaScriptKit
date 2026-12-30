// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;

    let _exports = null;

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            const imports = options.getImports(importsContext);
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_check"] = function bjs_check(a, b) {
                try {
                    imports.check(a, b !== 0);
                } catch (error) {
                    setException(error);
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
                check: function bjs_check(a, b, c, d, e) {
                    instance.exports.bjs_check(a, b, c, d, e);
                },
            };
            _exports = exports;
            return exports;
        },
    }
}