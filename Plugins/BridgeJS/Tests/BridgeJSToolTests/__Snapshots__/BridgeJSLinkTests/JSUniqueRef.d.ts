// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

/// Represents a Swift heap object like a class instance or an actor instance.
export interface SwiftHeapObject {
    /// Release the heap object.
    ///
    /// Note: Calling this method will release the heap object and it will no longer be accessible.
    release(): void;
}
export interface UniqueRefOwner extends SwiftHeapObject {
    replace(ref: any | null): any | null;
}
export interface UniqueRefHolder {
    exchange(ref: any): any;
    ref: any;
}
export type Exports = {
    exportBorrow(ref: any): void;
    exportRoundTrip(ref: any): any;
    exportOptionalRoundTrip(ref: any | null): any | null;
    exportThrows(ref: any): any;
    UniqueRefOwner: {
        new(ref: any): UniqueRefOwner;
    },
}
export type Imports = {
    importBorrow(ref: any): void;
    importConsume(ref: any): void;
    importReturn(): any;
    importOptional(ref: any | null, other: any | null): any | null;
    importAsync(ref: any, optional: any | null): Promise<void>;
    UniqueRefHolder: {
        new(ref: any): UniqueRefHolder;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;