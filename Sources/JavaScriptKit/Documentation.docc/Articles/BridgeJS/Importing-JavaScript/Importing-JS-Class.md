# Importing a JavaScript class or object into Swift

This guide shows how to bind a JavaScript class (or object shape) so you can construct and use it from Swift with `@JSClass`.

## Steps

### 1. Declare a Swift struct with `@JSClass`

Add a struct that mirrors the JavaScript class. Use `@JSFunction` for the initializer and for methods, and `@JSGetter` / `@JSSetter` for properties. Property setters are exposed as functions (e.g. `setMessage(_:)`) because Swift property setters cannot `throw`.

```swift
import JavaScriptKit

@JSClass struct Greeter {
    @JSFunction init(id: String, name: String) throws(JSException)

    @JSGetter var id: String
    @JSGetter var message: String
    @JSSetter func setMessage(_ newValue: String) throws(JSException)

    @JSFunction func greet() throws(JSException) -> String
}
```

If the class is on `globalThis`, add `from: .global` to `@JSClass` and omit the type from `getImports()` in the next step.

For a class shipped as an ECMAScript module, put the origin on `@JSClass`:

```javascript
// JavaScript/greeter.js
export class Greeter {
    constructor(name) { this.name = name; }
    static named(name) { return new Greeter(name); }
    greet() { return `Hello, ${this.name}!`; }
}
```

```swift
@JSClass(from: .snippet("/JavaScript/greeter.js"))
struct Greeter {
    @JSFunction init(_ name: String) throws(JSException)
    @JSFunction static func named(_ name: String) throws(JSException) -> Greeter
    @JSFunction func greet() throws(JSException) -> String
}
```

Members of the class itself are `static`, including properties:

```swift
@JSClass(jsName: "Number", from: .global)
struct JSNumber {
    @JSGetter(jsName: "MAX_SAFE_INTEGER") static var maxSafeInteger: Double
}
```

To wrap a class exported by an installed npm package, use `from: .module(...)`. Pass `jsName: .default` when the class is the module's default export:

```swift
@JSClass(jsName: "File", from: .module("@bjorn3/browser_wasi_shim"))
struct WasiFile {
    @JSFunction init(_ data: JSObject) throws(JSException)
    @JSGetter var size: Int64
}
```

Nothing is copied for these, and you are responsible for making them resolvable at load time; see <doc:Unsupported-Features>.

The path's leading `/` denotes the Swift target root, not the filesystem root. The module's named class export is the root for construction and static members. Instance methods, getters, and setters operate on the wrapped object. Class members, including initializers and static members, cannot override the import origin. Use `jsName` on `@JSClass` to select a differently named class export. JavaScript inheritance may be implemented normally in the module; the Swift declaration describes the API visible on the exported class and its instances.

### 2. Wire the JavaScript side

**If you chose injection:** Implement the class in JavaScript and pass it in `getImports()`.

```javascript
// index.js
import { init } from "./.build/plugins/PackageToJS/outputs/Package/index.js";

class Greeter {
    constructor(id, name) { /* ... */ }
    get id() { /* ... */ }
    get message() { /* ... */ }
    set message(value) { /* ... */ }
    greet() { /* ... */ }
}

const { exports } = await init({
  getImports() {
    return { Greeter };
  }
});
```

**If you chose global or module-backed lookup:** Do not pass the class in `getImports()`; the runtime resolves it from `globalThis` or the copied module.

## Noncopyable wrappers

Declare the struct `~Copyable` to make each value own its reference to the JavaScript object directly, without the Swift heap allocation and reference counting of a ``JSObject``. The reference is released when the value is destroyed.

```swift
@JSClass struct Node: ~Copyable {
    @JSFunction init(_ name: String) throws(JSException)
    @JSGetter var name: String
    @JSFunction func append(_ child: borrowing Node) throws(JSException)
    @JSFunction func firstChild() throws(JSException) -> Node?
}
```

- Swift requires parameters of such a type to be `borrowing` or `consuming`. A `borrowing` parameter lends the reference for the call; a `consuming` one releases it when the call returns.
- The wrapper has a `jsRef` property of type ``JSUniqueRef`` instead of `jsObject`. `JSObject(node.takeJSRef())` converts a wrapper to a `JSObject`.
- `@JSGetter` cannot read a property whose type is a noncopyable wrapper, because Swift does not allow a throwing getter of a noncopyable type. <doc:Supported-Types> lists where these types can be used.

## Macro options

For optional parameters (`jsName`, `from`, etc.), see the API reference: ``JSClass(jsName:from:)``, ``JSFunction(jsName:from:onException:)``, ``JSGetter(jsName:from:onException:)``, and ``JSSetter(jsName:from:onException:)``.
