// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface Trapping {
    call(values: number[]): number[];
    name: string;
}
export interface Unwinding {
    call(values: number[]): number[];
    name: string;
}
export type Exports = {
}
export type Imports = {
    checked(value: string): string;
    trapping(value: string): string;
    unwinding(value: string): string;
    unwindingVoid(): void;
    Trapping: {
        new(name: string): Trapping;
        make(): Trapping;
    }
    Unwinding: {
        new(name: string): Unwinding;
        make(): Unwinding;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;