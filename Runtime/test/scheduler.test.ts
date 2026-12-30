import { afterEach, expect, test, vi } from "vitest";
import { makeScheduler } from "../src/scheduler.js";

afterEach(() => vi.unstubAllGlobals());

function scheduler(log: string[], name = "microtask") {
    return makeScheduler(() => ({
        swjs_run_microtask: () => log.push(name),
        swjs_continue_job_drain: () => log.push("drain"),
    }));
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

test("a resolved Promise is the fallback without queueMicrotask", async () => {
    vi.stubGlobal("queueMicrotask", undefined);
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
