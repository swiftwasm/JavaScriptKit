@JSClass struct UniqueNode: ~Copyable {
    @JSGetter var name: String
    @JSSetter func setName(_ value: String) throws(JSException)
    @JSSetter func setParent(_ value: borrowing UniqueNode) throws(JSException)
    @JSFunction init(_ name: String) throws(JSException)
    @JSFunction static func named(_ name: String) throws(JSException) -> UniqueNode
    @JSFunction func append(_ child: borrowing UniqueNode) throws(JSException)
    @JSFunction func replace(
        _ old: consuming UniqueNode,
        with new: borrowing UniqueNode?
    ) throws(JSException) -> UniqueNode?
    @JSFunction func load() async throws(JSException) -> String
}

@JSFunction func importNode(_ node: borrowing UniqueNode) throws(JSException) -> UniqueNode

@JS func exportNode(_ node: consuming UniqueNode) -> UniqueNode { node }
@JS func exportOptionalNode(_ node: consuming UniqueNode?) -> UniqueNode? { node }
@JS func exportBorrowedNode(_ node: borrowing UniqueNode) {}
