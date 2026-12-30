// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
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
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;
        },
        /** @param {WebAssembly.Instance} instance */
        createExports: (instance) => {
            const js = swift.memory.heap;
            const exports = {
                processBytes: function bjs_processBytes(data) {
                    const ret = instance.exports.bjs_processBytes(swift.memory.retain(data));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                processFloats: function bjs_processFloats(data) {
                    const ret = instance.exports.bjs_processFloats(swift.memory.retain(data));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                processGenericDoubles: function bjs_processGenericDoubles(data) {
                    const ret = instance.exports.bjs_processGenericDoubles(swift.memory.retain(data));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
                processGenericInts: function bjs_processGenericInts(data) {
                    const ret = instance.exports.bjs_processGenericInts(swift.memory.retain(data));
                    const ret1 = swift.memory.getObject(ret);
                    swift.memory.release(ret);
                    return ret1;
                },
            };
            _exports = exports;
            return exports;
        },
    }
}