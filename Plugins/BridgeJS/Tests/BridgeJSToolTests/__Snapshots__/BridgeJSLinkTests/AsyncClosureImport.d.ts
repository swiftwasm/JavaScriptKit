// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface MessageBuffer {
}
export interface MessagePort {
    onClose(body: () => Promise<void>): void;
}
export type Exports = {
}
export type Imports = {
    importTransform(): (arg0: string) => Promise<string>;
    MessagePort: {
        new(transform: (arg0: MessageBuffer) => Promise<MessageBuffer>): MessagePort;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;