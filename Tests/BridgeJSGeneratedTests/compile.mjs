// @ts-check
// Compiles a declaration for every combination of a type and a position, and compares
// what happens with expected.json. See README.md.

import { execFile } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { availableParallelism } from "node:os";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import ts from "typescript";
import { Expectations } from "./expectations.mjs";

/** @typedef {import("./expectations.mjs").Combination} Combination */
/** @typedef {{ status: "supported" | "rejected" | "broken", detail: string }} Outcome */

const { values: options } = parseArgs({
    options: {
        "swift-sdk": { type: "string", default: process.env.SWIFT_SDK_ID },
        isolated: { type: "boolean", default: false },
        shard: { type: "string", default: "1/1" },
        filter: { type: "string", default: "" },
        jobs: { type: "string", default: String(Math.max(1, Math.floor(availableParallelism() * 0.75))) },
        report: { type: "string" },
    },
});
if (!options["swift-sdk"]) {
    console.error("Pass --swift-sdk <id> or set SWIFT_SDK_ID. `swift sdk list` prints the installed ones.");
    process.exit(2);
}

const suiteDirectory = fileURLToPath(new URL(".", import.meta.url));
const pluginDirectory = fileURLToPath(new URL("../../Plugins/BridgeJS/", import.meta.url));
const modulesDirectory = `${suiteDirectory}.build/generated-modules/`;

/**
 * @param {string} command
 * @param {string[]} args
 * @returns {Promise<{ ok: boolean, crashed: boolean, stdout: string, stderr: string }>}
 */
function run(command, args) {
    // Without this, a crash spends seconds on printing a backtrace.
    const env = { ...process.env, SWIFT_BACKTRACE: "enable=no" };
    return new Promise((resolve) => {
        execFile(command, args, { env, maxBuffer: 1 << 28 }, (error, stdout, stderr) => {
            const crashed = error != null && (error.signal != null || stderr.includes("Fatal error"));
            resolve({ ok: error == null, crashed, stdout, stderr });
        });
    });
}

/** @param {string[]} args */
async function swiftBuild(args) {
    const result = await run("swift", ["build", ...args]);
    if (!result.ok)
        throw new Error(`swift build ${args.join(" ")} failed:\n${result.stdout}${result.stderr}`);
    return result.stdout.trim();
}

/** Builds what the test needs and returns how to call it. */
async function prepare() {
    const wasm = [
        ...["--package-path", suiteDirectory, "--build-system", "native", "--disable-sandbox"],
        ...["--swift-sdk", /** @type {string} */ (options["swift-sdk"])],
    ];
    const tools = ["--package-path", pluginDirectory];
    await Promise.all([swiftBuild(wasm), swiftBuild(tools)]);
    const toolsPath = await swiftBuild([...tools, "--show-bin-path"]);

    // Reuse the arguments SwiftPM compiled Probe with. Its build manifest has them as a JSON array.
    const manifest = readFileSync(`${suiteDirectory}.build/debug.yaml`, "utf8");
    const line = manifest.split("\n").find((line) => line.includes('"-module-name","Probe"'));
    if (!line) throw new Error("Couldn't find how SwiftPM compiled Probe in .build/debug.yaml");
    const [swiftc, ...probeArguments] = JSON.parse(line.slice(line.indexOf("[")));
    const withValue = new Set([
        ...["-I", "-target", "-sdk", "-resource-dir", "-tools-directory", "-swift-version"],
        ...["-enable-experimental-feature", "-Xcc", "-Xfrontend", "-load-plugin-executable", "-plugin-path"],
    ]);
    const compilerArguments = [];
    for (let i = 0; i < probeArguments.length; i++) {
        if (withValue.has(probeArguments[i])) compilerArguments.push(probeArguments[i], probeArguments[++i]);
    }
    return { toolsPath, swiftc, compilerArguments };
}

