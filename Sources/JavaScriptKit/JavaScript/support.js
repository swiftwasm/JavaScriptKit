/**
 * Converts any value to a string. `String()` throws for objects without a usable
 * `toString`, such as `Object.create(null)`.
 */
export function describe(value) {
    try {
        return String(value);
    } catch {}
    try {
        return Object.prototype.toString.call(value);
    } catch {
        // `Symbol.toStringTag` can throw too
        return "[object]";
    }
}

/** Counts the elements of `array`, not including holes. */
export function countElements(array) {
    let count = 0;
    array.forEach(() => count++);
    return count;
}

/** `Promise.withResolvers()`, which older engines lack. */
export function makePromiseWithResolvers() {
    let resolve, reject;
    const promise = new Promise((_resolve, _reject) => {
        resolve = _resolve;
        reject = _reject;
    });
    return { promise, resolve, reject };
}
