# JavaScriptKit on BridgeJS

JavaScriptKit is a client of BridgeJS. BridgeJS owns the only `JSValue` ABI, and JavaScriptKit has no
conversion code or JavaScript glue of its own.

- `Sources/*/Host.swift` declares every JavaScript API the package calls with `@JSClass`, `@JSFunction` and
  `@JSGetter`. `Utilities/bridge-js-generate.sh` generates the checked-in glue. PackageToJS drops what an app
  does not import.
- `Sources/JavaScriptKit/JavaScript/dynamic.js` holds the few operations behind the dynamic `JSObject` API that
  JavaScript has no function for. Calls use `Reflect.apply` and `Reflect.construct`.
- `JSClosure` and `JSOneshotClosure` wrap a `JSTypedClosure<([JSValue]) throws(JSException) -> JSValue>`.
- `JSValue` arrays and results cross in one call through Wasm memory instead of one call per field.
- The runtime keeps what BridgeJS builds on: the object heap, bulk typed array copies, and messaging between
  workers.

[Measurements](Benchmarks/Results.md)

## Suggested PR boundaries

1. BridgeJS: pass `JSValue` arrays and results through memory. Keep the type of thrown primitives, and the typed
   `throws` of closure parameters.
2. BridgeJS: let JavaScriptKit declare its own `@JSClass` types.
3. JavaScriptKit: `Host.swift`, the dynamic operations and the event loop.
4. JavaScriptKit: composition instead of `JSObject` subclasses, and closures on `JSTypedClosure`. This is the
   source-breaking part.

## Source changes for a major release

| Previous use | Migration |
| --- | --- |
| Pass a callback where JSObject is required | Pass `callback.jsObject`. APIs accepting ConvertibleToJSValue still accept the callback itself. |
| `button.onclick = .object(callback)` | `button.onclick = callback.jsValue` |
| Call an inherited dynamic member or throwing function | Use `wrapper.jsObject` as the receiver, for example `try callback.jsObject.throws()`. |
| Pass a Symbol or BigInt through JSValue | Use `symbol.jsValue` or `bigInt.jsValue` to preserve the primitive tag. JSObject.construct now accepts only object values. |
| Compare wrapper identity | Use `==` for JS equality. Compare `jsObject` references with `===` only to test whether copies share the same Swift owner. Struct wrappers cannot be held weakly. |
| Require JSValueCompatible on a callback | Require ConvertibleToJSValue for passing a callback. Use JSObject for a function received from JS. A Swift registration cannot be reconstructed from an arbitrary JS function. |
| Rely on a JavaScript error passing through a non-throwing call such as `object.method!()` | Swift traps. Use `throws` or `throwing` to catch it. |
| Pass a `String` variable as `file:` to a closure initializer | It is a `StaticString`. |
| Rely on the JSBigIntExtended superclass constraint | Use JSBigInt explicitly for concrete wrapper operations. The protocol now requires JSValueCompatible and its integer conversions. |

Copies of a one-shot callback share one registration, including during reentry. In manual cleanup builds, releasing a copy releases the shared registration. Tracing reports a generated method as one method call. There is no intermediate dynamic property lookup to trace.
