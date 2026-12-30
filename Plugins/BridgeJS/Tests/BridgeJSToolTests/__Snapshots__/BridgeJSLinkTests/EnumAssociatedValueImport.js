// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const PayloadSignalValues = {
    Tag: {
        Start: 0,
        Stop: 1,
        Idle: 2,
    },
};
export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    let setException;
    const textEncoder = new TextEncoder("utf-8");
    let strStack = [];
    let i32Stack = [];
    const enumHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createEnumHelpers_M10TestModuleT13PayloadSignal = () => ({
        lower: (value) => {
            const enumTag = value.tag;
            switch (enumTag) {
                case PayloadSignalValues.Tag.Start: {
                    const bytes = textEncoder.encode(value.param0);
                    const id = swift.memory.retain(bytes);
                    i32Stack.push(bytes.length);
                    i32Stack.push(id);
                    return PayloadSignalValues.Tag.Start;
                }
                case PayloadSignalValues.Tag.Stop: {
                    i32Stack.push((value.param0 | 0));
                    return PayloadSignalValues.Tag.Stop;
                }
                case PayloadSignalValues.Tag.Idle: {
                    return PayloadSignalValues.Tag.Idle;
                }
                default: throw new Error("Unknown PayloadSignalValues tag: " + String(enumTag));
            }
        },
        lift: (tag) => {
            tag = tag | 0;
            switch (tag) {
                case PayloadSignalValues.Tag.Start: {
                    const string = strStack.pop();
                    return { tag: PayloadSignalValues.Tag.Start, param0: string };
                }
                case PayloadSignalValues.Tag.Stop: {
                    const int = i32Stack.pop();
                    return { tag: PayloadSignalValues.Tag.Stop, param0: int };
                }
                case PayloadSignalValues.Tag.Idle: return { tag: PayloadSignalValues.Tag.Idle };
                default: throw new Error("Unknown PayloadSignalValues tag returned from Swift: " + String(tag));
            }
        }
    });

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
            TestModule["bjs_PayloadSignalControls_roundTrip_static"] = function bjs_PayloadSignalControls_roundTrip_static(signal) {
                try {
                    const enumValue = enumHelpers.M10TestModuleT13PayloadSignal.lift(signal);
                    let ret = imports.PayloadSignalControls.roundTrip(enumValue);
                    const caseId = enumHelpers.M10TestModuleT13PayloadSignal.lower(ret);
                    return caseId;
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_PayloadSignalControls_send"] = function bjs_PayloadSignalControls_send(self, signal) {
                try {
                    const enumValue = enumHelpers.M10TestModuleT13PayloadSignal.lift(signal);
                    swift.memory.getObject(self).send(enumValue);
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_PayloadSignalControls_current"] = function bjs_PayloadSignalControls_current(self) {
                try {
                    let ret = swift.memory.getObject(self).current();
                    const caseId = enumHelpers.M10TestModuleT13PayloadSignal.lower(ret);
                    return caseId;
                } catch (error) {
                    setException(error);
                }
            }
            TestModule["bjs_PayloadSignalControls_roundTripOptional"] = function bjs_PayloadSignalControls_roundTripOptional(self, signalIsSome, signalCaseId) {
                try {
                    let optResult;
                    if (signalIsSome) {
                        const enumValue = enumHelpers.M10TestModuleT13PayloadSignal.lift(signalCaseId);
                        optResult = enumValue;
                    } else {
                        optResult = null;
                    }
                    let ret = swift.memory.getObject(self).roundTripOptional(optResult);
                    const isSome = ret != null;
                    if (isSome) {
                        const caseId = enumHelpers.M10TestModuleT13PayloadSignal.lower(ret);
                        return caseId;
                    } else {
                        return -1;
                    }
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
            const __bjs_helpers_M10TestModuleT13PayloadSignal = __bjs_createEnumHelpers_M10TestModuleT13PayloadSignal();
            enumHelpers.M10TestModuleT13PayloadSignal = __bjs_helpers_M10TestModuleT13PayloadSignal;

            const exports = {
                PayloadSignal: PayloadSignalValues,
            };
            _exports = exports;
            return exports;
        },
    }
}