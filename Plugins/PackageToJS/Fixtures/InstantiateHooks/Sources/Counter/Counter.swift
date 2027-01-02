@_extern(wasm, module: "counter", name: "count")
private func hostCount(_ start: Int32) -> Int32

@_expose(wasm, "counter_increment")
public func increment(_ value: Int32) -> Int32 { value + 1 }

/// Calls the import that the hooks add, which calls `increment` back through the instance.
public func count(from start: Int32) -> Int32 { hostCount(start) }
