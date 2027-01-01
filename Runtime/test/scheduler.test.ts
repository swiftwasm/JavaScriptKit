import { afterEach, expect, test, vi } from "vitest";
import {
    makeScheduler,
    observePromise,
} from "../../Sources/JavaScriptEventLoop/JavaScript/scheduler.js";

afterEach(() => {
    vi.useRealTimers();
    vi.unstubAllGlobals();
});

function scheduler(log: string[], name = "microtask") {
    return makeScheduler(
        () => log.push(name),
        () => log.push("drain"),
    );
}

test("each runtime keeps its own callback and JS microtask order", async () => {
    const log: string[] = [];
    const first = scheduler(log, "first");
    const second = scheduler(log, "second");
    first.enqueueMicrotask();
    Promise.resolve().then(() => log.push("other"));
    second.enqueueMicrotask();
    first.enqueueMicrotask();
    expect(log).toEqual([]);
    await Promise.resolve();
    expect(log).toEqual(["first", "other", "second", "first"]);
});

test("microtasks run while queueMicrotask is faked", async () => {
    vi.useFakeTimers({ toFake: ["queueMicrotask"] });
    const log: string[] = [];
    const loop = scheduler(log);
    loop.enqueueMicrotask();
    loop.enqueueMicrotask();
    expect(log).toEqual([]);
    await Promise.resolve();
    expect(log).toEqual(["microtask", "microtask"]);
});

test("host tasks reuse a MessageChannel when setImmediate is unavailable", () => {
    vi.stubGlobal("setImmediate", undefined);
    let channels = 0;
    const messages: (() => void)[] = [];
    vi.stubGlobal(
        "MessageChannel",
        class {
            constructor() {
                channels++;
            }
            port2 = { onmessage: () => {} };
            port1 = { postMessage: () => messages.push(this.port2.onmessage) };
        },
    );
    const log: string[] = [];
    const loop = scheduler(log);
    loop.continueJobDrain();
    messages.shift()!();
    loop.continueJobDrain();
    messages.shift()!();
    expect(channels).toBe(1);
    expect(log).toEqual(["drain", "drain"]);
});

test("host tasks fall back to timers", () => {
    vi.stubGlobal("setImmediate", undefined);
    vi.stubGlobal("MessageChannel", undefined);
    const schedule = vi.fn();
    vi.stubGlobal("setTimeout", schedule);
    const log: string[] = [];
    scheduler(log).continueJobDrain();
    expect(schedule).toHaveBeenCalledWith(expect.any(Function), 0);
    schedule.mock.calls[0][0]();
    expect(log).toEqual(["drain"]);
});

test("Promise reactions share a callback and discard the child Promise", async () => {
    const outcomes: unknown[] = [];
    const callback = (ok: boolean, value: unknown) =>
        outcomes.push([ok, value]);
    const value = {};
    for (const promise of [Promise.resolve(value), Promise.reject(value)]) {
        expect(observePromise(promise, callback)).toBeUndefined();
    }
    await Promise.resolve();
    expect(outcomes).toEqual([
        [true, value],
        [false, value],
    ]);
});
