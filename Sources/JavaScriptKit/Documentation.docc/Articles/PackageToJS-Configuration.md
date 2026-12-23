# PackageToJS Configuration

Configure what a Swift target adds to the generated JavaScript package using a package-to-js.config.json file.

## Overview

> Important: This feature is still experimental. No API stability is guaranteed, and the API may change in future releases.

PackageToJS supports configuration through an optional `package-to-js.config.json` file in a Swift target directory. `swift package js` reads the file of every Swift target that the product depends on, including targets of other packages.

## File Location

```
Sources/
  YourTarget/
    package-to-js.config.json
    JavaScript/
      hooks.js
    YourTarget.swift
```

> Note: The target doesn't need the BridgeJS plugin. BridgeJS has its own configuration files. See <doc:BridgeJS-Configuration> for details.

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
