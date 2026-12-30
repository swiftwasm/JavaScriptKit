// @ts-check
// Compiles a declaration for every combination of a type and a position, and compares
// what happens with xfail.txt and rejected.txt. See README.md.

import { writeFileSync } from "node:fs";
import { availableParallelism } from "node:os";
import { parseArgs } from "node:util";
import { Compiler } from "./compiler.mjs";
import { Expectations } from "./expectations.mjs";

/** @typedef {import("./expectations.mjs").Combination} Combination */
/** @typedef {import("./compiler.mjs").Outcome} Outcome */

function parseOptions() {
    const { values } = parseArgs({
        options: {
            "swift-sdk": { type: "string", default: process.env.SWIFT_SDK_ID },
            isolated: { type: "boolean", default: false },
            shard: { type: "string", default: "1/1" },
            filter: { type: "string", default: "" },
            jobs: { type: "string", default: String(Math.max(1, Math.floor(availableParallelism() * 0.75))) },
            report: { type: "string" },
        },
    });
    return values;
}

/** @param {Combination} combination */
function label({ position, type }) {
    return `${position} ${type}`;
}

/**
 * @param {Combination[]} combinations
 * @param {string} filter
 * @param {string} shard Such as `1/4`.
 */
function select(combinations, filter, shard) {
    const [index, count] = shard.split("/").map(Number);
    return combinations
        .filter((combination) => label(combination).includes(filter))
        .filter((_, i) => i % count === index - 1);
}

/**
 * Decides which combinations share a module.
 *
 * Those that should work share one with the others in the same position, because that is much
 * faster. Imports and exports stay apart, because each has to work without the other.
 *
 * @param {Combination[]} combinations
 * @param {Expectations} expectations
 * @param {boolean} isolated
 */
function planModules(combinations, expectations, isolated) {
    if (isolated) return combinations.map((combination) => [combination]);
    /** @type {Map<string, Combination[]>} */
    const batches = new Map();
    const rest = [];
    for (const combination of combinations) {
        const { position } = combination;
        if (expectations.of(combination).status !== "supported") rest.push(combination);
        else batches.set(position, [...(batches.get(position) ?? []), combination]);
    }
    // Batches take the longest, so they go first.
    return [...batches.values(), ...rest.map((combination) => [combination])];
}

/**
 * Compiles the modules, and the combinations of a batch that fails again one by one.
 *
 * @param {Compiler} compiler
 * @param {Combination[][]} modules
 */
async function compileCombinations(compiler, modules) {
    /** @type {Map<Combination, Outcome>} */
    const outcomes = new Map();
    /** @type {string[]} */
    const batchFailures = [];
    /** @type {Combination[][]} */
    const retries = [];
    for (const [combinations, outcome] of await compiler.compile(modules)) {
        if (combinations.length > 1 && outcome.status !== "supported") {
            const { position } = combinations[0];
            batchFailures.push(`A module with every ${position} is ${outcome.status}: ${outcome.detail}`);
            retries.push(...combinations.map((combination) => [combination]));
        } else {
            for (const combination of combinations) outcomes.set(combination, outcome);
        }
    }
    for (const [[combination], outcome] of await compiler.compile(retries))
        outcomes.set(combination, outcome);
    return { outcomes, batchFailures };
}

/**
 * @param {Map<Combination, Outcome>} outcomes
 * @param {Expectations} expectations
 */
function findMismatches(outcomes, expectations) {
    return [...outcomes].flatMap(([combination, { status, detail }]) => {
        const expected = expectations.of(combination);
        if (status === expected.status) return [];
        if (expected.status === "broken") {
            return [`${label(combination)}: no longer broken but ${status}. Update ${expected.location}.`];
        }
        return [`${label(combination)}: expected ${expected.status}, but it is ${status}. ${detail}`];
    });
}

/** @param {Map<Combination, Outcome>} outcomes */
function summarize(outcomes) {
    const counts = { supported: 0, rejected: 0, broken: 0 };
    for (const { status } of outcomes.values()) counts[status]++;
    return `${counts.supported} supported, ${counts.rejected} rejected, ${counts.broken} broken`;
}

/** @returns {Promise<number>} The exit code. */
async function main() {
    const options = parseOptions();
    if (!options["swift-sdk"]) {
        console.error(
            "Pass --swift-sdk <id> or set SWIFT_SDK_ID. `swift sdk list` prints the installed ones.",
        );
        return 2;
    }
    const start = Date.now();
    const seconds = () => `${((Date.now() - start) / 1000).toFixed(0)}s`;

    const compiler = await Compiler.prepare(options["swift-sdk"], Number(options.jobs));
    console.log(`Prepared in ${seconds()}`);

    const expectations = new Expectations();
    const selected = select(compiler.combinations, options.filter, options.shard);
    const modules = planModules(selected, expectations, options.isolated);
    const { outcomes, batchFailures } = await compileCombinations(compiler, modules);
    const failures = [
        ...expectations.unusedLines(compiler.combinations),
        ...batchFailures,
        ...findMismatches(outcomes, expectations),
    ];

    if (options.report) {
        const rows = [...outcomes].map(([combination, outcome]) => ({ ...combination, ...outcome }));
        writeFileSync(options.report, JSON.stringify(rows, null, 1));
    }
    for (const failure of failures) console.error(failure);
    console.log(
        `${outcomes.size} combinations in ${compiler.moduleCount} modules, ${seconds()}: ${summarize(outcomes)}`,
    );
    console.log(failures.length ? `${failures.length} failures` : "All as expected");
    return failures.length ? 1 : 0;
}

process.exitCode = await main();
