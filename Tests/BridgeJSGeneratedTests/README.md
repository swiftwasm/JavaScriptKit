# BridgeJS generated tests

Checks that BridgeJS works for every combination of a type and a position, such as "an optional `Int64` as the result of an imported function". For each one, a declaration goes through BridgeJS, and the generated Swift, JavaScript and TypeScript have to compile. BridgeJS may also reject the declaration with an error, but it must never crash or generate broken code.

```console
$ npm ci
$ make test-generated SWIFT_SDK_ID=<id>
```

This only compiles. What the generated code does at run time is tested in `Tests/BridgeJSRuntimeTests`.

## expected.json

A combination has to work unless a rule in `expected.json` says otherwise. The first matching rule wins, and `*` in a type or position stands for any text.

- `supported`: It works. Only needed as an exception to a later rule.
- `rejected`: BridgeJS reports an error, for the reason in `why`.
- `known-bug`: It is broken, because of the entry in `bugs`.

The test also fails if a known bug no longer happens or a rule is unused, so remove rules when you fix something. Change this file by hand. It says what BridgeJS should do, so don't derive it from what BridgeJS does.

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
