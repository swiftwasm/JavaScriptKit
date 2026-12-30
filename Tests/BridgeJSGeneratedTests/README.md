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

The test also fails if a combination in `xfail.txt` is no longer broken or a line matches nothing, so remove lines when you fix something. Change the files by hand. They say what BridgeJS should do, so don't derive them from what it does.

## Adding a type or position

The declarations come from `Plugins/BridgeJS/Sources/BridgeJSTestGen`. A new `BridgeType` case doesn't compile there until it has samples in `TypeSample.swift`. Positions are in `Position.swift`.

## Options

Run `node Tests/BridgeJSGeneratedTests/compile.mjs` directly to pass options:

- `--filter "import.result optional"`: Only the combinations whose position and type contain this text.
- `--isolated`: Compile every combination in its own module. By default, those that should work share a module with the others in the same position, which is faster but can hide that one depends on another.
- `--shard 1/4`: Only the first quarter of the combinations.
- `--jobs 4`: How many modules to compile at the same time.
- `--report report.json`: Write the outcome of every combination to a file.

The modules stay in `.build/generated-modules`, so that you can look at one that failed.
