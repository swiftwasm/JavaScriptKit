// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

import { moduleAdd as __bjs_import_0_moduleAdd, renamedFunction as __bjs_import_0_renamedFunction, version as __bjs_import_0_version } from "./bridge-js-modules/TestModule/Modules/JSImportModule.mjs";
import { ModuleCounter as __bjs_import_1_ModuleCounter } from "./bridge-js-modules/TestModule/Modules/ModuleCounter.mjs";

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    const textEncoder = new TextEncoder("utf-8");
    let tmpRetBytes;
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
            const TestModule = importObject["TestModule"] = importObject["TestModule"] || {};
            TestModule["bjs_moduleVersion_get"] = function bjs_moduleVersion_get() {
                try {
                    let ret = __bjs_import_0_version;
                    tmpRetBytes = textEncoder.encode(ret);
                    return tmpRetBytes.length;
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_moduleAdd"] = function bjs_moduleAdd(lhs, rhs) {
                try {
                    let ret = __bjs_import_0_moduleAdd(lhs, rhs);
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_moduleRenamed"] = function bjs_moduleRenamed() {
                try {
                    let ret = __bjs_import_0_renamedFunction();
                    tmpRetBytes = textEncoder.encode(ret);
                    return tmpRetBytes.length;
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_ModuleCounter_init"] = function bjs_ModuleCounter_init(value) {
                try {
                    return swift.memory.retain(new __bjs_import_1_ModuleCounter(value));
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_ModuleCounter_value_get"] = function bjs_ModuleCounter_value_get(self) {
                try {
                    let ret = swift.memory.getObject(self).value;
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_ModuleCounter_value_set"] = function bjs_ModuleCounter_value_set(self, newValue) {
                try {
                    swift.memory.getObject(self).value = newValue;
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_ModuleCounter_create_static"] = function bjs_ModuleCounter_create_static(value) {
                try {
                    let ret = __bjs_import_1_ModuleCounter.create(value);
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_ModuleCounter_increment"] = function bjs_ModuleCounter_increment(self) {
                try {
                    let ret = swift.memory.getObject(self).increment();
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
            };
            _exports = exports;
            return exports;
        },
    }
}