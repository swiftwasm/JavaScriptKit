// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const KindValues = {
    Circle: "circle",
    Square: "square",
};

export const VariantValues = {
    Button: "button",
    Slider: "slider",
};

export const AlignmentValues = {
    Leading: "leading",
    Trailing: "trailing",
};

export async function createInstantiator(options, swift) {
    let instance;
    let memory;
    const textEncoder = new TextEncoder("utf-8");
    let strStack = [];
    let i32Stack = [];
    const structHelpers = {};
    let bjs = null;

    let _exports = null;
    const __bjs_createStructHelpers_M10TestModuleT5Shape = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.label);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            return { label: string };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT6Widget = () => ({
        lower: (value) => {
            const bytes = textEncoder.encode(value.name);
            const id = swift.memory.retain(bytes);
            i32Stack.push(bytes.length);
            i32Stack.push(id);
        },
        lift: () => {
            const string = strStack.pop();
            return { name: string };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT6WidgetT6Layout = () => ({
        lower: (value) => {
            i32Stack.push((value.padding | 0));
        },
        lift: () => {
            const int = i32Stack.pop();
            return { padding: int };
        }
    });
    const __bjs_createStructHelpers_M10TestModuleT6WidgetT6Bounds = () => ({
        lower: (value) => {
            i32Stack.push((value.width | 0));
            i32Stack.push((value.height | 0));
        },
        lift: () => {
            const int = i32Stack.pop();
            const int1 = i32Stack.pop();
            return { width: int1, height: int };
        }
    });

    return {
        /**
         * @param {WebAssembly.Imports} importObject
         */
        addImports: (importObject, importsContext) => {
            bjs = {};
            importObject["bjs"] = bjs;
            bjs["swift_js_struct_lower_Shape"] = function(objectId) {
                structHelpers.M10TestModuleT5Shape.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Shape"] = function() {
                const value = structHelpers.M10TestModuleT5Shape.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Widget"] = function(objectId) {
                structHelpers.M10TestModuleT6Widget.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Widget"] = function() {
                const value = structHelpers.M10TestModuleT6Widget.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Widget_Layout"] = function(objectId) {
                structHelpers.M10TestModuleT6WidgetT6Layout.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Widget_Layout"] = function() {
                const value = structHelpers.M10TestModuleT6WidgetT6Layout.lift();
                return swift.memory.retain(value);
            }
            bjs["swift_js_struct_lower_Widget_Bounds"] = function(objectId) {
                structHelpers.M10TestModuleT6WidgetT6Bounds.lower(swift.memory.getObject(objectId));
            }
            bjs["swift_js_struct_lift_Widget_Bounds"] = function() {
                const value = structHelpers.M10TestModuleT6WidgetT6Bounds.lift();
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
            const __bjs_helpers_M10TestModuleT5Shape = __bjs_createStructHelpers_M10TestModuleT5Shape();
            structHelpers.M10TestModuleT5Shape = __bjs_helpers_M10TestModuleT5Shape;

            const __bjs_helpers_M10TestModuleT6Widget = __bjs_createStructHelpers_M10TestModuleT6Widget();
            structHelpers.M10TestModuleT6Widget = __bjs_helpers_M10TestModuleT6Widget;

            const __bjs_helpers_M10TestModuleT6WidgetT6Layout = __bjs_createStructHelpers_M10TestModuleT6WidgetT6Layout();
            structHelpers.M10TestModuleT6WidgetT6Layout = __bjs_helpers_M10TestModuleT6WidgetT6Layout;

            const __bjs_helpers_M10TestModuleT6WidgetT6Bounds = __bjs_createStructHelpers_M10TestModuleT6WidgetT6Bounds();
            structHelpers.M10TestModuleT6WidgetT6Bounds = __bjs_helpers_M10TestModuleT6WidgetT6Bounds;

            const exports = {
                Shape: {
                    init: function(label) {
                        const labelBytes = textEncoder.encode(label);
                        const labelId = swift.memory.retain(labelBytes);
                        instance.exports.bjs_Shape_init(labelId, labelBytes.length);
                        const structValue = structHelpers.M10TestModuleT5Shape.lift();
                        return structValue;
                    },
                    Kind: KindValues,
                },
                Widget: {
                    init: function(name) {
                        const nameBytes = textEncoder.encode(name);
                        const nameId = swift.memory.retain(nameBytes);
                        instance.exports.bjs_Widget_init(nameId, nameBytes.length);
                        const structValue = structHelpers.M10TestModuleT6Widget.lift();
                        return structValue;
                    },
                    Variant: VariantValues,
                    Bounds: {
                        init: function(width, height) {
                            instance.exports.bjs_Widget_Bounds_init(width, height);
                            const structValue = structHelpers.M10TestModuleT6WidgetT6Bounds.lift();
                            return structValue;
                        },
                        get dimensions() {
                            const ret = instance.exports.bjs_Widget_Bounds_static_dimensions_get();
                            return ret;
                        },
                        zero: function() {
                            instance.exports.bjs_Widget_Bounds_static_zero();
                            const structValue = structHelpers.M10TestModuleT6WidgetT6Bounds.lift();
                            return structValue;
                        },
                    },
                    Layout: {
                        Alignment: AlignmentValues,
                    },
                },
            };
            _exports = exports;
            return exports;
        },
    }
}