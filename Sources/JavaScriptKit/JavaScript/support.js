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
