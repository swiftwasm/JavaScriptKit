export function observePromise(promise, resume) {
    promise.then(
        (value) => resume(true, value),
        (error) => resume(false, error),
    );
}

export function makeScheduler(microtask, resume) {
    let post;
    let resolved;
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

function hostTaskScheduler(resume) {
    const immediate = globalThis.setImmediate;
    if (typeof immediate === "function") return () => immediate(resume);
    if (typeof MessageChannel === "function") {
        const { port1, port2 } = new MessageChannel();
        port2.onmessage = resume;
        return () => port1.postMessage(undefined);
    }
    return () => setTimeout(resume, 0);
}
