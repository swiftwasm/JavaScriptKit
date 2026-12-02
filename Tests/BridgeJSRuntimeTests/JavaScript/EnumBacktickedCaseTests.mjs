// @ts-check

import assert from 'node:assert';
import {
    KeywordModeValues,
    KeywordThemeValues,
    KeywordPayloadValues,
} from '../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.js';

/**
 * @returns {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Imports["EnumBacktickedCaseImports"]}
 */
export function getImports(importsContext) {
    return {
        jsRoundTripKeywordMode: (value) => value,
        jsRoundTripKeywordTheme: (value) => value,
        jsKeywordThemeRawValue: (value) => value,
        runJsEnumBacktickedCaseTests: () => {
            const exports = importsContext.getExports();
            if (!exports) { throw new Error("No exports!?"); }
            runJsEnumBacktickedCaseTests(exports);
        },
    };
}

/**
 * @param {import('../../../.build/plugins/PackageToJS/outputs/PackageTests/bridge-js.d.ts').Exports} rootExports
 */
function runJsEnumBacktickedCaseTests(rootExports) {
    const exports = rootExports.EnumBacktickedCaseExports;

    assert.equal(KeywordThemeValues.Default, "default");
    assert.equal(KeywordThemeValues.Return, "return");
    assert.equal(KeywordThemeValues.Plain, "plain");

    assert.equal(exports.roundTripKeywordMode(), KeywordModeValues.Default);
    assert.equal(exports.roundTripKeywordMode(KeywordModeValues.Class), KeywordModeValues.Class);
    assert.equal(exports.roundTripKeywordTheme(), KeywordThemeValues.Default);
    assert.equal(exports.roundTripKeywordTheme(KeywordThemeValues.Return), KeywordThemeValues.Return);

    const defaultPayload = { tag: KeywordPayloadValues.Tag.Default, param0: 42 };
    assert.deepEqual(exports.roundTripKeywordPayload(defaultPayload), defaultPayload);
    const casePayload = { tag: KeywordPayloadValues.Tag.Case, param0: "value" };
    assert.deepEqual(exports.roundTripKeywordPayload(casePayload), casePayload);
}
