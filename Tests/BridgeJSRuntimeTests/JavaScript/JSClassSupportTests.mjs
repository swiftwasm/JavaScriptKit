export class JSClassWithArrayMembers {
    constructor(numbers, labels) {
        this.numbers = numbers;
        this.labels = labels;
        this.peer = null;
    }
    isPeer(other) {
        return this.peer === other;
    }
    concatNumbers(values) {
        return [...this.numbers, ...values];
    }
    concatLabels(values) {
        return [...this.labels, ...values];
    }
    firstLabel(values) {
        const merged = [...values, ...this.labels];
        return merged.length > 0 ? merged[0] : "";
    }
};

export class JSClassWithStaticProperties {
    static version = "1.0";
    static shared = new JSClassWithStaticProperties();
    static get failing() {
        throw new Error("get");
    }
    static set failing(value) {
        throw new Error("set");
    }
    version = 1;
}

/**
 * @returns {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Imports["JSClassSupportImports"]}
 */
export function getImports(importsContext) {
    return {
        makeJSClassWithArrayMembers: (numbers, labels) => {
            return new JSClassWithArrayMembers(numbers, labels);
        },
        roundTripOptionalJSClass: (value) => {
            if (value !== null && !(value instanceof JSClassWithArrayMembers)) {
                throw new Error("Expected JSClassWithArrayMembers or null");
            }
            return value;
        },
        roundTripUndefinedOrJSClass: (value) => {
            if (value !== undefined && !(value instanceof JSClassWithArrayMembers)) {
                throw new Error("Expected JSClassWithArrayMembers or undefined");
            }
            return value;
        },
    };
}