# Release code size

The core series adds 5,919 bytes raw (+0.011%) and 5,129 bytes gzip (+0.025%)
to the benchmark browser files. The executable Wasm code section grows by 793
bytes. The JavaScript runtime grows from 45,763 to 50,116 bytes (+9.5% raw,
8,448 to 9,159 gzip). Generated bridge-js.js is unchanged in size.

These are linked benchmark artifacts, including Foundation and a large data
section. The percentages are specific to this executable. Smaller apps can see
a larger relative cost, particularly for the JS runtime. No app-level bundling,
minification, wasm-opt or external WASI shim is included.

## Core

Cumulative byte differences from base (1e9819c6). Code is part of Wasm.
Total includes Wasm and browser JS. Gzip compresses each file independently.

| Stage | Wasm code | Wasm file | JS | Total raw | Total gzip |
| --- | ---: | ---: | ---: | ---: | ---: |
| wrap 47a722df | −3,350 | −1,629 | +4,413 | +2,784 | +302 |
| calls f213d54a | +284 | +1,988 | +4,847 | +6,835 | +5,881 |
| throwing 32c4df94 | −438 | +1,248 | +4,847 | +6,095 | +4,599 |
| abi 963e1433 | −438 | +1,248 | +4,353 | +5,601 | +4,700 |
| prim 24cb1841 | −781 | +502 | +4,353 | +4,855 | +5,101 |
| props c5777a32 | −1,049 | +292 | +4,353 | +4,645 | +6,487 |
| final 7ae59c8b | +388 | +1,052 | +4,353 | +5,405 | +5,083 |
| values d2821bce | +793 | +1,566 | +4,353 | +5,919 | +5,129 |

The wrapper snapshot includes the transitional accessors and predates the
Object.assign cleanup described in [Core results](Core-results.md).
The largest step in compressed size is wrap → calls (+5,579 bytes).
Compression depends on layout throughout the file. The completed Wasm adds
15 defined functions, removes 1,416 data bytes and adds 2,189 bytes elsewhere
outside code and data. Gzip grows by 4,418 bytes for Wasm and 711 for JS.
Independent release rebuilds (prof-base and prof-values, before counter insertion)
reproduced the raw sizes and gave a combined gzip delta of +5,132 bytes.

## Scheduler

Each row compares adjacent [scheduler builds](Scheduler-results.md).
The scheduler harness was already present at the starting point (1994e355).

| Change | Wasm code | Wasm file | JS | Total raw | Total gzip |
| --- | ---: | ---: | ---: | ---: | ---: |
| Single wakeups | −2,869 | −3,436 | +1,475 | −1,961 | −265 |
| Single observer | −189 | −116 | +325 | +209 | +41 |
| Single FIFO | +884 | +1,096 | 0 | +1,096 | +540 |
| **Single total** | **−2,174** | **−2,456** | **+1,800** | **−656** | **+316** |
| Threaded wakeups | −617 | −783 | +1,475 | +692 | −95 |
| Threaded observer | −168 | −126 | +325 | +199 | +207 |
| Worker benchmark only | +3,231 | +3,583 | 0 | +3,583 | +1,307 |
| Threaded FIFO | +1,186 | +1,485 | 0 | +1,485 | −603 |
| **Threaded excluding benchmark step** | **+401** | **+576** | **+1,800** | **+2,376** | **−491** |

The last row sums production steps, excluding fcbb219b. It is an estimate
because the FIFO comparison includes the new benchmark on both sides.
The actual threaded endpoints differ by +5,959 raw and +816 gzip.
The worker-only test is excluded from single-thread builds.

## Reproduction

Use the release packages from the timing runs with Swift main snapshot
2026-08-11, wasip1 or wasip1-threads, Node 24.24.0 and gzip level 6.
Save each Package directory after building in Benchmarks with
`swift package --swift-sdk "$SWIFT_SDK_ID" js -c release`. Append
`-threads` to threaded labels to include the browser worker script.

```sh
node code-size.mjs base=/path/to/base values=/path/to/values fifo-threads=/path/to/fifo
```

[Raw byte counts](Code-size.json) include each file and Wasm section payload
sizes excluding section headers. settled and settledSingle correspond to the
observer stage (508c951e). All totals use complete files.
