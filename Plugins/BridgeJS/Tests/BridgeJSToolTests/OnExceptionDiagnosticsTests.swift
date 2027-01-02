import Testing

@testable import BridgeJSCore

@Suite struct OnExceptionDiagnosticsTests {
    @Test(arguments: [
        "@JSFunction(onException: .trap) func f() throws(JSException)",
        "@JSFunction(onException: .unsafeUnwind) func f() async",
        "@JSClass struct C { @JSFunction(onException: .trap) init() throws(JSException) }",
        "@JSClass struct C { @JSSetter(onException: .unsafeUnwind) func setX(_ x: Int) throws(JSException) }",
    ])
    func rejectsEffectsOnNonThrowingDeclarations(source: String) {
        expectDiagnostic(source: source, contains: "declarations must not be throws or async")
    }

    @Test(arguments: [
        "@JSFunction func f()",
        "@JSFunction(onException: .throws) func f()",
    ])
    func requiresThrowsByDefault(source: String) {
        expectDiagnostic(source: source, contains: "declarations must be throws")
    }

    @Test(arguments: [
        "let mode = 1\n@JSFunction(onException: mode) func f() throws(JSException)",
        "@JSGetter(onException: .ignore) var x: Int",
    ])
    func rejectsUnknownBehaviors(source: String) {
        expectDiagnostic(source: source, contains: "onException must be '.throws', '.trap' or '.unsafeUnwind'.")
    }
}
