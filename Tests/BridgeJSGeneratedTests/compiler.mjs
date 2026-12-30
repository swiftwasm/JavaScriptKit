// @ts-check
// Runs modules through BridgeJS and compiles what it generates.

import { execFile } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import ts from "typescript";

/** @typedef {import("./expectations.mjs").Combination} Combination */
/** @typedef {{ status: "supported" | "rejected" | "broken", detail: string }} Outcome */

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

/**
 * Builds JavaScriptKit and the BridgeJS tools, and returns how to call them.
 * @param {string} swiftSDK
 */
async function buildToolchain(swiftSDK) {
    const wasm = [
        ...["--package-path", suiteDirectory, "--build-system", "native", "--disable-sandbox"],
        ...["--swift-sdk", swiftSDK],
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

/** @param {string} text */
function firstError(text) {
    const plain = text.replace(/\u001b\[[\d;]*m/g, "");
    const line = plain.split("\n").find((line) => /error:/i.test(line)) ?? plain.trim().split("\n")[0];
    return line.replaceAll(modulesDirectory, "").trim();
}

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
 * @param {Awaited<ReturnType<typeof buildToolchain>>} tools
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
 * @param {number} jobs
 * @param {(item: T) => Promise<void>} body
 */
async function forEachConcurrently(items, jobs, body) {
    const iterator = items.values();
    const workers = Array.from({ length: jobs }, async () => {
        for (const item of iterator) await body(item);
    });
    await Promise.all(workers);
}

export class Compiler {
    #tools;
    #jobs;
    /** @type {Record<string, string>} */
    #support;
    /** @type {Combination[]} */
    combinations;
    moduleCount = 0;

    /**
     * @param {string} swiftSDK
     * @param {number} jobs How many modules to compile at the same time.
     */
    static async prepare(swiftSDK, jobs) {
        const tools = await buildToolchain(swiftSDK);
        const generated = await run(`${tools.toolsPath}/BridgeJSTestGen`, []);
        if (!generated.ok) throw new Error(generated.stderr);
        rmSync(modulesDirectory, { recursive: true, force: true });
        return new Compiler(tools, jobs, JSON.parse(generated.stdout));
    }

    /**
     * @param {Awaited<ReturnType<typeof buildToolchain>>} tools
     * @param {number} jobs
     * @param {{ support: Record<string, string>, combinations: Combination[] }} generated
     */
    constructor(tools, jobs, { support, combinations }) {
        this.#tools = tools;
        this.#jobs = jobs;
        this.#support = support;
        this.combinations = combinations;
    }

    /**
     * @param {Combination[][]} modules The combinations to put in each module.
     * @returns {Promise<Map<Combination[], Outcome>>}
     */
    async compile(modules) {
        /** @type {Map<Combination[], Awaited<ReturnType<typeof compileModule>>>} */
        const results = new Map();
        await forEachConcurrently(modules, this.#jobs, async (combinations) => {
            const name = `${combinations.length === 1 ? "one" : "batch"}-${this.moduleCount++}`;
            results.set(combinations, await compileModule(this.#tools, this.#support, name, combinations));
        });
        const files = [...results.values()].flatMap(({ declarationFile }) => declarationFile ?? []);
        const errors = checkDeclarations(files);
        for (const [combinations, { declarationFile }] of results) {
            const error = declarationFile && errors.get(declarationFile);
            if (error) {
                results.set(combinations, { status: "broken", detail: `TypeScript declarations: ${error}` });
            }
        }
        return results;
    }
}
