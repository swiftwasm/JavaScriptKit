@JSClass struct ClosureNode: ~Copyable {
    @JSFunction func load() async throws(JSException) -> ClosureNode
}

@JSFunction func importAsync() async throws(JSException) -> JSUniqueRef
@JSFunction func importOptionalAsync() async throws(JSException) -> ClosureNode?
@JSFunction func importBorrowingClosure(_ body: JSTypedClosure<(borrowing JSUniqueRef) -> Void>) throws(JSException)
@JSFunction func importConsumingClosure(
    _ body: JSTypedClosure<(consuming JSUniqueRef, borrowing ClosureNode?) -> ClosureNode?>
) throws(JSException)
@JSFunction func importEscapingClosure(_ body: @escaping (consuming ClosureNode) -> Void) throws(JSException)
@JSFunction func importReturnedClosure() throws(JSException) -> (borrowing ClosureNode) -> JSUniqueRef

@JS func exportAsync(_ ref: consuming JSUniqueRef, borrowed: borrowing ClosureNode) async -> JSUniqueRef { ref }
@JS func exportOptionalAsync(_ node: consuming ClosureNode?) async throws(JSException) -> ClosureNode? { node }
@JS func exportVoidAsync(_ ref: borrowing JSUniqueRef) async {}
@JS func exportClosure(_ body: (borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef) {}
@JS func exportAsyncClosure(
    _ body: @escaping (consuming JSUniqueRef) async throws(JSException) -> JSUniqueRef
) {}
