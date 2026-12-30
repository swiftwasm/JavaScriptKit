// Run separately from timing. Wrapping the imports changes JIT behavior.
import { instantiate } from "./.build/plugins/PackageToJS/outputs/Package/instantiate.js"
import { defaultNodeSetup } from "./.build/plugins/PackageToJS/outputs/Package/platforms/node.js"

let sample
const results = {}
function benchmarkRunner(name, body) {
    if (!name.startsWith("Core/")) return
    body()
    sample = { imports: {}, retains: 0, releases: 0, liveDelta: 0, peakDelta: 0 }
    body()
    results[name] = sample
    sample = undefined
}

const { exports } = await instantiate({
    ...await defaultNodeSetup({}),
    getImports: () => ({
        benchmarkRunner,
        benchmarkHelperNoop() {},
        benchmarkHelperNoopWithNumber() {},
    }),
    addToCoreImports(importObject, { _swift }) {
        for (const [module, functions] of Object.entries(importObject)) {
            if (module === "env" || module.startsWith("wasi")) continue
            for (const [name, fn] of Object.entries(functions)) {
                if (typeof fn !== "function") continue
                functions[name] = (...args) => {
                    if (sample) sample.imports[name] = (sample.imports[name] ?? 0) + 1
                    return fn(...args)
                }
            }
        }
        // Count reference acquisitions, including retains of an existing slot.
        const heap = _swift.memory
        for (const name of ["retain", "retainByRef", "release"]) {
            const fn = heap[name]
            if (typeof fn !== "function") throw Error("Unknown heap operation " + name)
            heap[name] = function (...args) {
                const result = fn.apply(this, args)
                if (sample) {
                    if (name === "release") sample.releases++
                    else sample.retains++
                    sample.liveDelta = sample.retains - sample.releases
                    sample.peakDelta = Math.max(sample.peakDelta, sample.liveDelta)
                }
                return result
            }
        }
    },
})
exports.run()
console.log(JSON.stringify(results, null, 2))
