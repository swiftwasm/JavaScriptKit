// Usage: node check.mjs <PackageToJS output dir>

import assert from "node:assert/strict";
import path from "node:path";
import { pathToFileURL } from "node:url";

const packageFile = (name) => pathToFileURL(path.resolve(process.argv[2], name)).href;
const { instantiate } = await import(packageFile("instantiate.js"));
const { defaultNodeSetup } = await import(packageFile("platforms/node.js"));

const lines = [];
console.log = (line) => lines.push(line);

let importsSeenByCaller;
await instantiate({
    ...(await defaultNodeSetup({})),
    addToCoreImports: (imports) => {
        importsSeenByCaller = Object.keys(imports);
    },
});

assert.deepEqual(lines, ["count: 42"]);
assert.ok(importsSeenByCaller.includes("counter"), "target hooks run before the caller's options");
