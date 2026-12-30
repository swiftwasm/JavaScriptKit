// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let ptrStack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT13PointerFields = () => ({
        lower: (value) => {
            ptrStack.push((value.raw | 0));
            ptrStack.push((value.mutRaw | 0));
            ptrStack.push((value.opaque | 0));
            ptrStack.push((value.ptr | 0));
            ptrStack.push((value.mutPtr | 0));
        },
        lift: () => {
            const pointer = ptrStack.pop();
            const pointer1 = ptrStack.pop();
            const pointer2 = ptrStack.pop();
            const pointer3 = ptrStack.pop();
            const pointer4 = ptrStack.pop();
            return { raw: pointer4, mutRaw: pointer3, opaque: pointer2, ptr: pointer1, mutPtr: pointer };
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_struct_lower_PointerFields"] = function(objectId) {
                structHelpers.M10TestModuleT13PointerFields.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_PointerFields"] = function() {
                const value = structHelpers.M10TestModuleT13PointerFields.lift();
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
            const __bjs_helpers_M10TestModuleT13PointerFields = __bjs_createStructHelpers_M10TestModuleT13PointerFields();
            structHelpers.M10TestModuleT13PointerFields = __bjs_helpers_M10TestModuleT13PointerFields;

            const exports = {
                takeUnsafeRawPointer: function bjs_takeUnsafeRawPointer(p) {
                    instance.exports.bjs_takeUnsafeRawPointer(p);
                },
                takeUnsafeMutableRawPointer: function bjs_takeUnsafeMutableRawPointer(p) {
                    instance.exports.bjs_takeUnsafeMutableRawPointer(p);
                },
                takeOpaquePointer: function bjs_takeOpaquePointer(p) {
                    instance.exports.bjs_takeOpaquePointer(p);
                },
                takeUnsafePointer: function bjs_takeUnsafePointer(p) {
                    instance.exports.bjs_takeUnsafePointer(p);
                },
                takeUnsafeMutablePointer: function bjs_takeUnsafeMutablePointer(p) {
                    instance.exports.bjs_takeUnsafeMutablePointer(p);
                },
                returnUnsafeRawPointer: function bjs_returnUnsafeRawPointer() {
                    const ret = instance.exports.bjs_returnUnsafeRawPointer();
                    return ret;
                },
                returnUnsafeMutableRawPointer: function bjs_returnUnsafeMutableRawPointer() {
                    const ret = instance.exports.bjs_returnUnsafeMutableRawPointer();
                    return ret;
                },
                returnOpaquePointer: function bjs_returnOpaquePointer() {
                    const ret = instance.exports.bjs_returnOpaquePointer();
                    return ret;
                },
                returnUnsafePointer: function bjs_returnUnsafePointer() {
                    const ret = instance.exports.bjs_returnUnsafePointer();
                    return ret;
                },
                returnUnsafeMutablePointer: function bjs_returnUnsafeMutablePointer() {
                    const ret = instance.exports.bjs_returnUnsafeMutablePointer();
                    return ret;
                },
                roundTripPointerFields: function bjs_roundTripPointerFields(value) {
                    structHelpers.M10TestModuleT13PointerFields.lower(value);
                    instance.exports.bjs_roundTripPointerFields();
                    const structValue = structHelpers.M10TestModuleT13PointerFields.lift();
                    return structValue;
                },
                PointerFields: {
                    init: function(raw, mutRaw, opaque, ptr, mutPtr) {
                        instance.exports.bjs_PointerFields_init(raw, mutRaw, opaque, ptr, mutPtr);
                        const structValue = structHelpers.M10TestModuleT13PointerFields.lift();
                        return structValue;
                    },
                },
            };
            _exports = exports;
            return exports;
        },
    }
}