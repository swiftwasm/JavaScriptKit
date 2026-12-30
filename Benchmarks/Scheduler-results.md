# JavaScriptEventLoop scheduling measurements

Generated BridgeJS notifications replace Promise chaining for scheduled microtasks and avoid a separate JS closure for each drain. A shared Promise observer resumes awaiting tasks with one Swift registration for either outcome. A two-stack FIFO removes the cost of shifting queued worker jobs. The priority queue and the configurable scheduling hooks remain in place.

## Reproduction

After `npm ci` at the root, run these commands in Benchmarks with the matching Swift toolchain and SDK selected.

```sh
swift package --swift-sdk "$SWIFT_SDK_ID" js -c release
node scheduler.js 7
swift package --swift-sdk "$SWIFT_SDK_ID-threads" js -c release
node scheduler.js 7
```

The runner emits nanoseconds per operation. Swift measures elapsed time for a batch with ContinuousClock, divides by the number of operations and reports after the clock stops. One full warmup round is discarded. Use a new Node process for each batch of rounds.

Measurements used Swift DEVELOPMENT-SNAPSHOT-2026-08-11-a, matching wasip1 and wasip1-threads SDKs, Node 24.24.0, Linux x86-64 on a Ryzen 9 5900HX and no wasm-opt. The comparison used two processes of seven measured rounds per stage in forward and reverse order. CPUs 4–7 were allowed via taskset. The machine was shared and some compilation ran concurrently. [Raw samples](Scheduler-results.json) preserve each seven-round group in sequence.

| Build key | Commit | Change |
| --- | --- | --- |
| single / start | `1994e355` | Scheduler harness on the previous core refactor |
| wakeSingle / wake | `f297bf94` | Generated microtask, host drain and timer bindings |
| burst | `fcbb219b` | Single observer from `508c951e`, plus worker burst benchmark |
| fifoSingle / fifo | `29abd736` | Shared FIFO for microtasks and worker jobs |

## Results

Times are median **nanoseconds per operation**. Brackets show the 25th and 75th percentiles of batch averages. A ratio above 1 means faster.

### Single-threaded Wasm

| Operation | Before | After | Ratio |
| --- | ---: | ---: | ---: |
| Task.yield | 459 [453–476] | 488 [458–499] | 0.94× |
| Task create and join | 640 [619–655] | 635 [617–656] | 1.01× |
| Microtask chain | 1,574 [1,447–1,873] | 181 [172–202] | 8.71× |
| Timer batch | 2,956 [2,915–3,099] | 2,686 [2,357–3,111] | 1.10× |
| Promise resume | 5,333 [4,553–5,388] | 2,902 [2,561–3,182] | 1.84× |
| Host task yield | 33,722 [29,379–37,878] | 12,748 [12,378–18,232] | 2.65× |

### Threaded Wasm with one worker

| Operation | Before | After | Ratio |
| --- | ---: | ---: | ---: |
| Task.yield | 625 [612–704] | 620 [605–641] | 1.01× |
| Task create and join | 902 [877–915] | 903 [874–918] | 1.00× |
| Microtask chain | 2,569 [2,353–2,804] | 274 [260–282] | 9.37× |
| Timer batch | 3,672 [3,497–4,254] | 2,903 [2,485–3,423] | 1.27× |
| Promise resume | 8,022 [7,396–8,179] | 3,780 [3,544–3,934] | 2.12× |
| Host task yield | 35,516 [29,386–46,650] | 14,107 [12,528–21,175] | 2.52× |
| Worker round trip | 39,398 [34,668–40,972] | 27,769 [24,651–31,740] | 1.42× |
| Worker burst | 1,868 [1,855–1,983] | 1,237 [1,172–1,328] | 1.51× |
| Worker Promise resume | 9,324 [9,211–10,047] | 4,312 [3,924–4,684] | 2.16× |

The worker burst comparison starts at `fcbb219b`, immediately before the FIFO change. The other threaded comparisons start at `1994e355`. Worker startup and shutdown are outside timed regions. The worker benchmark checks the main-thread marker is absent on the worker.

### Incremental threaded measurements

| Operation | Baseline | BridgeJS wakeups | Single observer | FIFO |
| --- | ---: | ---: | ---: | ---: |
| Task.yield | 625 | 642 | 629 | 620 |
| Task create and join | 902 | 907 | 925 | 903 |
| Microtask chain | 2,569 | 263 | 270 | 274 |
| Timer batch | 3,672 | 2,762 | 2,802 | 2,903 |
| Promise resume | 8,022 | 5,046 | 3,825 | 3,780 |
| Host task yield | 35,516 | 14,304 | 14,586 | 14,107 |
| Worker round trip | 39,398 | 32,980 | 32,114 | 27,769 |
| Worker burst | — | — | 1,868 | 1,237 |
| Worker Promise resume | 9,324 | 5,912 | 4,309 | 4,312 |

## What the cases measure

- **Task.yield** runs 30,000 sequential yields. **Task create and join** awaits 10,000 detached tasks individually. Both normally stay inside a Swift drain. Neither showed a consistent benefit. Single-threaded yield was about 6% slower in this run.
- **Microtask chain** schedules 10,000 successive callbacks through the public scheduler hook. The runtime keeps one notification per callback to preserve interleaving with JS microtasks. It falls back to a resolved Promise if queueMicrotask is unavailable.
- **Timer batch** schedules and drains 1,000 zero-delay timers. This measures amortized throughput including host timer clamping, not individual timer latency.
- **Promise resume** awaits the same already-fulfilled Promise 5,000 times. **Worker Promise resume** runs the same operation on a worker and measures inside the worker. Neither includes network or producer delay.
- **Host task yield** runs 500 yields with yieldInterval set to zero to force host turns. Node uses setImmediate. MessageChannel and the timer fallback have functional tests only.
- **Worker round trip** creates and joins 500 tasks one by one on a prestarted worker. Message latency and host load affect this case. **Worker burst** enqueues 8,000 tasks from the only worker before awaiting completion, then checks all the returned indices. The new queue removes repeated array shifts.

Node can report a negative timeout warning during worker initialization on both builds when an already-due Swift sleep is scheduled. Initialization precedes warmup. The benchmark does not measure browser rendering or end-user application throughput.
