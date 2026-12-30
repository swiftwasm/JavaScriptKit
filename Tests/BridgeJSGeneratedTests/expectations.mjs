// @ts-check
// Reads expected.json and says what should happen to a combination.

import { readFileSync } from "node:fs";

/**
 * @typedef {{ position: string, type: string, declaration: string, support: string[] }} Combination
 * @typedef {"supported" | "rejected" | "known-bug"} Expectation
 * @typedef {{ expect: Expectation, positions: string[], types: string[], why?: string, bug?: string }} Rule
 */

/** @param {string} pattern A name in which `*` stands for any text. */
function matcher(pattern) {
    const source = pattern
        .split("*")
        .map((part) => part.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"))
        .join(".*");
    const regex = new RegExp(`^${source}$`);
    return (/** @type {string} */ name) => regex.test(name);
}

export class Expectations {
    /** @param {URL} file */
    constructor(file) {
        /** @type {{ bugs: Record<string, string>, rules: Rule[] }} */
        const { bugs, rules } = JSON.parse(readFileSync(file, "utf8"));
        this.bugs = bugs;
        this.rules = rules.map((rule) => ({
            ...rule,
            positionMatchers: rule.positions.map(matcher),
            typeMatchers: rule.types.map(matcher),
        }));
    }

    /**
     * The first matching rule wins. Without one, the combination has to work.
     * @param {Combination} combination
     */
    ruleFor(combination) {
        return this.rules.find(
            (rule) =>
                rule.positionMatchers.some((matches) => matches(combination.position)) &&
                rule.typeMatchers.some((matches) => matches(combination.type)),
        );
    }

    /** @param {Combination} combination @returns {Expectation} */
    of(combination) {
        return this.ruleFor(combination)?.expect ?? "supported";
    }

    /**
     * Mistakes in expected.json itself.
     * @param {Combination[]} combinations
     */
    problems(combinations) {
        const problems = [];
        const used = new Set(combinations.map((combination) => this.ruleFor(combination)));
        for (const rule of this.rules) {
            const name = JSON.stringify({ positions: rule.positions, types: rule.types });
            if (!["supported", "rejected", "known-bug"].includes(rule.expect)) {
                problems.push(`Unknown expectation "${rule.expect}" in rule ${name}`);
            }
            if (!used.has(rule)) problems.push(`No combination uses the rule ${name}`);
            if (rule.expect === "known-bug" && !(rule.bug && rule.bug in this.bugs)) {
                problems.push(`The rule ${name} needs a "bug" that is listed in "bugs"`);
            }
            if (rule.expect === "rejected" && !rule.why) problems.push(`The rule ${name} needs a "why"`);
        }
        for (const bug of Object.keys(this.bugs)) {
            if (!this.rules.some((rule) => rule.bug === bug))
                problems.push(`No rule refers to the bug "${bug}"`);
        }
        return problems;
    }
}
