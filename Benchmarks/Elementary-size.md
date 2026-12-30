# ElementaryUI production builds

[Simon’s PR #836](https://github.com/swiftwasm/JavaScriptKit/pull/836) measured Swiftle
and PerformanceBenchmarks. These builds start with [graph DCE #837](https://github.com/swiftwasm/JavaScriptKit/pull/837)
already active. Within each app, bridge-js.js was byte-identical across the
first three revisions. Swiftle emitted 23,534 bytes (3,517 gzip), PerformanceBenchmarks
22,382 (3,411 gzip). Swiftle matches the raw size in #837.

| App and build | Minified JS | JS gzip | Wasm | Wasm gzip | Combined gzip |
| --- | ---: | ---: | ---: | ---: | ---: |
| Swiftle baseline | 40,545 | 11,811 | 465,554 | 169,632 | 181,443 |
| Swiftle core | 43,449 | 12,381 | 455,197 | 165,886 | 178,267 |
| Swiftle scheduler | 44,227 | 12,630 | 455,197 | 165,885 | 178,515 |
| Swiftle control | 40,384 | 11,859 | 455,197 | 165,885 | 177,744 |
| Swiftle `@JS` | 40,377 | 11,855 | 455,197 | 165,885 | 177,740 |
| PerformanceBenchmarks baseline | 40,207 | 11,772 | 343,698 | 127,243 | 139,015 |
| PerformanceBenchmarks core | 43,111 | 12,338 | 333,896 | 123,203 | 135,541 |
| PerformanceBenchmarks scheduler | 43,889 | 12,587 | 333,896 | 123,204 | 135,791 |
| PerformanceBenchmarks control | 40,046 | 11,820 | 333,896 | 123,204 | 135,024 |
| PerformanceBenchmarks `@JS` | 40,039 | 11,814 | 333,896 | 123,204 | 135,018 |

Bytes from dist, gzip level 6 per asset with Node 24.24.0. Combined totals
exclude CSS and HTML. The JS bundle already includes runtime and generated glue.

## `@JS` declarations

The last row of each app replaces the custom binding table with `@JS` declarations
in Sources/JavaScriptKit/Host.swift and Sources/JavaScriptEventLoop/Host.swift.
Their glue is generated ahead of time and checked in, like that of WASIShim.
PackageToJS links it into bridge-js.js with the glue of the app and keeps only
what the Wasm imports. runtime.js no longer registers any host API.

Neither app imports a core binding, and none is left in either bundle.
bridge-js.js is byte-identical to the baseline and the Wasm SHA-256 matches the
scheduler build. The result is 7 and 6 gzip bytes smaller than the control below,
without a Vite transform.

### A full Swift app without its own bridge

Examples/Basic, Swift.org 2026-12-11-a non-Embedded SDK, `js -c release` with
wasm-opt. JS is index.js bundled and minified by esbuild with browser_wasi_shim external.

| Build | Minified JS | JS gzip | Wasm | Wasm gzip |
| --- | ---: | ---: | ---: | ---: |
| baseline | 19,411 | 5,606 | 3,838,903 | 1,398,310 |
| scheduler | 23,091 | 6,481 | 3,828,873 | 1,394,369 |
| `@JS` | 30,905 | 8,245 | 3,838,868 | 1,398,202 |

Here the Wasm still imports 47 host functions (45 before), mostly for JSDate, which
the app does not use. The Wasm keeps them, so PackageToJS must keep their glue.
BridgeJS glue handles exceptions in each function and is larger than the custom table.

### Speed

`@JS` calls also check for a JS exception, which the custom table did not.
Median of two alternating processes per build on a quiet machine, Swift
DEVELOPMENT-SNAPSHOT-2026-08-11-a, Node 24.24.0. Seven rounds per process for the
scheduler (ns per operation) and five for the wrappers (ms per run). The baseline
wrapper column has one process. The single-threaded scheduler baseline is main at
94274dbb with SchedulerBenchmarks.swift added, alternated with the `@JS` build. The
custom table column comes from an earlier pairing, in which `@JS` measured 232 ns for
the microtask chain, 3,022 for Promise resume and 476 for Task.yield.

| Case | Baseline | Custom table | `@JS` |
| --- | ---: | ---: | ---: |
| Microtask chain | 2,400 | 186 | 211 |
| Promise resume | 6,687 | 2,785 | 2,796 |
| Host task yield | 34,426 | 14,681 | 14,620 |
| Timer batch | 2,957 | 2,707 | 2,732 |
| Task create and join | 647 | 655 | 632 |
| Task.yield | 472 | 486 | 452 |
| Threaded microtask chain | | 279 | 288 |
| Threaded Promise resume | | 3,802 | 3,833 |
| Date getter | 55.57 | 2.51 | 2.96 |
| Date setter | 74.86 | 3.34 | 3.95 |
| Array length | 37.15 | 1.64 | 1.60 |
| Typed array byte length | 56.83 | 1.45 | 2.21 |
| Date string | 175.54 | 111.16 | 96.43 |
| Error message | 100.60 | 53.56 | 43.03 |
| Promise then registration | 2.85 | 1.69 | 1.83 |

## Custom binding table

This describes the core, scheduler and control rows.

The packager uses the linked import list to prune generated app glue.
The new coreImports factory in runtime.js registers a whole object through
Object.assign. Neither optimized Wasm module imports any of its bindings.
Vite retains 46 core names at the core stage and 50 after scheduler changes.

The size-only control replaced the single call to
`coreImports(this.memory, () => this.exports)` with `{}` in runtime.js via
a Vite transform before minification on the scheduler build. This let Vite
remove all 50 names and saved 3,843 JS bytes per app (771 and 767 gzip).
Wasm SHA-256 matched the scheduler build in each case. This simulation only
applies when the entire group is unused. It is not a general implementation
of import filtering, which the `@JS` declarations now provide. Builds were measured without browser execution.

## Reproduction

Use [ElementaryUI fcb3fbb](https://github.com/elementary-swift/elementary-ui/tree/fcb3fbb),
the last commit before #836 opened. Simon did not specify a revision.
Use a local JavaScriptKit package dependency in the root and both app manifests.
Apply the DOM.Node identity changes from ElementaryUI bfa86c1 to all builds
because JSObject no longer conforms to Hashable. In InteractorTypes.swift
use `hasher.combine(ObjectIdentifier(ref))` and `lhs.ref === rhs.ref`.

Build each app with JavaScriptKit 1e9819c6 (base), d2821bce (core), then
29abd736 (sched) and 7f04dc3c (`@JS`). Use Swift.org main snapshot 2026-12-11-a (6.6-dev),
SWIFT_SDK_ID=swift-DEVELOPMENT-SNAPSHOT-2026-12-11-a_wasm-embedded,
Binaryen 134 (-Os --strip-debug), Vite 8.2.2 and the checked-in plugin
configuration (uwasi, no Embedded Unicode tables). SwiftPM resolved Elementary
0.9.0, ElementaryFlow 0.1.0, swift-collections 1.7.8, swift-syntax 604.0.0
and swift-binding-generator-core 0.3.0.

From Examples/Swiftle and Benchmarks/PerformanceBenchmarks, run
`pnpm install --ignore-scripts --frozen-lockfile` and `pnpm exec vite build`.
Save dist/ and .build/plugins/PackageToJS/outputs/vite-plugin-swift-wasm/*/release/
as siblings under each named result directory. Run
`node elementary-size.mjs /path/to/base-Swiftle /path/to/sched-Swiftle`
from this directory. [Raw results](Elementary-size.json) include the imported
module counts and names retained only in the JS bundle.
