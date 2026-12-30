// Run after packaging Benchmarks for either wasip1 or wasip1-threads.
import { instantiate } from "./.build/plugins/PackageToJS/outputs/Package/instantiate.js"
import { defaultNodeSetup } from "./.build/plugins/PackageToJS/outputs/Package/platforms/node.js"

const samples = {}
const rounds = Number(process.argv[2] ?? 11)
if (!Number.isSafeInteger(rounds) || rounds < 1) throw Error("Expected a positive round count")
const { exports } = await instantiate({
    ...await defaultNodeSetup({}),
    getImports: () => ({
        benchmarkHelperNoop() {},
        benchmarkHelperNoopWithNumber() {},
        benchmarkRunner() {},
    }),
})
globalThis.schedulerRounds = rounds
globalThis.schedulerSample = (name, ns) => {
    if (!(ns > 0 && Number.isFinite(ns))) throw Error("Invalid timing for " + name)
    ;(samples[name] ??= []).push(ns)
}
const done = new Promise(resolve => { globalThis.schedulerDone = resolve })
exports.run()
await done
for (const times of Object.values(samples)) {
    if (times.length !== rounds + 1) throw Error("Incomplete benchmark")
    times.shift() // Warmup
}
console.log(JSON.stringify(samples, null, 2))
