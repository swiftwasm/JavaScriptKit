// @ts-check
import assert from "node:assert";
import { NoncopyableNode } from "./JSUniqueRefSupportTests.mjs";

/**
 * @returns {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Imports["NoncopyableClosureAsyncImports"]}
 */
export function getImports(importsContext) {
    return {
        callBorrowing: (body, value) => body({ value }),
        callConsuming: (body, value) => {
            const node = value === -1 ? null : new NoncopyableNode(value);
            return body(node)?.value ?? -1;
        },
        makeBorrowingCallback: () => (node) => ({ value: node.value + 1 }),
        makeConsumingCallback: () => (ref) => ref,
        callAsyncClosure: async (body, value) => {
            const object = { value };
            assert.equal(await body(object), object);
            return value;
        },
        makeObjectAsync: async (value) => {
            await Promise.resolve();
            return { value };
        },
        roundTripNodeAsync: async (node) => {
            await Promise.resolve();
            return node;
        },
        rejectAsync: async () => {
            await Promise.resolve();
            throw new Error("TestError");
        },
        runExportTests: async () => {
            const exports = importsContext.getExports();
            if (!exports) {
                throw new Error("No exports!?");
            }
            await runExportTests(exports);
            const memory = importsContext._swift.memory;
            const liveReferenceCount = () =>
                memory._values.length - memory._freeSlotStack.length;
            const before = liveReferenceCount();
            for (let i = 0; i < 20; i++) {
                await runExportTests(exports);
            }
            // Other suites may run concurrently, so allow some slack below the references taken above.
            const growth = liveReferenceCount() - before;
            assert.ok(growth < 40, `leaked ${growth} references`);
        },
    };
}

/**
 * @param {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Exports} exports
 */
async function runExportTests(exports) {
    const object = { value: 42 };
    const node = new NoncopyableNode(7);

    assert.equal(
        exports.callNoncopyableCallback((ref) => ref, object),
        object,
    );
    assert.throws(
        () =>
            exports.callNoncopyableCallback(() => {
                throw new Error("TestError");
            }, object),
        /TestError/,
    );
    assert.equal(
        await exports.callNoncopyableAsyncCallback(async (ref) => ref, object),
        object,
    );
    await assert.rejects(
        exports.callNoncopyableAsyncCallback(async () => {
            throw new Error("TestError");
        }, object),
        /TestError/,
    );

    assert.equal(await exports.roundTripJSUniqueRefAsync(object), object);
    assert.equal(await exports.roundTripOptionalNodeAsync(node), node);
    assert.equal(await exports.roundTripOptionalNodeAsync(null), null);
    assert.equal(
        await exports.readNoncopyableNodesAsync(node, new NoncopyableNode(8)),
        78,
    );
    await assert.rejects(exports.dropAndThrowAsync(object), /TestError/);
}
