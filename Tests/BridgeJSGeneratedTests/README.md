# BridgeJS generated tests

Checks that BridgeJS works for every combination of a type and a position, such as "an optional `Int64` as the result of an imported function". For each one, a declaration goes through BridgeJS, and the generated Swift, JavaScript and TypeScript have to compile. BridgeJS may also reject the declaration with an error, but it must never crash or generate broken code.

```console
$ npm ci
$ make test-generated SWIFT_SDK_ID=<id>
```

This only compiles. What the generated code does at run time is tested in `Tests/BridgeJSRuntimeTests`.

## Expected results

A combination has to work unless it is in one of these files:

- `xfail.txt`: Known bugs. BridgeJS accepts the declaration, but crashes or generates broken code.
- `rejected.txt`: Limits of BridgeJS. It reports an error.

If a combination is in both, BridgeJS has to reject it. The test also fails if a combination in `xfail.txt` is no longer broken or a line matches nothing, so remove lines when you fix something. Change the files by hand. They say what BridgeJS should do, so don't derive them from what it does.

## Combination format

Each line in `xfail.txt` and `rejected.txt` is a position and a type, separated by a space:

```
# An optional `Int64` or `UInt64` as the result of an imported function, async or not
import.result* optional(*int64)
```

- `*` stands for any text, including none. `import.result*` matches `import.result` and `import.result.async`, but `import.result` doesn't match `import.result.async`.
- Names are case-sensitive, so `*int64` matches `int64` and `uint64`, but not `rawEnumInt64`.
- Lines may overlap, and their order doesn't matter.
- Lines that start with `#` are comments.

### Positions

| Position | Where the type is |
|:--|:--|
| `export.parameter`, `export.parameter.init` | Parameter of a `@JS` function or initializer |
| `export.result`, `export.result.method` | Result of a `@JS` function or method |
| `export.result.throwing`, `export.result.async`, `export.result.asyncThrowing` | Result of a `@JS` function with these effects |
| `export.property` | Property of a `@JS class` |
| `export.structField` | Field of a `@JS struct` |
| `export.enumPayload` | Associated value of a `@JS enum` |
| `protocol.parameter`, `protocol.result`, `protocol.property` | Member of a `@JS protocol` |
| `import.parameter`, `import.parameter.init` | Parameter of a `@JSFunction` function or initializer |
| `import.result`, `import.result.async` | Result of a `@JSFunction` function |
| `import.getter`, `import.setter` | `@JSGetter` or `@JSSetter` |
| `jsClosure.argument`, `jsClosure.result` | Closure that a `@JS` function takes, so JavaScript implements it |
| `swiftClosure.argument`, `swiftClosure.result`, `swiftClosure.result.throwing`, `swiftClosure.result.async` | `JSTypedClosure` that a `@JSFunction` function takes, so Swift implements it |
| `returnedClosure.argument`, `returnedClosure.result`, `returnedClosure.result.async` | Closure that a `@JS` function returns, so Swift implements it |

### Types

A type is one of the names in `TypeSample.swift`, such as `int64`, `jsObject` or `swiftClass`, either as it is or in one container:

| Type | Swift |
|:--|:--|
| `int64` | `Int64` |
| `optional(int64)` | `Int64?` |
| `undefinedOr(int64)` | `JSUndefinedOr<Int64>` |
| `array(int64)` | `[Int64]` |
| `dictionary(int64)` | `[String: Int64]` |

## Adding a type or position

The declarations come from `Plugins/BridgeJS/Sources/BridgeJSTestGen`. A new `BridgeType` case doesn't compile there until it has samples in `TypeSample.swift`. Positions are in `Position.swift`, and the table above lists them.

## Options

Run `node Tests/BridgeJSGeneratedTests/compile.mjs` directly to pass options:

- `--filter "import.result optional"`: Only the combinations whose position and type contain this text.
- `--isolated`: Compile every combination in its own module. By default, those that should work share a module with the others in the same position, which is faster but can hide that one depends on another.
- `--shard 1/4`: Only the first quarter of the combinations.
- `--jobs 4`: How many modules to compile at the same time.
- `--report report.json`: Write the outcome of every combination to a file.

The modules stay in `.build/generated-modules`, so that you can look at one that failed.
