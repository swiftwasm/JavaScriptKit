// @ts-check
import assert from "node:assert";

export class JSUniqueRefHolder {
    constructor(ref) {
        this.ref = ref;
    }
    exchange(ref) {
        const old = this.ref;
        this.ref = ref;
        return old;
    }
}

/**
 * @returns {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Imports["JSUniqueRefSupportImports"]}
 */
export function getImports(importsContext) {
    const liveReferenceCount = () => {
        const memory = importsContext._swift.memory;
        return memory._values.length - memory._freeSlotStack.length;
    };
    return {
        makeObject: (value) => ({ value }),
        readValue: (ref) => ref.value,
        consumeValue: (ref) => ref.value,
        roundTripOptional: (ref) => ref,
        throwInsteadOfReturning: () => {
            throw new Error("TestError");
        },
        readValuesAsync: async (ref, optional) => {
            await Promise.resolve();
            return ref.value + (optional?.value ?? 0);
        },
        liveReferenceCount,
        runJSUniqueRefExportTests: () => {
            const exports = importsContext.getExports();
            if (!exports) {
                throw new Error("No exports!?");
            }
            // Swift caches the `Error` constructor the first time it creates a `JSError`.
            assert.throws(() => exports.throwOrRoundTripJSUniqueRef({}, true), /TestError/);
            const before = liveReferenceCount();
            runExportTests(exports);
            assert.equal(liveReferenceCount(), before);
        },
    };
}

/**
 * @param {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Exports} exports
 */
function runExportTests(exports) {
    const object = { value: 42 };
    assert.equal(exports.readJSUniqueRef(object), 42);
    exports.dropJSUniqueRef(object);
    assert.equal(exports.roundTripJSUniqueRef(object), object);

    assert.equal(exports.roundTripOptionalJSUniqueRef(object), object);
    assert.equal(exports.roundTripOptionalJSUniqueRef(null), null);

    assert.equal(exports.throwOrRoundTripJSUniqueRef(object, false), object);
    assert.throws(() => exports.throwOrRoundTripJSUniqueRef(object, true), /TestError/);

    const other = { value: 1 };
    const owner = new exports.JSUniqueRefOwner(object);
    assert.equal(owner.replace(other), object);
    assert.equal(owner.replace(null), other);
    assert.equal(owner.replace(object), null);
    owner.release();
}
