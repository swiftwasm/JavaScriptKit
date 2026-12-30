// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const SignalValues = {
    Start: 0,
    Stop: 1,
};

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
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_SignalControls_roundTrip_static"] = function bjs_SignalControls_roundTrip_static(signal) {
                try {
                    let ret = imports.SignalControls.roundTrip(signal);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_SignalControls_send"] = function bjs_SignalControls_send(self, signal) {
                try {
                    swift.memory.getObject(self).send(signal);
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_SignalControls_current"] = function bjs_SignalControls_current(self) {
                try {
                    let ret = swift.memory.getObject(self).current();
                    return ret;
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
                Signal: SignalValues,
            };
            _exports = exports;
            return exports;
        },
    }
}