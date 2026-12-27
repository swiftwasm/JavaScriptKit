// @ts-check

import assert from 'node:assert';

/**
 * @returns {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Imports["SpanParameterImports"]}
 */
export function getImports(importsContext) {
    return {
        jsSumUInt8: (values) => {
            assert.ok(values instanceof Uint8Array);
            return values.reduce((sum, value) => sum + value, 0);
        },
        jsSumFloat: (values) => {
            assert.ok(values instanceof Float32Array);
            return values.reduce((sum, value) => sum + value, 0);
        },
        jsIsViewOfWasmMemory: (values) => values.buffer === importsContext.getInstance().exports.memory.buffer,
        jsScale: (source, factor, label, destination) => {
            assert.ok(source instanceof Int16Array);
            assert.ok(destination instanceof Float64Array);
            source.forEach((value, index) => { destination[index] = value * factor; });
            return label;
        },
        jsFillThenThrow: (values) => {
            values.fill(-1);
            throw new Error("after fill");
        },
    };
}

export class SpanHeaderStore {
    /** @param {Uint8Array} header */
    constructor(header) {
        this.header = header.slice();
    }
    /** @param {Uint8Array} bytes */
    readHeader(bytes) {
        bytes.set(this.header);
    }
}
