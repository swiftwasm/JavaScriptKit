@JSFunction(onException: .throws) func checked(_ value: String) throws(JSException) -> String
@JSFunction(onException: .trap) func trapping(_ value: String) -> String
@JSFunction(onException: .unsafeUnwind) func unwinding(_ value: String) -> String
@JSFunction(onException: .unsafeUnwind) func unwindingVoid()

@JSGetter(from: .global, onException: .trap) var trappingGlobal: Int
@JSGetter(from: .global, onException: .unsafeUnwind) var unwindingGlobal: Int

@JSClass
struct Trapping {
    @JSFunction(onException: .trap) init(_ name: String)
    @JSFunction(onException: .trap) static func make() -> Trapping
    @JSFunction(onException: .trap) func call(_ values: [Int]) -> [Int]
    @JSGetter(onException: .trap) var name: String
    @JSSetter(onException: .trap) func setName(_ name: String)
}

@JSClass
struct Unwinding {
    @JSFunction(onException: .unsafeUnwind) init(_ name: String)
    @JSFunction(onException: .unsafeUnwind) static func make() -> Unwinding
    @JSFunction(onException: .unsafeUnwind) func call(_ values: [Int]) -> [Int]
    @JSGetter(onException: .unsafeUnwind) var name: String
    @JSSetter(onException: .unsafeUnwind) func setName(_ name: String)
}
