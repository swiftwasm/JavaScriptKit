# Importing a JavaScript function into Swift

This guide shows how to bind a JavaScript function so it is callable from Swift using `@JSFunction`.

## Steps

### 1. Declare the function in Swift with `@JSFunction`

Match the JavaScript name and signature. Use Swift types that bridge to the JS types you need (see <doc:Supported-Types>).

```swift
import JavaScriptKit

@JSFunction func add(_ a: Double, _ b: Double) throws(JSException) -> Double
@JSFunction func setTitle(_ title: String) throws(JSException)
```

To bind a function that lives on the JavaScript global object (e.g. `parseInt`, `setTimeout`), add `from: .global`. Use `jsName` when the Swift name differs from the JavaScript name - see the ``JSFunction(jsName:from:onException:)`` API reference for options.

To ship the function with the Swift target, put it in a `.js` or `.mjs` ECMAScript module and use a target-rooted path:

```javascript
// JavaScript/math.js
export function add(a, b) { return a + b; }
```

```swift
@JSFunction(from: .snippet("/JavaScript/math.js"))
func add(_ a: Double, _ b: Double) throws(JSException) -> Double
```

The leading `/` denotes the Swift target root, not the filesystem root. BridgeJS copies explicitly referenced modules into the generated PackageToJS package. Multiple declarations may reference the same file; it is copied and imported only once. `jsName` selects a differently named export, otherwise BridgeJS uses the normalized Swift name.

To call a Node builtin or an installed npm package instead, use `from: .module(...)`. The specifier is passed to the JavaScript module resolver verbatim:

```swift
@JSFunction(jsName: "basename", from: .module("node:path"))
func basename(_ path: String) throws(JSException) -> String

@JSFunction(jsName: "chunk", from: .module("lodash/fp"))
func chunk(_ input: JSObject, _ size: Int) throws(JSException) -> JSObject
```

Nothing is copied for these, and you are responsible for making them resolvable at load time; see <doc:Unsupported-Features> for what that entails. To call the module's default export instead of a named one, pass `jsName: .default`.

SwiftPM does not know what to do with `.js`/`.mjs` files inside a target, so exclude the directory holding them to avoid an "unhandled files" warning:

```swift
.target(
    name: "MyApp",
    exclude: ["JavaScript"],
    plugins: [.plugin(name: "BridgeJS", package: "JavaScriptKit")]
)
```

### 2. Provide the implementation at initialization

Return the corresponding function(s) in the object passed to `getImports()` when initializing the WebAssembly module.

```javascript
// index.js
import { init } from "./.build/plugins/PackageToJS/outputs/Package/index.js";

const { exports } = await init({
  getImports() {
    return {
      add: (a, b) => a + b,
      setTitle: (title) => { document.title = title },
    };
  }
});
```

If you used `from: .global` or `.module`, do not pass the function in `getImports()`. Module-only bindings do not require `getImports()` at all.

### 3. Handle errors

Bound functions are `throws(JSException)`. Call them with `try` or `try?`; they throw when the JavaScript implementation throws.

Pass `onException` to declare a function that does not throw:

| `onException` | If JavaScript throws |
|:--|:--|
| `.throws` (default) | Swift throws a `JSException` |
| `.trap` | The program stops, like `try!` |
| `.unsafeUnwind` | The exception passes through Swift to the JavaScript code that called it, without running any Swift cleanup |

```swift
@JSFunction(from: .global, onException: .trap) func parseFloat(_ text: String) -> Double
```

`@JSGetter` and `@JSSetter` accept it too. See ``JSExceptionBehavior`` before you use `.unsafeUnwind`: it leaks memory and can leave values half-updated.

## Generic functions

A `@JSFunction` can be generic over a type parameter constrained to `BridgedSwiftGenericBridgeable`, so one declaration serves every bridged type:

```swift
@JSFunction func parse<T: BridgedSwiftGenericBridgeable>(_ json: String) throws(JSException) -> T

let user: User = try parse(jsonString)   // T inferred from the call site
```

`T` can be any supported primitive, `String`, `JSValue`, `JSObject`, a `@JSClass` struct, or a `@JS` struct, `@JS` enum, or `final @JS class` (see <doc:Supported-Types>). It can also be an array, optional or string-keyed dictionary of these, such as `[String: [User?]]`. In the declaration, use `T` bare or wrapped as `[T]`, `T?`, or `[String: T]`. A function may declare multiple type parameters, and a return-only generic (`func make<T>() -> T`) works too. Generic initializers, methods, and static methods on `@JSClass` types are supported the same way. `async` generic functions and `where` clauses are not supported.

Generic imports can also constrain `T` to `@JS` protocols, as in `T: BridgedSwiftGenericBridgeable & P & Q`. If `P` inherits `BridgedSwiftGenericBridgeable`, use `T: P`:

```swift
import JavaScriptKit

@JS protocol Named: BridgedSwiftGenericBridgeable { var name: String { get } }
@JSFunction func display<T: Named>(_ value: T) throws(JSException)
```

Constraints may use `@JS` protocols from dependency modules, including qualified names such as `T: BridgedSwiftGenericBridgeable & Models.Named`. Concrete conformers must expose the required members to JavaScript too, including marking methods with `@JS`. This does not enable existential compositions such as `any P & Q`; the generic-import limitations above still apply.

## Supported features

| Feature | Status |
|:--|:--|
| Primitive parameter/result types (e.g. `Double`, `Bool`) | ✅ |
| `String` parameter/result type | ✅ |
| `Span`/`MutableSpan` parameters (see <doc:Supported-Types>) | ✅ |
| Generic parameter/result types (constrained to `BridgedSwiftGenericBridgeable`) | ✅ |
| `@JS` protocol constraints on generic imports | ✅ |
| Async function | ❌ |
