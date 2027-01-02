# PackageToJS Configuration

Configure what a Swift target adds to the generated JavaScript package using the bridge-js.config.json file.

## Overview

> Important: This feature is still experimental. No API stability is guaranteed, and the API may change in future releases.

PackageToJS reads its options from the same optional `bridge-js.config.json` and `bridge-js.config.local.json` files as BridgeJS. `swift package js` reads the files of every Swift target that the product depends on, including targets of other packages.

## File Location

```
Sources/
  YourTarget/
    bridge-js.config.json
    JavaScript/
      hooks.js
    YourTarget.swift
```

> Note: BridgeJS treats a target with a `bridge-js.config.json` file as a BridgeJS target. If a target that uses the BridgeJS plugin depends on it in the same package, apply the plugin to both, even if one has no `@JS` code. Otherwise the target doesn't need the plugin. See <doc:BridgeJS-Configuration> for the other options in the file.

## Configuration Options

### `instantiateHooks`

The path of a JavaScript module whose functions the generated package calls while it instantiates the WebAssembly module.

Use it in a library that needs its own WebAssembly imports or access to the instance. Apps that use the library need no extra setup.

Example:

```json
{
  "instantiateHooks": "/JavaScript/hooks.js"
}
```

The leading `/` denotes the target directory. The module must be in a subdirectory, because PackageToJS copies the whole directory into the package. The module can import other files from that directory.

```javascript
// Sources/YourTarget/JavaScript/hooks.js
export function addToCoreImports(imports, context) {
  imports.my_library = { now: () => performance.now() };
}

export function instrumentInstance(instance, context) {
  // Return a replacement instance, or nothing to keep this one.
}
```

Both exports are optional. They get the same arguments as the `addToCoreImports` and `instrumentInstance` options of `instantiate()` and run before them. The hooks of a target run after the hooks of its dependencies. With threads, they also run for the instance of each worker.

All instances in the same JavaScript context share the hooks module. If the hooks keep state for an instance, key it by `context._swift`. Both hooks get the same object, and each instance has its own.
