# Promise registration investigation

The original full-suite 5.24 → 6.80 ms observation did not reproduce in isolation.
The original runs had no GC or tiering trace, so their exact cause remains unknown.
This measures 1,000 public then(success:) registrations on a resolved Promise.
Neither callback execution nor scheduler resumption is timed.

## Median ms per batch

| Condition | Original 1e9819c6 | BridgeJS wrappers 47a722df | Completed core d2821bce |
|---|---:|---:|---:|
| Fresh, warmup pending | 1.803 | 1.520 | 1.681 |
| Fresh, warmup drained | 1.632 | 0.684 | 0.687 |
| Reused, drained | 1.344 | 0.718 | 0.772 |
| Fresh, preceding one-shot case, pending | 1.688 | — | 0.625 |
| Fresh, preceding one-shot case, drained | 1.611 | — | 0.570 |

The improvement is already visible when core_then replaces dynamic method lookup.
This comparison cannot isolate composition. The preceding case alone did not reproduce the regression.

The original runner times a second batch before any warmup callbacks execute.
With pending work, fresh-instance IQRs overlap widely (1.49–3.90 vs 0.87–2.46 ms).
Node reported GC overlapping 11/60 original and 8/60 completed pending samples,
zero in either drained group. Even excluding GC overlaps the pending medians
were 1.67 and 1.55 ms. Yielding also allows JIT work and changes heap state.
Pending always ran first in each pair. These data cannot assign the difference to GC alone.

## Runtime entries per batch

| Counter | Original pending | Completed pending | Original drained | Completed drained |
|---|---:|---:|---:|---:|
| swift_retain | 9,003 | 5,003 | 9,003 | 5,003 |
| swift_nonatomic_release | 20,010 | 9,010 | 20,009 | 9,009 |
| swift_allocObject | 12,004 | 6,003 | 12,003 | 6,002 |
| malloc | 12,005 | 6,004 | 12,004 | 6,003 |
| malloc requested bytes | 286,165 | 158,133 | 220,081 | 92,049 |
| free | 10,005 | 4,004 | 10,004 | 4,003 |
| Linear memory growth in bytes | 65,536 | 65,536 | 0 | 0 |

Both builds leave 2,000 more malloc calls than frees per registration batch.
Draining one batch contributes 2,000 more frees than mallocs in both builds.
The extra pending batch costs 66,084 additional requested bytes in each build.
The same one-page growth in both builds cannot explain a differential regression by itself.
The drained counter sample follows two batches and their settlement on the same instance.

Counts include the benchmark callback. In this SDK swift_release calls
swift_nonatomic_release, so use the latter once. No bulk ARC calls occurred.
Entries can include no-ops and miss inlined operations. Swift object and malloc
counts overlap. Requested bytes do not measure resident memory or JS allocations.

For 100,000 BigInt iterations, both builds had 800,003 retains and 1,300,010
nonatomic releases, with one fewer malloc after refactoring. For 100,000 callbacks,
retains increased from 300,007 to 400,007 while malloc calls fell from 400,006 to
300,006 and requested bytes fell from 8,100,117 to 4,900,097. This does not isolate
the cause of the earlier small timing differences.

## Reproduction

Use the scripts from this commit with single-thread release packages from each revision.
Node 24.24.0, Swift main snapshot 2026-08-11, wasip1, no wasm-opt.
From Benchmarks after building with swift package --swift-sdk "$SWIFT_SDK_ID" js -c release, run

```sh
pkg=.build/plugins/PackageToJS/outputs/Package
taskset -c 6 node profile-promise.mjs "$pkg"
PREFIX_ONESHOT=1 taskset -c 6 node profile-promise.mjs "$pkg"
python3 instrument-arc.py .build/out/Products/Release-webassembly-wasm32/Benchmarks.wasm /tmp/counters.wasm
node profile-promise.mjs "$pkg" /tmp/counters.wasm
```

[Samples](Promise-profile.json) store each process as arrays of [elapsed ms, GC overlap ms]
rounded to five decimals. pr uses six processes per endpoint in alternating build order,
plus four standalone wrapper runs. pre uses four processes per endpoint with two
10,000-call one-shot batches before each fresh warmup. Each process alternates
10 pending and 10 drained fresh samples then reuses a separate instance for 10 warmups
and 50 steady samples. Medians pool samples within each condition. The harness
captures benchmark bodies and calls them after suite registration, unlike the inline
full-suite runner. No forced GC. Counter runs are separate using rebuilt named
products whose Wasm code sections matched the saved timing packages byte for byte.
