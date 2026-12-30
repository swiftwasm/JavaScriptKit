# Moving JavaScriptKit internals to BridgeJS

Design proposal against `94274dbb`. Keep the public dynamic API. Generate the operations whose signatures we know, share the representation of arbitrary values, and make JSObject the final owner of a shared handle. Treat speed and removal of duplicate ABI code as separate outcomes.

## 1. Establish a baseline

Extend `Benchmarks/Sources/JSObjectBenchmarks.swift` with paired implementations on the same receiver. Start with JSDate.fullYear. Compare the current getter, a BridgeJS binding in the benchmark target, and the eventual internal binding. Use a valid fixed date, consume the result, and time construction separately. Add a setter, array length and push, dynamic calls with 0/1/3/many arguments, throwing success and failure, and closure creation, invocation and release. Include both numeric and reference results.

Use release Wasm, pin the SDK and Node versions, warm up, repeat adaptive runs and save JSON baselines using the benchmark README. Report median time per operation and run-to-run spread, Wasm and JS bytes, and separately instrument imports, heap retains/releases and peak live handles. Verify steady-state handle counts after teardown. Agree on regression tolerances from baseline noise before switching defaults. Keep unrelated dynamic calls as controls.

## 2. Prove one generated internal binding

JSDate already stores a JSObject. Its fullYear getter currently looks up getFullYear, obtains a function object, calls it with a receiver and extracts a number. Generate an internal receiver binding equivalent to `receiver.getFullYear()` returning Double. Keep the existing Swift Int conversion, including invalid-date behavior. Check the emitted JS for a single receiver call with no intermediate function handle or argument buffer. Preserve overrides, receiver identity and exception behavior. Do not cache the prototype method.

First prove the call in Benchmarks, which already consumes BridgeJS. Then declare the bindings in `Host.swift` with the public `@JSClass`, `@JSFunction` and `@JSGetter` macros and generate them ahead of time, as WASIShim already does. The only generator change is to omit the self-import inside JavaScriptKit. PackageToJS finds the checked-in skeleton through the target dependency graph, links the glue into `bridge-js.js` and drops the bindings that the Wasm does not import. Consumers need no plugin or metadata of their own.

Check in the generated files, regenerate them with `Utilities/bridge-js-generate.sh` and fail CI on drift. Build from a clean checkout with generation disabled. Test a plain JavaScriptKit app and a BridgeJS app, including two runtime instances. Check runtime version negotiation before retiring imports. If the measured gain disappears after integration, inspect generated glue and code size before expanding coverage.

## 3. Migrate wrappers operation by operation

- Move the remaining JSDate numeric getters and setters first. Preserve omitted arguments and return conventions. Then cover JSArray and JSError properties where signatures match.
- For JSPromise keep callback retention and rejection mapping in Swift. For JSTypedArray keep bulk memory transfers specialized. Benchmark these independently before changing either path.
- Keep public names, availability, and Swift conversions in the wrappers. Use internal generated views over existing handles. Avoid a second owning reference or repeated constructor checks for a known receiver. Leave generic or unsupported operations on the dynamic path.

## 4. Consolidate the value and call ABI

BridgeJSIntrinsics already uses withRawJSValue and RawJSValue. Replacing those primitives with calls back into BridgeJS would create a cycle. Work from the bottom up.

1. Inventory the Swift, C and TypeScript representations in JSValue, ConvertibleToJSValue, BridgeJSIntrinsics, _CJavaScriptKit and Runtime/src/js-value.ts. Specify tag, payload fields, ownership and exception signaling once. Generate matching constants and conversion cases where duplicated. Keep heap management, thread checks and memory access as leaf primitives.
2. Share encoding and decoding across direct parameters, stack returns and raw argument buffers. Preserve their distinct lifetimes. Borrow input handles through the call, retain escaping values and adopt owned results once. Test all tags, null versus undefined, negative zero, NaN, symbols, BigInt, nested calls and exceptions including thrown primitives.
3. Route JSObject+CallAsFunction and JSThrowingFunction through a common internal call description. Generate the supported combinations of receiver, construction and catch behavior at build time. Preserve the no-catch path. Keep a buffer adapter for arbitrary argument lists and host callbacks. Only add fixed-arity dynamic fast paths if measured savings justify extra imports.
4. Cover string, symbol and index access in JSValue.swift. Preserve lookup timing for extracted methods and accessors. A fused lookup and call is safe only when argument evaluation and observable property reads remain in order. Test proxies and reentrant callbacks. Remove superseded swjs imports and C declarations only after checking all targets and supported runtime pairings.

## 5. Remove inheritance in a separate release track

