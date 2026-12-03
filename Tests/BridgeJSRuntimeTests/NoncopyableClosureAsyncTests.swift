import JavaScriptKit
import JavaScriptEventLoop
import Testing

@JSClass struct NoncopyableClosureAsyncImports {
    @JSFunction static func callBorrowing(
        _ body: JSTypedClosure<(borrowing JSUniqueRef) -> Int>,
        _ value: Int
    ) throws(JSException) -> Int
    @JSFunction static func callConsuming(
        _ body: JSTypedClosure<(consuming NoncopyableNode?) -> NoncopyableNode?>,
        _ value: Int
    ) throws(JSException) -> Int
    @JSFunction static func makeBorrowingCallback() throws(JSException) -> (borrowing NoncopyableNode) -> JSUniqueRef
    @JSFunction static func makeConsumingCallback() throws(JSException) -> (consuming JSUniqueRef?) -> JSUniqueRef?
    @JSFunction static func callAsyncClosure(
        _ body: JSTypedClosure<(consuming JSUniqueRef) async -> JSUniqueRef>,
        _ value: Int
    ) async throws(JSException) -> Int

    @JSFunction static func makeObjectAsync(_ value: Int) async throws(JSException) -> JSUniqueRef
    @JSFunction static func roundTripNodeAsync(
        _ node: borrowing NoncopyableNode?
    ) async throws(JSException) -> NoncopyableNode?
    @JSFunction static func rejectAsync() async throws(JSException) -> JSUniqueRef

    @JSFunction static func runExportTests() async throws(JSException)
}

@JS func callNoncopyableCallback(
    _ body: (borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef,
    _ ref: consuming JSUniqueRef
) throws(JSException) -> JSUniqueRef {
    try body(ref)
}

@JS func callNoncopyableAsyncCallback(
    _ body: @escaping (consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef,
    _ ref: consuming JSUniqueRef
) async throws(JSException) -> JSUniqueRef {
    try await body(ref)
}

@JS func roundTripJSUniqueRefAsync(_ ref: consuming JSUniqueRef) async -> JSUniqueRef {
    await Task.yield()
    return ref
}

@JS func roundTripOptionalNodeAsync(
    _ node: consuming NoncopyableNode?
) async throws(JSException) -> NoncopyableNode? {
    await Task.yield()
    return node
}

@JS func readNoncopyableNodesAsync(
    _ first: borrowing NoncopyableNode,
    _ second: consuming NoncopyableNode
) async throws(JSException) -> Int {
    await Task.yield()
    return try first.value * 10 + second.value
}

@JS func dropAndThrowAsync(_ ref: consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef {
    await Task.yield()
    throw JSException(JSError(message: "TestError").jsValue)
}

@Suite(.serialized) struct NoncopyableClosureAsyncTests {
    private typealias Imports = NoncopyableClosureAsyncImports

    /// Checks that `body` releases every reference it takes.
    private func expectBalancedReferences(_ body: () throws(JSException) -> Void) throws {
        let before = try JSUniqueRefSupportImports.liveReferenceCount()
        try body()
        #expect(try JSUniqueRefSupportImports.liveReferenceCount() == before)
    }

    @Test func borrowingClosureParameter() throws {
        try expectBalancedReferences { () throws(JSException) in
            let closure = JSTypedClosure<(borrowing JSUniqueRef) -> Int> { ref in
                (try? JSUniqueRefSupportImports.readValue(ref)) ?? -1
            }
            defer { closure.release() }
            #expect(try Imports.callBorrowing(closure, 1) == 1)
            #expect(try Imports.callBorrowing(closure, 2) == 2)
        }
    }

    @Test func consumingClosureParameter() throws {
        final class Storage {
            var node: NoncopyableNode?
        }
        try expectBalancedReferences { () throws(JSException) in
            let storage = Storage()
            // Returns the node given by the previous call.
            let closure = JSTypedClosure<(consuming NoncopyableNode?) -> NoncopyableNode?> { node in
                let previous = storage.node.take()
                storage.node = node
                return previous
            }
            defer { closure.release() }
            #expect(try Imports.callConsuming(closure, 1) == -1)
            #expect(try Imports.callConsuming(closure, 2) == 1)
            #expect(try Imports.callConsuming(closure, -1) == 2)
            #expect(try Imports.callConsuming(closure, -1) == -1)
        }
    }

    @Test func returnedCallbacks() throws {
        try expectBalancedReferences { () throws(JSException) in
            let borrowing = try Imports.makeBorrowingCallback()
            let node = try NoncopyableNode(3)
            #expect(try JSUniqueRefSupportImports.readValue(borrowing(node)) == 4)
            #expect(try JSUniqueRefSupportImports.readValue(borrowing(node)) == 4)

            let consuming = try Imports.makeConsumingCallback()
            switch consuming(try JSUniqueRefSupportImports.makeObject(5)) {
            case .some(let ref): #expect(try JSUniqueRefSupportImports.readValue(ref) == 5)
            case .none: Issue.record("Expected a reference")
            }
            if consuming(nil) != nil {
                Issue.record("Expected nil")
            }
        }
    }

    @Test func asyncImports() async throws {
        let ref = try await Imports.makeObjectAsync(1)
        #expect(try JSUniqueRefSupportImports.readValue(ref) == 1)

        switch try await Imports.roundTripNodeAsync(NoncopyableNode(2)) {
        case .some(let node): #expect(try node.value == 2)
        case .none: Issue.record("Expected a node")
        }
        if try await Imports.roundTripNodeAsync(nil) != nil {
            Issue.record("Expected nil")
        }

        do throws(JSException) {
            _ = try await Imports.rejectAsync()
            Issue.record("Expected an exception")
        } catch {
            #expect(error.thrownValue.object?.message.string == "TestError")
        }
    }

    @Test func asyncImportsReleaseReferences() async throws {
        func run() async throws(JSException) {
            _ = try await Imports.makeObjectAsync(1)
            _ = try await Imports.roundTripNodeAsync(NoncopyableNode(2))
            _ = try? await Imports.rejectAsync()
        }
        try await run()
        let before = try JSUniqueRefSupportImports.liveReferenceCount()
        for _ in 0..<20 {
            try await run()
        }
        // Other suites may run concurrently, so allow some slack below the 60 references taken above.
        #expect(try JSUniqueRefSupportImports.liveReferenceCount() < before + 20)
    }

    @Test func asyncClosure() async throws {
        let closure = JSTypedClosure<(consuming JSUniqueRef) async -> JSUniqueRef> { ref in
            await Task.yield()
            return ref
        }
        #expect(try await Imports.callAsyncClosure(closure, 6) == 6)
        closure.release()
    }

    @Test func exports() async throws {
        try await Imports.runExportTests()
    }
}
