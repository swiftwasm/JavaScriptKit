/** Bridges a value as another Swift type. The declaration picks the types. */
export const identity = (value) => value;
/** Negative values become 0. */
export const toUnsigned = (value) => (value < 0 ? BigInt(0) : value);