Add a jsObject accessor to the four current subclasses while they still inherit JSObject. Migrate internal callers, examples and dependent packages first. Document explicit conversion for parameters expecting JSObject and inherited dynamic operations. Keep JSValue conversion on the wrapper itself. Ship the actual subtype removal in a major release.

| Type | Proposed representation | Invariants |
| --- | --- | --- |
| JSSymbol | Small struct storing JSObject | Preserve symbol tag, identity, property keys and registry behavior. |
| JSBigInt | Small struct storing JSObject | Preserve bigInt tag, numeric equality, signed and unsigned conversions and optional BigInt support. |
| JSOneshotClosure | Struct with shared registration state and JSObject | All copies share one invocation and cleanup, including reentry. |
| JSClosure | Same ownership model, with reusable registration | Preserve manual and automatic cleanup modes, diagnostics, and callback lifetime after Swift drops its copy. |

Use JSTypedClosure as the composition example. Do not apply JSBridgedClass defaults to primitives, which would encode them as objects. Avoid cycles between the registry, callback state and JSObject. If a closure needs class identity or a deinit check, start with a final composed class and measure the extra allocation before choosing a struct. Audit weak references, identity comparisons, generic constraints, dictionary literals, callable syntax and overload resolution. Forward common calls explicitly where worthwhile.

Once all subclasses are gone, make JSObject final and revisit its explicit StackLiftResult and required initializers. Check public API diffs and compile migration fixtures. Benchmark this change separately from generated dispatch. A struct containing JSObject still owns a class reference.

## Release criteria

Run JavaScriptKitTests, BridgeJSRuntimeTests, BridgeJSGlobalTests, BridgeJSIdentityTests and the BigInt, Foundation and event-loop suites on applicable configurations. Include Embedded Swift, threaded builds, worker ownership and closure cleanup modes. Verify generated artifacts, plain runtime startup, source migration examples and benchmark deltas per stage. Keep each wrapper migration independently revertible until the old ABI is retired. Start with the benchmark and Date experiment before committing to generator or public API changes.

## Implementation and migration

The [measurements](Benchmarks/Core-results.md) cover the local series. The main speedups came from direct typed imports and avoiding argument conversions. The callback and primitive representation changes are a separate source-compatibility decision.

### Suggested PR boundaries

1. Benchmarks and transitional `jsObject` accessors. Downstream code can migrate while inheritance still works.
2. `@JS` declarations for the host APIs in JavaScriptKit and JavaScriptEventLoop, their generated glue and typed wrappers. Run `Utilities/bridge-js-generate.sh` after editing a `Host.swift`. Consumers need no new build plugin, but every app now has a `bridge-js.js`. `getImports` stays optional in the TypeScript API unless the app has imports to inject. A loader that uses only the npm runtime must also provide these imports.
3. Shared dynamic invocation and the throwing overload for preconverted arrays.
4. Generated tags and dynamic imports. Keep the existing variable-length buffer ABI for arbitrary calls.
5. Primitive composition and shared property lifting.
6. Closure composition, one-shot reentry handling and final JSObject.
7. Generated Swift payload conversions and benchmark artifacts.

### Source changes for a major release

| Previous use | Migration |
| --- | --- |
| Pass a callback where JSObject is required | Pass `callback.jsObject`. APIs accepting ConvertibleToJSValue still accept the callback itself. |
| `button.onclick = .object(callback)` | `button.onclick = callback.jsValue` |
| Call an inherited dynamic member or throwing function | Use `wrapper.jsObject` as the receiver, for example `try callback.jsObject.throws()`. |
| Pass a Symbol or BigInt through JSValue | Use `symbol.jsValue` or `bigInt.jsValue` to preserve the primitive tag. JSObject.construct now accepts only object values. |
| Compare wrapper identity | Use `==` for JS equality. Compare `jsObject` references with `===` only to test whether copies share the same Swift owner. Struct wrappers cannot be held weakly. |
| Require JSValueCompatible on a callback | Require ConvertibleToJSValue for passing a callback. Use JSObject for a function received from JS. A Swift registration cannot be reconstructed from an arbitrary JS function. |
| Rely on the JSBigIntExtended superclass constraint | Use JSBigInt explicitly for concrete wrapper operations. The protocol now requires JSValueCompatible and its integer conversions. |

Copies of a one-shot callback share one registration, including during reentry. In manual cleanup builds, releasing a copy releases the shared registration. Tracing reports a generated method as one method call. There is no intermediate dynamic property lookup to trace.

The direct bindings cover Date methods, array lengths and filtering, typed-array lengths, Error name and message, and Promise callback registration. Constructors, dynamic keys, sparse-array membership checks, optional error stacks, Promise resolution and rejection, bulk typed-array copies, and host callback buffers still use the generic or specialized runtime paths. This keeps omitted arguments, exception behavior and memory ownership explicit.
