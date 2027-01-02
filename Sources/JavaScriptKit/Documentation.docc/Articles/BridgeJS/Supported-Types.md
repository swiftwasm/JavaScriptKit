# Supported Types

Swift types and their JavaScript/TypeScript equivalents at the BridgeJS boundary.

## Swift and JavaScript type mapping

| Swift type | JavaScript | TypeScript |
|:--|:--|:--|
| `Int`, `UInt`, `Double`, `Float` | number | `number` |
| `Int64`, `UInt64` | bigint | `bigint` |
| `String` | string | `string` |
| `Bool` | boolean | `boolean` |
| `Void` | - | `void` |
| `[T]` | array | `T[]` |
| `[String: T]` | object | `Record<string, T>` |
| `Optional<T>` | `null` or `T` | `T \| null` |
| ``JSUndefinedOr`` `<T>` | `undefined` or `T` | `T \| undefined` |
| ``JSObject`` | object | `object` |
| ``JSUniqueRef`` | object | `any` |
| `~Copyable` `@JSClass` struct | object | the struct's name |
| ``JSValue`` | any | `any` |
| ``JSTypedArray`` `<T>` | TypedArray | `Uint8Array`, `Float32Array`, etc. |
| `Span<T>`, `MutableSpan<T>` | TypedArray view of Wasm memory | `Uint8Array`, `Float32Array`, etc. |

### Integer range

`Int` and `UInt` are 32 bits wide on wasm32, and BridgeJS does not check the range of the numbers it receives from JavaScript. A number outside the range wraps, and the fraction of a number is dropped, without an error: a Swift `Int` parameter receives `1` for `4294967297`.

Use `Int64` or `UInt64` for larger integers. They take a `bigint`, and passing a `number` throws a `TypeError`. `Double` represents every integer up to `Number.MAX_SAFE_INTEGER` exactly and keeps the type `number`.

### TypedArray mapping

When using `JSTypedArray<T>` (or convenience typealiases) in `@JS` signatures, the TypeScript type maps to the corresponding JavaScript TypedArray:

| Swift | TypeScript |
|:--|:--|
| `JSTypedArray<UInt8>` / `JSUint8Array` | `Uint8Array` |
| `JSTypedArray<Int32>` / `JSInt32Array` | `Int32Array` |
| `JSTypedArray<Float>` / `JSFloat32Array` | `Float32Array` |
| `JSTypedArray<Double>` / `JSFloat64Array` | `Float64Array` |

See <doc:Exporting-Swift-Array> for usage details.

### Spans

`Span<T>` and `MutableSpan<T>` pass memory to JavaScript without copying it. They take the element types of ``JSTypedArray`` and are supported only as parameters of synchronous `@JSFunction` declarations. A `MutableSpan` parameter must be `consuming`:

```swift
@JSFunction func checksum(_ bytes: Span<UInt8>) throws(JSException) -> Double
@JSFunction func fillSamples(_ samples: consuming MutableSpan<Float>) throws(JSException)

func render(into samples: inout [Float]) throws(JSException) {
    try fillSamples(samples.mutableSpan)
}
```

JavaScript receives a TypedArray view of Wasm memory and must follow these rules:

- Do not use the view after the function returns. Copy it with `slice()` to keep the elements.
- Do not write to the view of a `Span`.
- If JavaScript calls into Swift and Wasm memory grows, the view becomes empty and later writes to it are lost.
- In builds with threads, the view is backed by a `SharedArrayBuffer`. Some Web APIs, such as `crypto.getRandomValues`, reject such views, so pass them a copy and write the result back with `set()`.

### Noncopyable references

``JSUniqueRef`` is the `~Copyable` counterpart of ``JSObject``. It avoids the Swift heap allocation and reference counting of a `JSObject`. Swift requires its parameters to be marked `borrowing` or `consuming`:

```swift
@JSFunction func makeNode() throws(JSException) -> JSUniqueRef
@JSFunction func appendNode(_ node: borrowing JSUniqueRef) throws(JSException)

@JS func identity(_ node: consuming JSUniqueRef) -> JSUniqueRef { node }
```

`JSUniqueRef`, `~Copyable` `@JSClass` structs (see <doc:Importing-JS-Class>), and optionals of them are supported as:

- parameters of `@JSFunction` and `@JSSetter` declarations, and of `@JS` functions, methods, and class initializers
- return types of `@JSFunction` and `@JS` functions and methods, including `async` ones
- parameters and return types of closures, including `async` ones

They are not supported elsewhere, such as in properties, struct fields, enum payloads, arrays, dictionaries, and protocols. Use `JSObject` there; `JSObject(ref)` converts a `JSUniqueRef` by taking over its reference.

A closure parameter is also `borrowing` or `consuming`, and the two make different closure types. Use `consuming` to keep the reference after the closure returns:

```swift
@JSFunction func onNode(_ body: JSTypedClosure<(consuming JSUniqueRef) -> Void>) throws(JSException)
```

With Swift 6.3, creating a `JSTypedClosure` from a closure literal is ambiguous if the module uses closure types that differ only in `borrowing` and `consuming`. Store the closure in a variable with an explicit type first:

```swift
let body: (consuming JSUniqueRef) -> Void = { ref in ... }
let closure = JSTypedClosure<(consuming JSUniqueRef) -> Void>(body)
```

## Generic type parameters

An imported `@JSFunction` can be generic over a type parameter constrained to `BridgedSwiftGenericBridgeable` (see <doc:Importing-JS-Function>); exported `@JS` functions cannot yet. The constraint is satisfied by:

- all supported primitives and `String`
- ``JSValue``, ``JSObject``, ``JSTypedArray`` and any copyable `@JSClass` struct
- any `@JS` struct, `@JS` enum, or `final @JS class`, including ones from another linked module
- `[T]`, `T?`, ``JSUndefinedOr`` `<T>` and `[String: T]` of any of these, also nested

Do not write the conformance by hand; marking the type `@JS` or `@JSClass` is what provides it, together with the JavaScript side of the bridge.

## See Also

- <doc:Generating-from-TypeScript>
