// node profile-promise.mjs PACKAGE [COUNTER_WASM]
import { resolve } from "node:path"
import { readFile } from "node:fs/promises"
import { PerformanceObserver } from "node:perf_hooks"
import { setImmediate } from "node:timers/promises"

const pkg = resolve(process.argv[2])
const { instantiate } = await import(pkg + "/instantiate.js")
const { defaultNodeSetup } = await import(pkg + "/platforms/node.js")
const counters = process.argv[3]
const options = await defaultNodeSetup({})
if (counters) options.module = await WebAssembly.compile(await readFile(counters))
const target = "Core/Promise then registration"
async function setup() {
    const cases = new Map()
    const { exports, instance } = await instantiate({
        ...options,
        getImports: () => ({
            benchmarkRunner(name, body) { cases.set(name, body) },
            benchmarkHelperNoop() {},
            benchmarkHelperNoopWithNumber() {},
        }),
    })
    exports.run()
    const metrics = Object.entries(instance.exports).filter(([key]) => key.startsWith("count_"))
    function snapshot() {
        return {
            memoryBytes: instance.exports.memory.buffer.byteLength,
            ...Object.fromEntries(metrics.map(([key, g]) => [key.slice(6), Number(g.value)])),
        }
    }
    return { cases, snapshot }
}

if (counters) {
    const { cases, snapshot } = await setup()
    const results = {}
    for (const name of [target, "Core/BigInt round trip", "Core/Callback"]) {
        const body = cases.get(name)
        const phases = results[name] = {}
        let last = snapshot()
        function record(phase) {
            const next = snapshot()
            phases[phase] = Object.fromEntries(Object.keys(next).map(k => [k, next[k] - last[k]]))
            last = next
        }
        body()
        record("warmup")
        body()
        record("pending")
        await setImmediate()
        record("drainBoth")
        body()
        record("drained")
        await setImmediate()
        record("drainOne")
    }
    console.log(JSON.stringify(results, null, 2))
} else {
    const gc = []
    const observer = new PerformanceObserver(list => gc.push(...list.getEntries()))
    observer.observe({ entryTypes: ["gc"] })
    const rows = []
    const prefix = process.env.PREFIX_ONESHOT === "1"
    function measure(body, phase) {
        const start = performance.now()
        body()
        rows.push({ phase, start, ms: performance.now() - start })
    }
    for (let i = 0; i < 20; i++) {
        const { cases } = await setup()
        const body = cases.get(target)
        if (prefix) {
            const preceding = cases.get("Core/One-shot create and call")
            preceding()
            preceding()
        }
        body()
        if (i % 2) await setImmediate()
        measure(body, i % 2 ? "freshDrained" : "freshPending")
        await setImmediate()
    }
    const { cases } = await setup()
    const body = cases.get(target)
    for (let i = 0; i < 60; i++) {
        measure(body, i < 10 ? "warm" : "steady")
        await setImmediate()
    }
    await setImmediate()
    observer.disconnect()
    console.log(JSON.stringify(rows.map(({ phase, start, ms }) => ({
        phase, ms, gcMs: gc.reduce((sum, e) => sum +
            Math.max(0, Math.min(start + ms, e.startTime + e.duration) - Math.max(start, e.startTime)), 0),
    }))))
}
