@JSFunction func importBorrow(_ ref: borrowing JSUniqueRef) throws(JSException)
@JSFunction func importConsume(_ ref: consuming JSUniqueRef) throws(JSException)
@JSFunction func importReturn() throws(JSException) -> JSUniqueRef
@JSFunction func importOptional(
    _ ref: borrowing JSUniqueRef?,
    other: borrowing Optional<JSUniqueRef>
) throws(JSException) -> JSUniqueRef?
@JSFunction func importAsync(_ ref: borrowing JSUniqueRef, _ optional: borrowing JSUniqueRef?) async throws(JSException)

@JSClass struct UniqueRefHolder {
    @JSFunction init(_ ref: borrowing JSUniqueRef) throws(JSException)
    @JSSetter func setRef(_ value: borrowing JSUniqueRef) throws(JSException)
    @JSFunction func exchange(_ ref: borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef
}

typealias UniqueRefAlias = JSUniqueRef

@JS func exportBorrow(_ ref: borrowing JSUniqueRef) {}
@JS func exportRoundTrip(_ ref: consuming JSUniqueRef) -> JSUniqueRef { ref }
@JS func exportOptionalRoundTrip(_ ref: consuming JSUniqueRef?) -> JSUniqueRef? { ref }
@JS func exportThrows(_ ref: consuming UniqueRefAlias) throws(JSException) -> UniqueRefAlias { ref }

@JS class UniqueRefOwner {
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
