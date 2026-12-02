// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

export const KeywordModeValues: {
    readonly Default: 0;
    readonly Class: 1;
    readonly Plain: 2;
};
export type KeywordModeTag = typeof KeywordModeValues[keyof typeof KeywordModeValues];

export const KeywordThemeValues: {
    readonly Default: "default";
    readonly Return: "return";
    readonly Plain: "plain";
};
export type KeywordThemeTag = typeof KeywordThemeValues[keyof typeof KeywordThemeValues];

export const KeywordPayloadValues: {
    readonly Tag: {
        readonly Default: 0;
        readonly Case: 1;
    };
};

export type KeywordPayloadTag =
  { tag: typeof KeywordPayloadValues.Tag.Default; param0: number } | { tag: typeof KeywordPayloadValues.Tag.Case; param0: string }

export type KeywordModeObject = typeof KeywordModeValues;

export type KeywordThemeObject = typeof KeywordThemeValues;

export type KeywordPayloadObject = typeof KeywordPayloadValues;

export type Exports = {
    /**
     * @param value - Optional parameter (default: KeywordMode.Default)
     */
    roundTripKeywordMode(value?: KeywordModeTag): KeywordModeTag;
    /**
     * @param value - Optional parameter (default: KeywordTheme.Default)
     */
    roundTripKeywordTheme(value?: KeywordThemeTag): KeywordThemeTag;
    roundTripKeywordPayload(value: KeywordPayloadTag): KeywordPayloadTag;
    KeywordMode: KeywordModeObject
    KeywordTheme: KeywordThemeObject
    KeywordPayload: KeywordPayloadObject
}
export type Imports = {
    jsRoundTripKeywordMode(value: KeywordModeTag): KeywordModeTag;
    jsRoundTripKeywordTheme(value: KeywordThemeTag): KeywordThemeTag;
}
export function createInstantiator(options: {
    imports: Imports;
}, swift: any): Promise<{
    addImports: (importObject: WebAssembly.Imports) => void;
    setInstance: (instance: WebAssembly.Instance) => void;
    createExports: (instance: WebAssembly.Instance) => Exports;
}>;