const firstError = (/** @type {string} */ text) => {
    const plain = text.replace(/\u001b\[[\d;]*m/g, "");
    const line = plain.split("\n").find((line) => /error:/i.test(line)) ?? plain.trim().split("\n")[0];
    return line.replaceAll(modulesDirectory, "").trim();
};

/** @param {string} source @param {string} fileName */
function syntaxError(source, fileName) {
    const { diagnostics = [] } = ts.transpileModule(source, {
        fileName,
        reportDiagnostics: true,
        compilerOptions: { allowJs: true, target: ts.ScriptTarget.ESNext, module: ts.ModuleKind.ESNext },
    });
    return diagnostics.length ? ts.flattenDiagnosticMessageText(diagnostics[0].messageText, " ") : undefined;
}

/**
 * Runs one module through BridgeJS, the Swift compiler and a JavaScript parser.
 *
 * @param {Awaited<ReturnType<typeof prepare>>} tools
 * @param {Record<string, string>} support
 * @param {string} name
 * @param {Combination[]} combinations
 * @returns {Promise<Outcome & { declarationFile?: string }>}
 */
async function compileModule(tools, support, name, combinations) {
    const directory = `${modulesDirectory}${name}/`;
    const source = `${directory}Module.swift`;
    mkdirSync(directory, { recursive: true });
    const needed = new Set(combinations.flatMap((combination) => combination.support));
    const declarations = [
        ...[...needed].map((name) => support[name]),
        ...combinations.map((c) => c.declaration),
    ];
    writeFileSync(
        source,
        ["import JavaScriptEventLoop", "import JavaScriptKit", "", ...declarations, ""].join("\n"),
    );

    const generate = await run(`${tools.toolsPath}/BridgeJSTool`, [
        ...["generate", "--module-name", "Module", "--always-write", "true"],
        ...["--target-dir", directory, "--output-dir", `${directory}output`, source],
    ]);
    if (!generate.ok) {
        const detail = firstError(generate.stderr);
        return { status: !generate.crashed && /error:/i.test(detail) ? "rejected" : "broken", detail };
    }

    const skeleton = `${directory}output/JavaScript/BridgeJS.json`;
    const [swift, js, dts] = await Promise.all([
        run(tools.swiftc, [
            ...["-typecheck", "-parse-as-library", "-module-name", "Module"],
            ...[...tools.compilerArguments, source, `${directory}output/BridgeJS.swift`],
        ]),
        run(`${tools.toolsPath}/BridgeJSToolInternal`, ["emit-js", skeleton]),
        run(`${tools.toolsPath}/BridgeJSToolInternal`, ["emit-dts", skeleton]),
    ]);
    if (!js.ok) return { status: "broken", detail: `JavaScript glue: ${firstError(js.stderr)}` };
    if (!dts.ok) return { status: "broken", detail: `TypeScript declarations: ${firstError(dts.stderr)}` };
    if (!swift.ok) return { status: "broken", detail: `Swift glue: ${firstError(swift.stderr)}` };
    const error = syntaxError(js.stdout, "bridge-js.js");
    if (error) return { status: "broken", detail: `JavaScript glue: ${error}` };

    const declarationFile = `${directory}output/bridge-js.d.ts`;
    writeFileSync(declarationFile, dts.stdout);
    return { status: "supported", detail: "", declarationFile };
}

/**
 * Type-checks all generated TypeScript declarations in one go.
 * @param {string[]} files
 * @returns {Map<string, string>} The first error by file.
 */
function checkDeclarations(files) {
    const program = ts.createProgram(files, {
        strict: true,
        noEmit: true,
        types: [],
        target: ts.ScriptTarget.ES2020,
        module: ts.ModuleKind.ES2020,
        lib: ["lib.es2020.d.ts", "lib.dom.d.ts"],
    });
    const errors = new Map();
    for (const file of files) {
        const sourceFile = program.getSourceFile(file);
        const [error] = [
            ...program.getSyntacticDiagnostics(sourceFile),
            ...program.getSemanticDiagnostics(sourceFile),
        ];
        if (error) errors.set(file, ts.flattenDiagnosticMessageText(error.messageText, " "));
    }
    return errors;
}

/**
 * @template T
 * @param {T[]} items
 * @param {(item: T) => Promise<void>} body
 */
async function forEachConcurrently(items, body) {
    const iterator = items.values();
    const workers = Array.from({ length: Number(options.jobs) }, async () => {
        for (const item of iterator) await body(item);
    });
    await Promise.all(workers);
}

const label = (/** @type {Combination} */ { position, type }) => `${position} ${type}`;

const start = Date.now();
const tools = await prepare();
const generated = await run(`${tools.toolsPath}/BridgeJSTestGen`, []);
if (!generated.ok) throw new Error(generated.stderr);
/** @type {{ support: Record<string, string>, combinations: Combination[] }} */
const { support, combinations: all } = JSON.parse(generated.stdout);
const expectations = new Expectations(new URL("expected.json", import.meta.url));
const failures = expectations.problems(all);
console.log(`Prepared in ${((Date.now() - start) / 1000).toFixed(0)}s`);

const [shard, shardCount] = options.shard.split("/").map(Number);
const selected = all
    .filter((combination) => label(combination).includes(options.filter))
    .filter((_, index) => index % shardCount === shard - 1);

rmSync(modulesDirectory, { recursive: true, force: true });
/** @type {Map<Combination, Outcome>} */
const outcomes = new Map();
let modules = 0;

/** @type {Map<string, Combination[]>} */
const batches = new Map();
/** @type {Combination[][]} */
const work = [];
for (const combination of selected) {
    if (options.isolated || expectations.of(combination) !== "supported") {
        work.push([combination]);
    } else {
        // Imports and exports stay apart, because each has to work without the other.
        const batch = batches.get(combination.position) ?? [];
        batches.set(combination.position, [...batch, combination]);
    }
}
// Batches take the longest, so they go first.
work.unshift(...batches.values());

/** @param {Combination[][]} work */
async function compileAll(work) {
    /** @type {Map<Combination[], Awaited<ReturnType<typeof compileModule>>>} */
    const results = new Map();
    await forEachConcurrently(work, async (combinations) => {
        const name = `${combinations.length === 1 ? "one" : "batch"}-${modules++}`;
        results.set(combinations, await compileModule(tools, support, name, combinations));
    });
    const files = [...results.values()].flatMap(({ declarationFile }) => declarationFile ?? []);
    const errors = checkDeclarations(files);
    for (const [combinations, { declarationFile }] of results) {
        const error = declarationFile && errors.get(declarationFile);
        if (error)
            results.set(combinations, { status: "broken", detail: `TypeScript declarations: ${error}` });
    }
    return results;
}

/** @type {Combination[]} */
const retries = [];
for (const [combinations, outcome] of await compileAll(work)) {
    if (combinations.length > 1 && outcome.status !== "supported") {
        failures.push(
            `A module with every ${combinations[0].position} is ${outcome.status}: ${outcome.detail}`,
        );
        retries.push(...combinations);
    } else {
        for (const combination of combinations) outcomes.set(combination, outcome);
    }
}
// Find out which ones break a batch.
for (const [[combination], outcome] of await compileAll(retries.map((combination) => [combination]))) {
    outcomes.set(combination, outcome);
}

const wanted = { supported: "supported", rejected: "rejected", "known-bug": "broken" };
const counts = { supported: 0, rejected: 0, broken: 0 };
for (const [combination, { status, detail }] of outcomes) {
    counts[status]++;
    const rule = expectations.ruleFor(combination);
    const expected = rule?.expect ?? "supported";
    if (status === wanted[expected]) continue;
    failures.push(
        expected === "known-bug"
            ? `${label(combination)}: the bug "${rule?.bug}" no longer happens (${status}). Update expected.json.`
            : `${label(combination)}: expected ${expected}, but it is ${status}. ${detail}`,
    );
}
if (options.report) {
    const rows = [...outcomes].map(([combination, outcome]) => ({ ...combination, ...outcome }));
    writeFileSync(options.report, JSON.stringify(rows, null, 1));
}

for (const failure of failures) console.error(failure);
const seconds = ((Date.now() - start) / 1000).toFixed(0);
console.log(`${outcomes.size} combinations in ${modules} modules, ${seconds}s: ${JSON.stringify(counts)}`);
console.log(failures.length ? `${failures.length} failures` : "All as expected");
process.exitCode = failures.length ? 1 : 0;
