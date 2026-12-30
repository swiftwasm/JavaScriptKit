// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let strStack = [];
    let i32Stack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT7CatalogT5Entry = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.title);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            return { title: string };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT5Entry = () => ({
        lower: (value) => {
            i32Stack.push((value.identifier | 0));
        },
        lift: () => {
            const int = i32Stack.pop();
            return { identifier: int };
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_struct_lower_Catalog_Entry"] = function(objectId) {
                structHelpers.M10TestModuleT7CatalogT5Entry.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Catalog_Entry"] = function() {
                const value = structHelpers.M10TestModuleT7CatalogT5Entry.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Entry"] = function(objectId) {
                structHelpers.M10TestModuleT5Entry.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Entry"] = function() {
                const value = structHelpers.M10TestModuleT5Entry.lift();
                return swift.memory.retain(value);
            }
            bjs["bjs_core_register_type_handles"] = function() {};
            bjs["bjs_TestModule_register_type_handles"] = function() {};
            bjs["swift_js_closure_unregister"] = function(funcRef) {}
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;
        },
        /** @param {WebAssembly.Instance} instance */
        createExports: (instance) => {
            const js = swift.memory.heap;
            const __bjs_helpers_M10TestModuleT7CatalogT5Entry = __bjs_createStructHelpers_M10TestModuleT7CatalogT5Entry();
            structHelpers.M10TestModuleT7CatalogT5Entry = __bjs_helpers_M10TestModuleT7CatalogT5Entry;

            const __bjs_helpers_M10TestModuleT5Entry = __bjs_createStructHelpers_M10TestModuleT5Entry();
            structHelpers.M10TestModuleT5Entry = __bjs_helpers_M10TestModuleT5Entry;

            const exports = {
                takeEntry: function bjs_takeEntry(entry) {
                    structHelpers.M10TestModuleT5Entry.lower(entry);
                    instance.exports.bjs_takeEntry();
                    const structValue = structHelpers.M10TestModuleT5Entry.lift();
                    return structValue;
                },
                takeCatalogEntry: function bjs_takeCatalogEntry(entry) {
                    structHelpers.M10TestModuleT7CatalogT5Entry.lower(entry);
                    instance.exports.bjs_takeCatalogEntry();
                    const structValue = structHelpers.M10TestModuleT7CatalogT5Entry.lift();
                    return structValue;
                },
                Catalog: {
                    Entry: {
                        init: function(title) {
                            const titleBytes = textEncoder.encode(title);
                            const titleId = swift.memory.retain(titleBytes);
                            instance.exports.bjs_Catalog_Entry_init(titleId, titleBytes.length);
                            const structValue = structHelpers.M10TestModuleT7CatalogT5Entry.lift();
                            return structValue;
                        },
                    },
                },
                Entry: {
                    init: function(identifier) {
                        instance.exports.bjs_Entry_init(identifier);
                        const structValue = structHelpers.M10TestModuleT5Entry.lift();
                        return structValue;
                    },
                },
            };
            _exports = exports;
            return exports;
        },
    }
}