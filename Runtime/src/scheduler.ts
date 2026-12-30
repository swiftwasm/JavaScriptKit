import type { ExportedFunctions } from "./types.js";

// Capture each instance's exports lazily. Its imports exist before instantiation.
export function makeScheduler(
    exports: () => Pick<
        ExportedFunctions,
        "swjs_run_microtask" | "swjs_continue_job_drain"
    >,
) {
    const microtask = () => exports().swjs_run_microtask();
    const resume = () => exports().swjs_continue_job_drain();
    let post: (() => void) | undefined;
    let resolved: Promise<void> | undefined;
    return {
        enqueueMicrotask() {
            if (typeof queueMicrotask === "function") {
                queueMicrotask(microtask);
            } else {
                (resolved ??= Promise.resolve()).then(microtask);
            }
        },
        continueJobDrain() {
            post ??= hostTaskScheduler(resume);
            post();
        },
    };
}

function hostTaskScheduler(resume: () => void) {
    const immediate = (
        globalThis as { setImmediate?: (fn: () => void) => unknown }
    ).setImmediate;
    if (typeof immediate === "function") return () => immediate(resume);
    if (typeof MessageChannel === "function") {
        const { port1, port2 } = new MessageChannel();
        port2.onmessage = resume;
        return () => port1.postMessage(undefined);
    }
    return () => setTimeout(resume, 0);
}
