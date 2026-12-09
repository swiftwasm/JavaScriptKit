// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface ClosureNode {
    load(): Promise<ClosureNode>;
}
export type Exports = {
    exportAsync(ref: any, borrowed: ClosureNode): Promise<any>;
    exportOptionalAsync(node: ClosureNode | null): Promise<ClosureNode | null>;
    exportVoidAsync(ref: any): Promise<void>;
    exportClosure(body: (arg0: any) => any): void;
    exportAsyncClosure(body: (arg0: any) => Promise<any>): void;
}
export type Imports = {
    importAsync(): Promise<any>;
    importOptionalAsync(): Promise<ClosureNode | null>;
    importBorrowingClosure(body: (arg0: any) => void): void;
    importConsumingClosure(body: (arg0: any, arg1: ClosureNode | null) => ClosureNode | null): void;
    importEscapingClosure(body: (arg0: ClosureNode) => void): void;
    importReturnedClosure(): (arg0: ClosureNode) => any;
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;