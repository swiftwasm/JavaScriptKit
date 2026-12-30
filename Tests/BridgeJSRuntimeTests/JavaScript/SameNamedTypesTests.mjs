// @ts-check

import assert from 'node:assert';

/**
 * @param {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Exports} exports
 */
export function runSameNamedTypesWork(exports) {
    const { RuntimeSameName: runtime, SupportSameName: support } = exports;

    assert.deepStrictEqual(runtime.copyMarker({ x: 1, y: 2 }), { x: 1, y: 2 });
    assert.deepStrictEqual(support.copyMarker({ label: "a" }), { label: "a" });
    assert.deepStrictEqual(runtime.measureMarker({ label: "abc" }), { x: 3, y: 0 });

    const line = { tag: runtime.Figure.Tag.Line, param0: 7 };
    assert.deepStrictEqual(runtime.roundTripFigure(line), line);
    const text = { tag: support.Figure.Tag.Text, param0: "t" };
    assert.deepStrictEqual(support.roundTripFigure(text), text);

    const supportCounter = new support.Counter("g");
    const runtimeCounter = runtime.startCounter(supportCounter);
    assert.ok(runtimeCounter instanceof runtime.Counter);
    assert.equal(runtimeCounter.next(), 3);
    assert.equal(supportCounter.next(), "g++");
    runtimeCounter.release();
    supportCounter.release();
}
