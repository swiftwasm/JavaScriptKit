# JavaScriptKit on BridgeJS, compared with main

main is 94274dbb. The harness was added to it for these measurements.

## Speed

Minimum of three interleaved processes per build, because the machine was shared.
Swift DEVELOPMENT-SNAPSHOT-2026-08-11-a, wasm32-unknown-wasip1, release without
wasm-opt, Node 24.24.0, Ryzen 9 5900HX. Lower is better.

| Case (ms per run) | main | This branch | Ratio |
| --- | ---: | ---: | ---: |
| Date getter | 55.76 | 2.46 | 22.7× |
| Date setter | 74.70 | 3.75 | 19.9× |
| Array length | 36.25 | 1.24 | 29.2× |
| Typed array byte length | 54.89 | 1.88 | 29.2× |
| Date string | 172.48 | 93.83 | 1.8× |
| Error message | 96.63 | 40.22 | 2.4× |
| Symbol key | 5.25 | 3.21 | 1.6× |
| BigInt round trip | 87.14 | 28.27 | 3.1× |
| Callback | 40.39 | 16.92 | 2.4× |
| One-shot create and call | 14.80 | 14.54 | 1.0× |
| Promise then registration | 1.92 | 1.81 | 1.1× |
| Call, 0 / 1 / 3 / 12 arguments | 5.48 / 14.27 / 18.08 / 33.72 | 5.91 / 7.14 / 9.11 / 16.18 | 0.9× / 2.0× / 2.0× / 2.1× |
| Throwing call, 0 / 1 / 3 / 12 arguments | 6.08 / 23.17 / 34.91 / 86.69 | 6.10 / 8.30 / 9.98 / 17.42 | 1.0× / 2.8× / 3.5× / 5.0× |

| Event loop (ns per operation) | main | This branch | Ratio |
| --- | ---: | ---: | ---: |
| Microtask chain | 2,167 | 210 | 10.3× |
| Promise resume | 6,149 | 1,995 | 3.1× |
| Host task yield | 22,360 | 14,818 | 1.5× |
| Timer batch | 1,946 | 1,999 | 1.0× |
| Task.yield | 450 | 442 | 1.0× |
| Task create and join | 604 | 615 | 1.0× |

Run `js -c release` in this directory, then `node run.js --filter Core/` and
`node scheduler.js 7`. `node profile-core.js` counts the calls into JavaScript.

## Size

Bytes, gzip level 6. Swift.org 2026-12-11-a snapshot and SDK, Binaryen 134.
The first two apps are the ElementaryUI examples of #836, built with Vite at
fcb3fbb plus the DOM.Node identity change of bfa86c1. `elementary-size.mjs`
measures them. Examples/Basic uses the full standard library and is bundled by
esbuild without the WASI shim.

| App | JS main | JS | Wasm main | Wasm | Total change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Swiftle | 11,811 | 10,925 | 169,632 | 163,055 | −7,463 (−4.1%) |
| PerformanceBenchmarks | 11,772 | 10,936 | 127,243 | 121,063 | −7,016 (−5.0%) |
| Examples/Basic | 5,606 | 8,881 | 1,398,310 | 1,393,202 | −1,833 (−0.1%) |

runtime.mjs shrinks from 45,763 to 30,235 bytes. Basic ships more JS because
non-Embedded builds keep unused wrapper code such as JSDate, and therefore its glue.
