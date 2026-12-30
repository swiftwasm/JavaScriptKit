# ElementaryUI production builds

[Simon’s PR #836](https://github.com/swiftwasm/JavaScriptKit/pull/836) measured Swiftle
and PerformanceBenchmarks. These builds start with [graph DCE #837](https://github.com/swiftwasm/JavaScriptKit/pull/837)
already active. Within each app, bridge-js.js was byte-identical across the three
revisions. Swiftle emitted 23,534 bytes (3,517 gzip), PerformanceBenchmarks
22,382 (3,411 gzip). Swiftle matches the raw size in #837.

| App and build | Minified JS | JS gzip | Wasm | Wasm gzip | Combined gzip |
| --- | ---: | ---: | ---: | ---: | ---: |
| Swiftle baseline | 40,545 | 11,811 | 465,554 | 169,632 | 181,443 |
| Swiftle core | 43,449 | 12,381 | 455,197 | 165,886 | 178,267 |
| Swiftle scheduler | 44,227 | 12,630 | 455,197 | 165,885 | 178,515 |
| Swiftle control | 40,384 | 11,859 | 455,197 | 165,885 | 177,744 |
| PerformanceBenchmarks baseline | 40,207 | 11,772 | 343,698 | 127,243 | 139,015 |
| PerformanceBenchmarks core | 43,111 | 12,338 | 333,896 | 123,203 | 135,541 |
| PerformanceBenchmarks scheduler | 43,889 | 12,587 | 333,896 | 123,204 | 135,791 |
| PerformanceBenchmarks control | 40,046 | 11,820 | 333,896 | 123,204 | 135,024 |

Bytes from dist, gzip level 6 per asset with Node 24.24.0. Combined totals
exclude CSS and HTML. The JS bundle already includes runtime and generated glue.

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
of import filtering. Builds were measured without browser execution.

## Reproduction

Use [ElementaryUI fcb3fbb](https://github.com/elementary-swift/elementary-ui/tree/fcb3fbb),
the last commit before #836 opened. Simon did not specify a revision.
Use a local JavaScriptKit package dependency in the root and both app manifests.
Apply the DOM.Node identity changes from ElementaryUI bfa86c1 to all builds
because JSObject no longer conforms to Hashable. In InteractorTypes.swift
use `hasher.combine(ObjectIdentifier(ref))` and `lhs.ref === rhs.ref`.

Build each app with JavaScriptKit 1e9819c6 (base), d2821bce (core), then
29abd736 (sched). Use Swift.org main snapshot 2026-12-11-a (6.6-dev),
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
