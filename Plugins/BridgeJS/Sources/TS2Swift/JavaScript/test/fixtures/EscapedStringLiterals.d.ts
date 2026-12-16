export enum Quote {
    Single = "'",
    Double = "\"",
}

export enum Template {
    Placeholder = "\\(value)",
    Tab = "\t",
    Null = "\0",
}

export type PathSeparator = "\\" | "/";
export type LineEnding = "\n" | "\r\n";

export function join(separator: PathSeparator, lineEnding: LineEnding): string;
export function wrap(quote: Quote, template: Template): string;

export interface QuotedNames {
    "data-\"x\"": number;
    "a\\b"(): void;
}

export function getQuotedNames(): QuotedNames;
