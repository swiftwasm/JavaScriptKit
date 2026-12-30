import { step } from "./step.js";

const exportsBySwift = new WeakMap();

export function addToCoreImports(imports, { _swift }) {
    imports.counter = {
        count: (start) => exportsBySwift.get(_swift).counter_increment(start) + step,
    };
}

export function instrumentInstance(instance, { _swift }) {
    exportsBySwift.set(_swift, instance.exports);
}
