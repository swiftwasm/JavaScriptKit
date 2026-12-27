// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export interface ByteSink {
    write(bytes: Uint8Array): void;
}
export type Exports = {
}
export type Imports = {
    checksum(bytes: Uint8Array): number;
    fillSamples(samples: Float32Array): void;
    scale(source: Int16Array, sourceCount: number, label: string, destination: Float64Array): number;
    ByteSink: {
        new(header: Uint8Array): ByteSink;
    }
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;