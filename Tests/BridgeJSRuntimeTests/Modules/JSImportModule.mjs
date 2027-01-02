export function moduleAdd(lhs, rhs) {
    return lhs + rhs;
}

export function renamedFunction() {
    return "loaded from a module";
}

export function moduleThrow() {
    throw new Error("module failure");
}

export const version = "module-v1";

export function moduleThrowValue(value) {
    throw value;
}

/** Returns what `callback` throws. */
export function moduleCatch(callback) {
    try {
        callback();
    } catch (error) {
        return error;
    }
    return "nothing thrown";
}

export class ModuleThrower {
    get value() {
        throw "getter";
    }
    set value(value) {
        throw value;
    }
    method() {
        throw "method";
    }
}
