// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const DirectionValues = {
    North: 0,
    South: 1,
    East: 2,
    West: 3,
};

export const StatusValues = {
    Loading: 0,
    Success: 1,
    Error: 2,
};

export const TSDirection = {
    North: 0,
    South: 1,
    East: 2,
    West: 3,
};

export const PublicStatusValues = {
    Success: 0,
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let tmpRetOptionalInt;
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
        },
        setInstance: (i) => {
            instance = i;
            memory = instance.exports.memory;
        },
        /** @param {WebAssembly.Instance} instance */
        createExports: (instance) => {
            const js = swift.memory.heap;
            const exports = {
                setDirection: function bjs_setDirection(direction) {
                    instance.exports.bjs_setDirection(direction);
                },
                getDirection: function bjs_getDirection() {
                    const ret = instance.exports.bjs_getDirection();
                    return ret;
                },
                processDirection: function bjs_processDirection(input) {
                    const ret = instance.exports.bjs_processDirection(input);
                    return ret;
                },
                roundTripOptionalDirection: function bjs_roundTripOptionalDirection(input) {
                    const isSome = input != null;
                    instance.exports.bjs_roundTripOptionalDirection(+isSome, isSome ? input : 0);
                    const optResult = tmpRetOptionalInt;
                    tmpRetOptionalInt = undefined;
                    return optResult;
                },
                setTSDirection: function bjs_setTSDirection(direction) {
                    instance.exports.bjs_setTSDirection(direction);
                },
                getTSDirection: function bjs_getTSDirection() {
                    const ret = instance.exports.bjs_getTSDirection();
                    return ret;
                },
                roundTripOptionalTSDirection: function bjs_roundTripOptionalTSDirection(input) {
                    const isSome = input != null;
                    instance.exports.bjs_roundTripOptionalTSDirection(+isSome, isSome ? input : 0);
                    const optResult = tmpRetOptionalInt;
                    tmpRetOptionalInt = undefined;
                    return optResult;
                },
                Direction: DirectionValues,
                Status: StatusValues,
                PublicStatus: PublicStatusValues,
            };
            _exports = exports;
            return exports;
        },
    }
}