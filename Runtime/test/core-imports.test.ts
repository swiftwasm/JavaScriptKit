import { expect, test } from "vitest";
import { coreImports } from "../src/core-imports.js";
import { JSObjectSpace } from "../src/object-heap.js";

test("core imports use the receiver and the instance's own heap", () => {
    const first = new JSObjectSpace();
    const second = new JSObjectSpace();
    const a = coreImports(first, () => {
        throw Error("unexpected scheduler callback");
    });
    const b = coreImports(second, () => {
        throw Error("unexpected scheduler callback");
    });
    const receiver = {
        year: 1999,
        getFullYear() {
            return this.year;
        },
    };
    const id = first.retain(receiver);
    expect(second.retain(new Date(2012, 1))).toBe(id);
    expect(a.bjs_core_getFullYear(id)).toBe(1999);
    expect(b.bjs_core_getFullYear(id)).toBe(2012);
    receiver.getFullYear = () => 2027;
    expect(a.bjs_core_getFullYear(id)).toBe(2027);
});

test("core imports preserve thrown values and reject coercion", () => {
    const heap = new JSObjectSpace();
    const imports = coreImports(heap, () => {
        throw Error("unexpected scheduler callback");
    });
    const id = heap.retain({
        get length() {
            throw new Error("getter");
        },
        name: 1,
        valueOf: () => "123",
    });
    expect(() => imports.bjs_core_length(id)).toThrow("getter");
    expect(() => imports.bjs_core_name(id)).toThrow(TypeError);
    expect(() => imports.bjs_core_valueOf(id)).toThrow(TypeError);
});

test("Promise observation distinguishes fulfillment and rejection without retaining a child", async () => {
    const heap = new JSObjectSpace();
    const imports = coreImports(heap, () => {
        throw Error("unexpected scheduler callback");
    });
    const outcomes: unknown[] = [];
    const callback = heap.retain((ok: boolean, value: unknown) => {
        outcomes.push([ok, value]);
    });
    const value = {};
    for (const promise of [Promise.resolve(value), Promise.reject(value)]) {
        const id = heap.retain(promise);
        expect(imports.bjs_core_observePromise(id, callback)).toBeUndefined();
        heap.release(id);
    }
    heap.release(callback);
    await Promise.resolve();
    expect(outcomes).toEqual([
        [true, value],
        [false, value],
    ]);
});
