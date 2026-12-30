// Each input directory contains the Vite dist/ and PackageToJS release/ directories.
import { readFileSync, readdirSync } from "node:fs"
import { join, basename } from "node:path"
import { gzipSync } from "node:zlib"

function measure(files) {
    const result = { bytes: 0, gzip: 0 }
    for (const file of files) {
        result.bytes += file.length
        result.gzip += gzipSync(file, { level: 6 }).length
    }
    return result
}

function inspect(dir) {
    const dist = join(dir, "dist")
    const assets = readdirSync(dist, { recursive: true })
    const read = ext => assets.filter(path => path.endsWith(ext)).map(path => readFileSync(join(dist, path)))
    const js = read(".js")
    const wasm = read(".wasm")
    if (!js.length || wasm.length !== 1) throw Error("Expected Vite JS and one Wasm asset")
    const imports = WebAssembly.Module.imports(new WebAssembly.Module(wasm[0]))
    const runtime = readFileSync(join(dir, "release", "runtime.js"))
    // bjs_core_* came from the runtime's own table. bjs_Host* come from the @JS declarations in Host.swift.
    const pattern = /\bbjs_(?:core_(?!register_type_handles)|Host|scheduleHostTimeout|observePromise|makeScheduler)\w*/g
    const core = name => name.match(pattern)?.[0] === name
    const coreImports = imports.map(i => i.name).filter(core).sort()
    const bundledCore = new Set(js.flatMap(file => file.toString().match(pattern) ?? []))
    const modules = {}
    for (const entry of imports) modules[entry.module] = (modules[entry.module] ?? 0) + 1
    const glue = readFileSync(join(dir, "release", "bridge-js.js"))
    return {
        glue: measure([glue]),
        runtime: measure([runtime]),
        js: measure(js), wasm: measure(wasm), total: measure([...js, ...wasm]),
        modules, coreImports, bundledCoreNames: bundledCore.size,
        unusedCoreNames: [...bundledCore].filter(name => !coreImports.includes(name)).sort(),
    }
}

const rows = process.argv.slice(2).map(dir => [basename(dir), inspect(dir)])
console.log(JSON.stringify(Object.fromEntries(rows), null, 2))
