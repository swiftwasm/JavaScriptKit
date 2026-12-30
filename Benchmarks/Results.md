# JavaScriptKit on BridgeJS, compared with main

For speed, main is 94274dbb with the harness added.

## Speed

Minimum of three interleaved processes per build, because the machine was shared.
Swift DEVELOPMENT-SNAPSHOT-2026-08-11-a, wasm32-unknown-wasip1, release without
wasm-opt, Node 24.24.0, Ryzen 9 5900HX. Lower is better.

| Case (ms per run) | main | This branch | Ratio |
| --- | ---: | ---: | ---: |
| Date getter | 54.21 | 2.46 | 22.0× |
| Date setter | 73.31 | 3.86 | 19.0× |
| Array length | 34.83 | 1.23 | 28.3× |
| Typed array byte length | 54.80 | 1.93 | 28.4× |
| Date string | 170.23 | 92.75 | 1.8× |
| Error message | 95.36 | 40.68 | 2.3× |
| Symbol key | 5.09 | 3.13 | 1.6× |
| BigInt round trip | 86.04 | 27.61 | 3.1× |
| Callback | 39.13 | 21.61 | 1.8× |
| One-shot create and call | 14.17 | 16.41 | 0.9× |
| Promise then registration | 1.69 | 1.64 | 1.0× |
| Call, 0 / 1 / 3 / 12 arguments | 5.30 / 13.77 / 17.70 / 33.37 | 5.58 / 7.34 / 9.37 / 16.41 | 0.9× / 1.9× / 1.9× / 2.0× |
| Throwing call, 0 / 1 / 3 / 12 arguments | 5.95 / 22.48 / 33.93 / 84.28 | 5.96 / 8.38 / 10.45 / 17.66 | 1.0× / 2.7× / 3.2× / 4.8× |

| Event loop (ns per operation) | main | This branch | Ratio |
| --- | ---: | ---: | ---: |
| Microtask chain | 2,374 | 203 | 11.7× |
| Promise resume | 6,198 | 1,958 | 3.2× |
| Host task yield | 22,220 | 12,175 | 1.8× |
| Timer batch | 1,927 | 2,061 | 0.9× |
| Task.yield | 440 | 448 | 1.0× |
| Task create and join | 606 | 614 | 1.0× |

Run `js -c release` in this directory, then `node run.js --filter Core/` and
`node scheduler.js 7`. `node profile-core.js` counts the calls into JavaScript.

## ElementaryUI: size

The two apps used in #836, built for production with Vite and Embedded Swift. Bytes, gzip in parentheses.

**Swiftle**

| | main | This branch | Change from main |
| --- | ---: | ---: | ---: |
| JavaScript bundle, minified | 40,545 (11,811) | 37,186 (10,922) | −7.5% |
| – `runtime.js` before bundling | 45,763 (8,448) | 30,235 (5,807) | −31.3% |
| – `bridge-js.js` before bundling | 23,534 (3,517) | 31,911 (4,607) | +31.0% |
| Wasm | 465,554 (169,632) | 448,502 (162,970) | −3.9% |
| – code section | 448,334 | 432,930 | −3.4% |
| – data section | 10,955 | 9,882 | −9.8% |
| **Total download, gzip** | **181,443** | **173,892** | **−4.2%** |

**PerformanceBenchmarks**

| | main | This branch | Change from main |
| --- | ---: | ---: | ---: |
| JavaScript bundle, minified | 40,207 (11,772) | 36,980 (10,929) | −7.2% |
| – `runtime.js` before bundling | 45,763 (8,448) | 30,235 (5,807) | −31.3% |
| – `bridge-js.js` before bundling | 22,382 (3,411) | 31,085 (4,589) | +34.5% |
| Wasm | 343,698 (127,243) | 328,178 (121,057) | −4.9% |
| – code section | 332,281 | 318,359 | −4.2% |
| – data section | 5,807 | 4,731 | −18.5% |
| **Total download, gzip** | **139,015** | **131,986** | **−5.1%** |

**`Examples/Basic`**, which uses the full standard library

| | main | This branch | Change from main |
| --- | ---: | ---: | ---: |
| JavaScript bundle, minified | 19,411 (5,608) | 37,539 (8,883) | +58.4% |
| Wasm | 3,837,178 (1,397,630) | 3,831,642 (1,392,947) | −0.3% |
| **Total download, gzip** | **1,403,238** | **1,401,830** | **−0.1%** |

## ElementaryUI: speed

Its js-framework-benchmark app in headless Chromium, median of 5 runs in ms (15 for "select row"). The versions were run alternately. The differences are within the noise. "Append rows" varies between about 92 and 125 ms from run to run.

| Operation | main | This branch |
| --- | ---: | ---: |
| Create rows | 81.6 | 78.8 |
| Replace all rows | 88.4 | 89.2 |
| Partial update | 170.0 | 170.2 |
| Select row | 20.3 | 20.0 |
| Swap rows | 47.1 | 47.0 |
| Remove row | 34.2 | 32.8 |
| Create many rows | 828.0 | 814.6 |
| Append rows to large table | 122.5 | 95.9 |
| Clear rows | 42.4 | 42.5 |

Memory use does not change either, for example 1.7 MB with 1,000 rows.

## Setup

main is 6eecc57d. Swift.org 2026-12-11-a snapshot and SDK, Binaryen 134, gzip level 6.
The ElementaryUI apps are at fcb3fbb plus the DOM.Node identity change of bfa86c1.
`elementary-size.mjs` measures them. Examples/Basic is bundled by esbuild without the WASI shim.
The speed test is ElementaryUI's own `measure-perf.mjs`, changed to serve a saved build.
