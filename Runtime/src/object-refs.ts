import { pointer, ref } from "./types.js";

export function decodeObjectRefs(
    ptr: pointer,
    length: number,
    memory: DataView,
): ref[] {
    const basePtr = ptr >>> 0;
    const count = length >>> 0;
    const result: ref[] = new Array(count);
    for (let i = 0; i < count; i++) {
        result[i] = memory.getUint32(basePtr + 4 * i, true);
    }
    return result;
}
