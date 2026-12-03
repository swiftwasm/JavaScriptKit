// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface UniqueNode {
    append(child: UniqueNode): void;
    replace(old: UniqueNode, _new: UniqueNode | null): UniqueNode | null;
    load(): Promise<string>;
    name: string;
    parent: UniqueNode;
}
export type Exports = {
    exportNode(node: UniqueNode): UniqueNode;
    exportOptionalNode(node: UniqueNode | null): UniqueNode | null;
    exportBorrowedNode(node: UniqueNode): void;
}
export type Imports = {
    importNode(node: UniqueNode): UniqueNode;
    UniqueNode: {
        new(name: string): UniqueNode;
        named(name: string): UniqueNode;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;