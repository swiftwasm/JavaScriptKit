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
            TestModule["bjs_StaticBox_create_static"] = function bjs_StaticBox_create_static(value) {
                try {
                    let ret = imports.StaticBox.create(value);
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_StaticBox_value_static"] = function bjs_StaticBox_value_static() {
                try {
                    let ret = imports.StaticBox.value();
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_StaticBox_makeDefault_static"] = function bjs_StaticBox_makeDefault_static() {
                try {
                    let ret = imports.StaticBox.makeDefault();
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_StaticBox_dashed_static"] = function bjs_StaticBox_dashed_static() {
                try {
                    let ret = imports.StaticBox["with-dashes"]();
                    return swift.memory.retain(ret);
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_StaticBox_value"] = function bjs_StaticBox_value(self) {
                try {
                    let ret = swift.memory.getObject(self).value();
                    return ret;
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_WithCtor_init"] = function bjs_WithCtor_init(value) {
                try {
                    return swift.memory.retain(new imports.WithCtor(value));
                } catch (error) {
                    setException(error);
                    return 0
                }
            }
            TestModule["bjs_WithCtor_create_static"] = function bjs_WithCtor_create_static(value) {
                try {
                    let ret = imports.WithCtor.create(value);
                    return swift.memory.retain(ret);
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