// node code-size.mjs label=/path/to/Package ...
import { readFileSync } from "node:fs"
import { join } from "node:path"
import { gzipSync } from "node:zlib"

function sizes(bytes) {
    return { raw: bytes.length, gzip: gzipSync(bytes, { level: 6 }).length }
}

function measure(dir, threads) {
    const wasm = readFileSync(join(dir, "Benchmarks.wasm"))
    if (wasm.readUInt32LE() !== 0x6d736100) throw Error("Expected Wasm")
    let offset = 8
    function u32() {
        let value = 0
        for (let shift = 0; shift < 35; shift += 7) {
            const byte = wasm.readUInt8(offset++)
            value += (byte & 127) * 2 ** shift
            if (byte < 128) return value
        }
        throw Error("Invalid section length")
    }
    const sections = {}
    while (offset < wasm.length) {
        const id = wasm.readUInt8(offset++)
        const length = u32()
        const end = offset + length
        if (end > wasm.length) throw Error("Truncated section")
        const key = id === 0 ? "custom" : id === 10 ? "code" : id === 11 ? "data" : "other"
        sections[key] = (sections[key] ?? 0) + length
        if (id === 10) sections.functions = u32()
        offset = end
    }
    const files = ["index.js", "instantiate.js", "runtime.js", "bridge-js.js", "platforms/browser.js"]
    if (threads) files.push("platforms/browser.worker.js")
    const js = Object.fromEntries(files.map(file => [file, sizes(readFileSync(join(dir, file)))]))
    const binary = sizes(wasm)
    const total = { ...binary }
    for (const size of Object.values(js)) {
        total.raw += size.raw
        total.gzip += size.gzip
    }
    return { wasm: binary, sections, js, total }
}

const results = {}
for (const arg of process.argv.slice(2)) {
    const i = arg.indexOf("=")
    if (i < 1) throw Error("Expected label=package-directory")
    results[arg.slice(0, i)] = measure(arg.slice(i + 1), arg.slice(0, i).endsWith("-threads"))
}
console.log(JSON.stringify(results, null, 2))
