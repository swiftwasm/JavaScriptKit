# BridgeJS core measurements

This is a local Node microbenchmark of the PR series. Results describe the measured operations, not application throughput. The first commit adds the harness on top of the original implementation. The accessor-only change in `69726b55` has no independent performance claim.

## Reproduce

Use the Swift DEVELOPMENT-SNAPSHOT-2026-08-11-a toolchain and matching wasm32-unknown-wasip1 SDK. The measurements used Node 24.24.0 on a Ryzen 9 5900HX Linux host, with the Node process pinned to one logical CPU. No wasm-opt or forced GC was used. Run `npm ci` at the repository root, then in Benchmarks run

```sh
swift package --swift-sdk "$SWIFT_SDK_ID" js -c release
taskset -c 6 node run.js --filter Core/ --runs 9 --output=core.json
node profile-core.js
```

Each timing sample uses a fresh instance and an untimed warmup of the same body. The profiler runs separately and counts runtime imports and heap reference operations. Use the profiler from the tip for earlier builds. [Raw samples and profiles](Core-results.json) include all timing passes. A full suite sample runs 100,000 operations per case except one-shot callbacks (10,000) and Promise registrations (1,000). The Promise case measures registration only.

## End to end

The table uses a second comparison with two four-sample batches per build in reverse order to reduce drift. Order was values, base, final, final, base, values. Here `final` is the closure composition build before the last value-codec change and `values` is the completed series. Times are median milliseconds per batch of operations, with the middle 50% in brackets. Ratios above 1 mean faster.

| Operation | Baseline | Completed | Ratio |
| --- | ---: | ---: | ---: |
| Date getter | 63.44 [59.78–67.18] | 3.08 [2.80–3.38] | 20.56× |
| Date setter | 82.41 [80.10–88.03] | 3.54 [3.44–3.65] | 23.31× |
| Array length | 40.92 [39.77–42.98] | 2.02 [1.85–2.08] | 20.26× |
| Typed array byte length | 61.29 [59.13–77.15] | 1.56 [1.48–1.58] | 39.29× |
| Date string | 206.84 [193.13–242.19] | 128.04 [121.57–133.74] | 1.62× |
| Error message | 113.13 [109.81–126.81] | 66.19 [59.49–70.76] | 1.71× |
| Symbol key | 7.44 [6.23–8.77] | 4.58 [4.37–5.22] | 1.63× |
| BigInt round trip | 96.19 [94.64–99.31] | 98.05 [92.97–104.87] | 0.98× |
| One-shot create and call | 28.41 [24.39–30.41] | 27.54 [25.54–30.19] | 1.03× |
| Promise then registration | 5.24 [4.53–6.58] | 6.80 [4.22–7.86] | 0.77× |
| Callback | 45.32 [44.46–46.17] | 46.25 [43.80–47.62] | 0.98× |
| Call 0 | 6.37 [6.24–6.62] | 5.55 [5.28–5.73] | 1.15× |
| Throwing call 0 | 7.31 [7.06–7.57] | 6.18 [5.87–6.90] | 1.18× |
| Call 1 | 16.87 [15.71–17.12] | 7.36 [6.98–7.72] | 2.29× |
| Throwing call 1 | 26.95 [26.55–27.56] | 8.05 [7.62–8.49] | 3.35× |
| Call 3 | 21.79 [20.52–22.22] | 9.25 [8.96–9.44] | 2.36× |
| Throwing call 3 | 39.70 [39.21–40.64] | 9.76 [9.36–10.45] | 4.07× |
| Call 12 | 39.16 [37.58–40.56] | 17.18 [16.44–17.97] | 2.28× |
| Throwing call 12 | 94.86 [93.94–99.25] | 17.42 [16.53–18.54] | 5.44× |

Promise registration varied enough to reverse direction in filtered runs. BigInt and callback results also moved with run order. Treat these as inconclusive. The data does not establish an independent speedup from the switch to composition. These runs used a shared development machine, sometimes with concurrent compilation.

## Commit-by-commit checks

