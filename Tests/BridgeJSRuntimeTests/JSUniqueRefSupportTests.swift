import JavaScriptKit
import Testing

@JSClass struct JSUniqueRefHolder {
    @JSGetter var ref: JSObject
    @JSSetter func setRef(_ value: borrowing JSUniqueRef) throws(JSException)
    @JSFunction init(_ ref: borrowing JSUniqueRef) throws(JSException)
    @JSFunction func exchange(_ ref: consuming JSUniqueRef) throws(JSException) -> JSUniqueRef
}

@JSClass struct JSUniqueRefSupportImports {
    @JSFunction static func makeObject(_ value: Int) throws(JSException) -> JSUniqueRef
    @JSFunction static func readValue(_ ref: borrowing JSUniqueRef) throws(JSException) -> Int
    @JSFunction static func consumeValue(_ ref: consuming JSUniqueRef) throws(JSException) -> Int
    @JSFunction static func roundTripOptional(_ ref: borrowing JSUniqueRef?) throws(JSException) -> JSUniqueRef?
    @JSFunction static func throwInsteadOfReturning(_ ref: borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef
    @JSFunction static func readValuesAsync(
        _ ref: borrowing JSUniqueRef,
        _ optional: consuming JSUniqueRef?
    ) async throws(JSException) -> Int
    @JSFunction static func liveReferenceCount() throws(JSException) -> Int
    @JSFunction static func runJSUniqueRefExportTests() throws(JSException)
}

@JS func readJSUniqueRef(_ ref: borrowing JSUniqueRef) throws(JSException) -> Int {
    try JSUniqueRefSupportImports.readValue(ref)
}

@JS func dropJSUniqueRef(_ ref: consuming JSUniqueRef) {}

@JS func roundTripJSUniqueRef(_ ref: consuming JSUniqueRef) -> JSUniqueRef { ref }

@JS func roundTripOptionalJSUniqueRef(_ ref: consuming JSUniqueRef?) -> JSUniqueRef? { ref }

@JS func throwOrRoundTripJSUniqueRef(
    _ ref: consuming JSUniqueRef,
    shouldThrow: Bool
) throws(JSException) -> JSUniqueRef {
    if shouldThrow {
        throw JSException(JSError(message: "TestError").jsValue)
    }
    return ref
}

@JS class JSUniqueRefOwner {
    private var ref: JSUniqueRef?

    @JS init(_ ref: consuming JSUniqueRef) {
        self.ref = consume ref
    }

    @JS func replace(with ref: consuming JSUniqueRef?) -> JSUniqueRef? {
        let old = self.ref.take()
        self.ref = ref
        return old
    }
}

@Suite struct JSUniqueRefSupportTests {
    private typealias Imports = JSUniqueRefSupportImports

    /// Checks that `body` releases every reference it takes.
    private func expectBalancedReferences(_ body: () throws(JSException) -> Void) throws {
        let before = try Imports.liveReferenceCount()
        try body()
        #expect(try Imports.liveReferenceCount() == before)
    }

    @Test func borrowingAndConsumingParameters() throws {
        try expectBalancedReferences { () throws(JSException) in
            let ref = try Imports.makeObject(42)
            #expect(try Imports.readValue(ref) == 42)
            #expect(try Imports.readValue(ref) == 42)
            #expect(try Imports.consumeValue(ref) == 42)
        }
    }

    @Test func optionals() throws {
        try expectBalancedReferences { () throws(JSException) in
            let ref: JSUniqueRef? = try Imports.makeObject(7)
            switch try Imports.roundTripOptional(ref) {
            case .some(let returned):
                #expect(try Imports.consumeValue(returned) == 7)
            case .none:
                Issue.record("Expected a reference")
            }
            if try Imports.roundTripOptional(nil) != nil {
                Issue.record("Expected nil")
            }
        }
    }

    @Test func throwingImport() throws {
        try expectBalancedReferences { () throws(JSException) in
            let ref = try Imports.makeObject(1)
            do throws(JSException) {
                _ = try Imports.throwInsteadOfReturning(ref)
                Issue.record("Expected an exception")
            } catch {
                #expect(error.thrownValue.object?.message.string == "TestError")
            }
            #expect(try Imports.readValue(ref) == 1)
        }
    }

    @Test func classMembers() throws {
        try expectBalancedReferences { () throws(JSException) in
            let holder = try JSUniqueRefHolder(Imports.makeObject(1))
            let first = try holder.exchange(Imports.makeObject(2))
            #expect(try Imports.consumeValue(first) == 1)
            try holder.setRef(Imports.makeObject(3))
            #expect(try holder.ref.value.number == 3)
        }
    }

    @Test func asyncImportParameters() async throws {
        let ref = try Imports.makeObject(1)
        #expect(try await Imports.readValuesAsync(ref, Imports.makeObject(2)) == 3)
        #expect(try await Imports.readValuesAsync(ref, nil) == 1)
        #expect(try Imports.readValue(ref) == 1)
    }

    @Test func exports() throws {
        try Imports.runJSUniqueRefExportTests()
    }
}
