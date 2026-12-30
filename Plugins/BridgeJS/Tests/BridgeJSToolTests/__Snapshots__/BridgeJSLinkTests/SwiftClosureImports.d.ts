// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export type Exports = {
    runValidator(cb: (arg0: string) => boolean): void;
    loadEach(fetch: (arg0: string) => Promise<string>): void;
}
export type Imports = {
    applyInt(value: number, transform: (arg0: number) => number): number;
    makeAdder(base: number): (arg0: number) => number;
    applyThrowing(body: (arg0: any[]) => any): any;
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;