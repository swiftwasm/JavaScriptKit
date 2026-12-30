@JSClass struct MessageBuffer {}

@JSClass struct MessagePort {
    @JSFunction init(_ transform: JSTypedClosure<(MessageBuffer) async -> MessageBuffer>) throws(JSException)
    @JSFunction func onClose(_ body: JSTypedClosure<() async -> Void>) throws(JSException)
}

@JSFunction func importTransform() throws(JSException) -> (String) async -> String
