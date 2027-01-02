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

export const get = (object, key) => object[key];
/** Unlike `Reflect.set`, throws if the property cannot be written. */
export const set = (object, key, value) => {
    object[key] = value;
};
export const isInstance = (object, constructor) =>
    object instanceof constructor;
export const strictEquals = (lhs, rhs) => lhs === rhs;
export const looseEquals = (lhs, rhs) => lhs == rhs;
export const createObject = () => ({});

export const isObject = (value) =>
    (typeof value === "object" && value !== null) ||
    typeof value === "function";
export const isString = (value) => typeof value === "string";
export const isNumber = (value) => typeof value === "number";
export const isSymbol = (value) => typeof value === "symbol";
export const isBigInt = (value) => typeof value === "bigint";
export const numberOrNaN = (value) => (typeof value === "number" ? value : NaN);
export const stringValue = (value) =>
    typeof value === "string" ? value : null;

/** Bridges a value as another Swift type. The declaration picks the types. */
export const identity = (value) => value;

/** Joins two 32-bit halves for engines without BigInt integration in WebAssembly. */
export const bigIntFromParts = (lower, upper, isSigned) =>
    (isSigned ? BigInt.asIntN : BigInt.asUintN)(
        64,
        (BigInt(upper) << BigInt(32)) | BigInt(lower),
    );

let releasedClosureError;

/** Makes a function that passes its arguments to `body` as one array. */
export const variadic =
    (body) =>
    (...args) => {
        const result = body(args);
        if (releasedClosureError !== undefined) {
            const error = releasedClosureError;
            releasedClosureError = undefined;
            throw error;
        }
        return result;
    };

/** Makes the function from `variadic` that is running throw after its body returns. */
export function reportReleasedClosure(file, line) {
    releasedClosureError = new Error(
        `The closure has already been released by Swift. It was created at ${file}:${line}`,
    );
}
