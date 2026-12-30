// The JavaScript operations behind the dynamic `JSObject` API, which JavaScript has no function for
// or whose `Reflect` counterpart behaves differently. BridgeJS converts the arguments and results.

export const get = (object, key) => object[key];
// `Reflect.set` returns false instead of throwing when the property cannot be written.
export const set = (object, key, value) => {
    object[key] = value;
};
export const isInstance = (object, constructor) => object instanceof constructor;
export const strictEquals = (lhs, rhs) => lhs === rhs;
export const looseEquals = (lhs, rhs) => lhs == rhs;
export const createObject = () => ({});
/** Bridges a value as another Swift type. The declaration picks the types. */
export const identity = (value) => value;

/** Joins two 32-bit halves for engines without BigInt integration in WebAssembly. */
export const bigIntFromParts = (lower, upper, isSigned) =>
    (isSigned ? BigInt.asIntN : BigInt.asUintN)(
        64,
        (BigInt(upper) << BigInt(32)) | BigInt(lower),
    );

/** Swift receives the arguments as one array. */
export const variadic = (body) => (...args) => body(args);