Nine samples per case, median milliseconds. Each column uses the previous measured stage for comparison. The wrapper snapshot used object spread for runtime import installation before the equivalent Object.assign packaging cleanup. The closure snapshot includes the reentry fix. The raw data keys follow the table's stage names.

| Stage | Commit | Operation | Before | After | Ratio |
| --- | --- | --- | ---: | ---: | ---: |
| wrap | `47a722df` | Date getter | 59.25 | 2.89 | 20.50× |
| wrap | `47a722df` | Date setter | 79.13 | 3.40 | 23.27× |
| wrap | `47a722df` | Array length | 39.65 | 1.85 | 21.43× |
| wrap | `47a722df` | Typed array byte length | 57.89 | 1.46 | 39.65× |
| wrap | `47a722df` | Date string | 194.60 | 133.16 | 1.46× |
| wrap | `47a722df` | Error message | 112.02 | 61.00 | 1.84× |
| wrap | `47a722df` | Promise then registration | 5.17 | 0.88 | 5.88× |
| calls | `f213d54a` | Call 0 | 6.43 | 5.10 | 1.26× |
| calls | `f213d54a` | Call 1 | 16.70 | 7.02 | 2.38× |
| calls | `f213d54a` | Call 3 | 21.05 | 8.39 | 2.51× |
| calls | `f213d54a` | Call 12 | 38.37 | 15.54 | 2.47× |
| throwing | `32c4df94` | Throwing call 0 | 6.29 | 6.05 | 1.04× |
| throwing | `32c4df94` | Throwing call 1 | 22.51 | 7.96 | 2.83× |
| throwing | `32c4df94` | Throwing call 3 | 34.94 | 9.46 | 3.69× |
| throwing | `32c4df94` | Throwing call 12 | 88.23 | 16.70 | 5.28× |
| abi | `963e1433` | Call 3 | 8.84 | 8.96 | 0.99× |
| abi | `963e1433` | Throwing call 3 | 9.46 | 9.25 | 1.02× |
| prim | `24cb1841` | Symbol key | 5.82 | 5.64 | 1.03× |
| prim | `24cb1841` | BigInt round trip | 98.93 | 94.57 | 1.05× |
| props | `c5777a32` | Symbol key | 5.64 | 5.21 | 1.08× |
| props | `c5777a32` | BigInt round trip | 94.57 | 98.74 | 0.96× |
| final | `7ae59c8b` | One-shot create and call | 22.46 | 20.35 | 1.10× |
| final | `7ae59c8b` | Callback | 42.03 | 43.39 | 0.97× |
| values | `d2821bce` | Call 3 | 8.19 | 8.71 | 0.94× |
| values | `d2821bce` | Throwing call 3 | 9.09 | 9.73 | 0.93× |
| values | `d2821bce` | BigInt round trip | 92.15 | 100.90 | 0.91× |

The generated ABI and codec commits centralize definitions. They do not demonstrate a speed improvement. The final codec build was slower than its parent on several measurements, including unchanged scalar wrappers, so attributing the difference to the codec alone would require more controlled trials.

## Runtime work

Counts per operation after subtracting one benchmark callback's fixed overhead of two imports and one reference. All 19 cases finished with a net change of zero heap references in both profiles. This measures Swift runtime heap handles, not JS garbage collection or pending Promise jobs.

| Operation | Imports before → after | Reference acquisitions before → after |
| --- | ---: | ---: |
| Date getter | 5 → 1 | 2 → 0 |
| Date setter | 5 → 1 | 2 → 0 |
| Array length | 3 → 1 | 1 → 0 |
| Typed array byte length | 3 → 1 | 1 → 0 |
| Date string | 9 → 5 | 4 → 2 |
| Error message | 7 → 5 | 3 → 2 |
| Promise then registration | 10 → 6 | 5 → 3 |

The unstripped benchmark Wasm grew from 54,387,897 to 54,389,463 bytes (+1,566). The packaged runtime grew from 45,763 to 50,116 bytes (+4,353). These are local artifact sizes including debug information where present.

[Follow-up on Promise registration, Swift ARC and Wasm allocations](Promise-profile.md)
