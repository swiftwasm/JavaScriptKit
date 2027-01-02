// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface ImportStaticProperties {
    version: number;
}
export interface WellKnownSymbols {
}
export interface StaticUniqueRef {
}
export type Exports = {
}
export type Imports = {
    ImportStaticProperties: {
        version: string;
        readonly shared: ImportStaticProperties | null;
        readonly "max-count": number;
        "log-level": any;
    }
    StaticUniqueRef: {
        readonly count: number;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;