import Testing
@_spi(BridgeJS) import JavaScriptKit
#if _runtime(_multithreaded)
import JavaScriptEventLoop
#endif

@JS struct GenericRTPoint {
    var x: Int
    var y: Int
}

@JS enum GenericRTNamespace {
    @JS struct Metadata {
        var label: String
        var count: Int
    }
}

@JS enum GenericRTColor {
    case red
    case green
    case blue
}

@JS enum GenericRTMode: String {
    case light
    case dark
}

@JS enum GenericRTLevel: Int {
    case low = 1
    case high = 9
}

@JS enum GenericRTOutcome {
    case ok(code: Int)
    case fail(message: String)
}

@JS final class ImportGenericBox {
    @JS var value: Int
    @JS init(value: Int) {
        self.value = value
    }
    @JS func get() -> Int {
        value
    }
}

@JSFunction func jsGenericRoundTrip<T: BridgedSwiftGenericBridgeable>(_ value: T) throws(JSException) -> T
@JSFunction func jsGenericRoundTripClass<T: BridgedSwiftGenericBridgeable>(_ value: T) throws(JSException) -> T
@JSFunction func jsGenericParsePoint<T: BridgedSwiftGenericBridgeable>(_ json: String) throws(JSException) -> T
@JSFunction func jsImportPickFirst<T: BridgedSwiftGenericBridgeable>(_ a: T, _ b: T) throws(JSException) -> T
@JSFunction func jsImportMakeInt<T: BridgedSwiftGenericBridgeable>() throws(JSException) -> T
@JSFunction func jsImportCombineSecond<T: BridgedSwiftGenericBridgeable, U: BridgedSwiftGenericBridgeable>(
    _ a: T,
    _ b: U
) throws(JSException) -> U
@JSFunction func jsGenericArrayRoundTrip<T: BridgedSwiftGenericBridgeable>(_ values: [T]) throws(JSException) -> [T]
@JSFunction func jsGenericOptionalRoundTrip<T: BridgedSwiftGenericBridgeable>(_ value: T?) throws(JSException) -> T?
@JSFunction func jsGenericDictRoundTrip<T: BridgedSwiftGenericBridgeable>(
    _ values: [String: T]
) throws(JSException) -> [String: T]
@JSFunction func jsGenericAfterOptionalArray<T: BridgedSwiftGenericBridgeable>(
    _ values: [Int]?,
    _ value: T
) throws(JSException) -> String

@JSClass struct ImportGenericConsumer {
    @JSFunction init() throws(JSException)
    @JSFunction func identity<T: BridgedSwiftGenericBridgeable>(_ value: T) throws(JSException) -> T
    @JSFunction static func box<T: BridgedSwiftGenericBridgeable>(_ value: T) throws(JSException) -> T
}

@JSFunction func jsGenericThrowOrRoundTrip<T: BridgedSwiftGenericBridgeable>(
    _ shouldThrow: Bool,
    _ value: T
) throws(JSException) -> T

@JSClass struct ImportGenericBoxed {
    @JSFunction init<T: BridgedSwiftGenericBridgeable>(_ value: T) throws(JSException)
    @JSFunction func unwrap<T: BridgedSwiftGenericBridgeable>() throws(JSException) -> T
}

@JS protocol GenericRTPosition: BridgedSwiftGenericBridgeable {
    var x: Int { get }
    func sum() -> Int
}

@JS protocol GenericRTNode: GenericRTPosition {
    var y: Int { get }
}

extension GenericRTPoint: GenericRTNode {
    @JS func sum() -> Int { x + y }
}

@JSFunction func jsGenericNodeRoundTrip<T: GenericRTNode>(_ value: T) throws(JSException) -> T
@JSFunction func jsGenericMakeNode<T: BridgedSwiftGenericBridgeable & GenericRTPosition & GenericRTNode>()
    throws(JSException) -> T

@Suite struct ImportGenericAPITests {
    @Test func constrainedProtocolRoundTrip() throws {
        let point = try jsGenericNodeRoundTrip(GenericRTPoint(x: 1, y: 2))
        #expect(point.sum() == 3)
        let node: AnyGenericRTNode = try jsGenericMakeNode()
        #expect(node.x == 3)
        #expect(node.y == 4)
        #expect(node.sum() == 7)
        #expect(try jsGenericNodeRoundTrip(node).jsObject == node.jsObject)
    }

    @Test func genericRoundTripScalars() throws {
        #expect(try jsGenericRoundTrip(42) == 42)
        #expect(try jsGenericRoundTrip(-7) == -7)
        #expect(try jsGenericRoundTrip(3.5) == 3.5)
        #expect(try jsGenericRoundTrip(Float(1.25)) == Float(1.25))
        #expect(try jsGenericRoundTrip(true) == true)
        #expect(try jsGenericRoundTrip(false) == false)
        #expect(try jsGenericRoundTrip("hello") == "hello")
        #expect(try jsGenericRoundTrip("") == "")
    }

    @Test func genericRoundTripNumerics() throws {
        #expect(try jsGenericRoundTrip(Int8(-5)) == Int8(-5))
        #expect(try jsGenericRoundTrip(Int8.min) == Int8.min)
        #expect(try jsGenericRoundTrip(Int8.max) == Int8.max)
        #expect(try jsGenericRoundTrip(UInt8(200)) == UInt8(200))
        #expect(try jsGenericRoundTrip(UInt8.max) == UInt8.max)
        #expect(try jsGenericRoundTrip(Int16(-1000)) == Int16(-1000))
        #expect(try jsGenericRoundTrip(UInt16(60000)) == UInt16(60000))
        #expect(try jsGenericRoundTrip(Int32(-123456)) == Int32(-123456))
        #expect(try jsGenericRoundTrip(UInt32(3_000_000_000)) == UInt32(3_000_000_000))
        #expect(try jsGenericRoundTrip(UInt32.max) == UInt32.max)
        #expect(try jsGenericRoundTrip(UInt(42)) == UInt(42))
        #expect(try jsGenericRoundTrip(UInt(4_000_000_000)) == UInt(4_000_000_000))
        #expect(try jsGenericRoundTrip(Int64(-9_000_000_000)) == Int64(-9_000_000_000))
        #expect(try jsGenericRoundTrip(Int64.min) == Int64.min)
        #expect(try jsGenericRoundTrip(Int64.max) == Int64.max)
        #expect(try jsGenericRoundTrip(UInt64(18_000_000_000_000_000_000)) == UInt64(18_000_000_000_000_000_000))
        #expect(try jsGenericRoundTrip(UInt64.max) == UInt64.max)
    }

    @Test func genericRoundTripJSValue() throws {
        let number = try jsGenericRoundTrip(JSValue.number(3.5))
        #expect(number.number == 3.5)
        let string = try jsGenericRoundTrip(JSValue.string("hi"))
        #expect(string.string == "hi")
        let boolean = try jsGenericRoundTrip(JSValue.boolean(true))
        #expect(boolean.boolean == true)
        #expect(try jsGenericRoundTrip(JSValue.null).isNull)
        #expect(try jsGenericRoundTrip(JSValue.undefined).isUndefined)
        let object = JSObject.global.Object.function!.new()
        object.tag = 7
        let roundTripped = try jsGenericRoundTrip(JSValue.object(object))
        #expect(roundTripped.object?.tag.number == 7)
    }

    @Test func genericWrappedRoundTrip() throws {
        #expect(try jsGenericArrayRoundTrip([1, 2, 3]) == [1, 2, 3])
        #expect(try jsGenericArrayRoundTrip(["a", "b"]) == ["a", "b"])
        #expect(try jsGenericArrayRoundTrip([Int]()) == [])
        #expect(try jsGenericOptionalRoundTrip(Optional<Int>.some(7)) == 7)
        #expect(try jsGenericOptionalRoundTrip(Optional<Int>.none) == nil)
        #expect(try jsGenericOptionalRoundTrip(Optional<String>.some("hi")) == "hi")
        let outcome = try jsGenericOptionalRoundTrip(Optional<GenericRTOutcome>.some(.ok(code: 5)))
        guard case .some(.ok(let code)) = outcome else {
            Issue.record("expected .ok")
            return
        }
        #expect(code == 5)
        #expect(try jsGenericOptionalRoundTrip(Optional<GenericRTOutcome>.none) == nil)
        #expect(try jsGenericDictRoundTrip(["x": 1, "y": 2]) == ["x": 1, "y": 2])
        #expect(try jsGenericDictRoundTrip([String: String]()) == [:])
    }

    @Test func genericRoundTripReferences() throws {
        let object = JSObject()
        object.tag = 7
        #expect(try jsGenericRoundTrip(object) == object)
        #expect(try jsGenericRoundTrip(object).tag.number == 7)
        let consumer = try ImportGenericConsumer()
        #expect(try jsGenericRoundTrip(consumer) == consumer)
        #expect(try jsGenericRoundTrip(consumer).identity(1) == 1)
        #expect(try jsGenericRoundTrip(JSSymbol.iterator) == JSSymbol.iterator)
        #expect(try jsGenericRoundTrip(JSTypedArray<UInt8>([1, 2])).lengthInBytes == 2)
        #expect(try jsGenericArrayRoundTrip([object, JSObject()]).first == object)
        #expect(try jsGenericOptionalRoundTrip(consumer) == consumer)
    }

    @Test func genericRoundTripContainers() throws {
        #expect(try jsGenericRoundTrip([1, 2, 3]) == [1, 2, 3])
        #expect(try jsGenericRoundTrip([[1.5], [], [2, 3]]) == [[1.5], [], [2, 3]])
        #expect(try jsGenericRoundTrip(["a": ["b", nil]]) == ["a": ["b", nil]])
        #expect(try jsGenericRoundTrip([GenericRTColor.red, .blue]) == [.red, .blue])
        #expect(try jsGenericRoundTrip(Int?.none) == nil)
        #expect(try jsGenericRoundTrip(Int?.some(1)) == 1)
        #expect(try jsGenericArrayRoundTrip([[1], [2, 3]]) == [[1], [2, 3]])
        #expect(try jsGenericDictRoundTrip(["k": [GenericRTPoint(x: 1, y: 2)]])["k"]?.first?.y == 2)
        let values: [JSValue] = [1, "a", .null, .undefined, .boolean(true)]
        #expect(try jsGenericRoundTrip(values) == values)
        #expect(try jsGenericRoundTrip([values, []]) == [values, []])
        let objects = [JSObject(), JSObject()]
        #expect(try jsGenericRoundTrip(["objects": objects]) == ["objects": objects])
        guard case .undefined = try jsGenericRoundTrip(JSUndefinedOr<Int>.undefined),
            case .value(5) = try jsGenericRoundTrip(JSUndefinedOr<Int>.value(5))
        else {
            Issue.record("expected undefined and 5")
            return
        }
    }

    @Test func containerTypeHandles() {
        #expect([Int].bridgeJSTypeHandle === [Int].bridgeJSTypeHandle)
        #expect([[Int]].bridgeJSTypeHandle === [[Int]].bridgeJSTypeHandle)
        let type = ObjectIdentifier([String: [Int]?].bridgeJSTypeHandle.type)
        #expect(type == ObjectIdentifier([String: [Int]?].self))
        let typeIDs = [
            Int.bridgeJSTypeID, [Int].bridgeJSTypeID, Int?.bridgeJSTypeID, JSUndefinedOr<Int>.bridgeJSTypeID,
            [String: Int].bridgeJSTypeID, [[Int]].bridgeJSTypeID, [Int?].bridgeJSTypeID, [Int]?.bridgeJSTypeID,
            [Int8].bridgeJSTypeID, [GenericRTPoint].bridgeJSTypeID,
        ]
        #expect(Set(typeIDs).count == typeIDs.count)
    }

    #if _runtime(_multithreaded)
    @Test func containerTypeHandlesAreSharedByThreads() async throws {
        let executor = try await WebWorkerTaskExecutor(numberOfThreads: 4)
        defer { executor.terminate() }
        // No other test uses these types, so the threads race to make their handles.
        let typeIDs = await withTaskGroup(of: [Int32].self) { group in
            for _ in 0..<32 {
                group.addTask(executorPreference: executor) {
                    [[[[Int16]]].bridgeJSTypeID, [[String: Int16?]].bridgeJSTypeID, [[GenericRTLevel?]].bridgeJSTypeID]
                }
            }
            return await group.reduce(into: Set()) { $0.insert($1) }
        }
        #expect(typeIDs.count == 1)
    }
    #endif

    @Test func genericContainersHaveJavaScriptShape() throws {
        #expect(try jsGenericAfterOptionalArray(nil, [[1, nil], nil]) == "null|[[1,null],null]")
        #expect(
            try jsGenericAfterOptionalArray([1], ["p": [GenericRTPoint(x: 3, y: 4)]]) == #"[1]|{"p":[{"x":3,"y":4}]}"#
        )
        let parsed: [String: [Int]?] = try jsGenericParsePoint(#"{"a": [1, 2], "b": null}"#)
        #expect(parsed == ["a": [1, 2], "b": nil])
        #expect(try jsImportCombineSecond([1], ["a": true]) == ["a": true])
    }

    @Test func genericRoundTripEnums() throws {
        #expect(try jsGenericRoundTrip(GenericRTColor.red) == .red)
        #expect(try jsGenericRoundTrip(GenericRTColor.blue) == .blue)
        #expect(try jsGenericRoundTrip(GenericRTMode.dark) == .dark)
        #expect(try jsGenericRoundTrip(GenericRTMode.light).rawValue == "light")
        #expect(try jsGenericRoundTrip(GenericRTLevel.high) == .high)
        let outcome = try jsGenericRoundTrip(GenericRTOutcome.ok(code: 42))
        guard case .ok(let code) = outcome else {
            Issue.record("expected .ok")
            return
        }
        #expect(code == 42)
        let failure = try jsGenericRoundTrip(GenericRTOutcome.fail(message: "boom"))
        guard case .fail(let message) = failure else {
            Issue.record("expected .fail")
            return
        }
        #expect(message == "boom")
    }

    @Test func genericRoundTripStruct() throws {
        let point = try jsGenericRoundTrip(GenericRTPoint(x: 1, y: 2))
        #expect(point.x == 1)
        #expect(point.y == 2)
    }

    @Test func genericRoundTripNestedStruct() throws {
        let metadata = try jsGenericRoundTrip(GenericRTNamespace.Metadata(label: "alpha", count: 7))
        #expect(metadata.label == "alpha")
        #expect(metadata.count == 7)
    }

    @Test func genericParse() throws {
        let point: GenericRTPoint = try jsGenericParsePoint("{\"x\": 10, \"y\": 20}")
        #expect(point.x == 10)
        #expect(point.y == 20)
        let n: Int = try jsGenericParsePoint("42")
        #expect(n == 42)
        let string: String = try jsGenericParsePoint("\"hi\"")
        #expect(string == "hi")
    }

    @Test func genericPickFirstMultiUse() throws {
        #expect(try jsImportPickFirst(10, 20) as Int == 10)
        #expect(try jsImportPickFirst("a", "b") as String == "a")
        let firstPoint = try jsImportPickFirst(GenericRTPoint(x: 1, y: 2), GenericRTPoint(x: 3, y: 4))
        #expect(firstPoint.x == 1)
        #expect(firstPoint.y == 2)
    }

    @Test func genericMakeReturnOnly() throws {
        let made: Int = try jsImportMakeInt()
        #expect(made == 123)
    }

    @Test func genericCombineSecondMultiParameter() throws {
        #expect(try jsImportCombineSecond(7, "hello") as String == "hello")
        #expect(try jsImportCombineSecond("x", 9) as Int == 9)
        let point = try jsImportCombineSecond(42, GenericRTPoint(x: 5, y: 6))
        #expect(point.x == 5)
        #expect(point.y == 6)
    }

    @Test func genericRoundTripHeapObjectClass() throws {
        let box = ImportGenericBox(value: 314)
        #expect(box.get() == 314)
        let sameBox = try jsGenericRoundTripClass(box)
        #expect(sameBox.get() == 314)
        sameBox.value = 271
        #expect(box.get() == 271)
    }

    @Test func genericMixedConsecutiveCalls() throws {
        #expect(try jsGenericRoundTrip(1) == 1)
        #expect(try jsGenericRoundTrip("two") == "two")
        #expect(try jsGenericRoundTrip(3.0) == 3.0)
        let p = try jsGenericRoundTrip(GenericRTPoint(x: 4, y: 5))
        #expect(p.x == 4)
        #expect(p.y == 5)
    }

    @Test func importGenericInstanceMethod() throws {
        let consumer = try ImportGenericConsumer()
        #expect(try consumer.identity(42) == 42)
        #expect(try consumer.identity(-7) == -7)
        #expect(try consumer.identity("hi") == "hi")
        #expect(try consumer.identity(true) == true)
        #expect(try consumer.identity(false) == false)
        let point = try consumer.identity(GenericRTPoint(x: 3, y: 4))
        #expect(point.x == 3)
        #expect(point.y == 4)
    }

    /// A generic parameter shares the stacks with any other stack-lowered
    /// parameter, so both have to arrive in declaration order.
    @Test func genericAlongsideOptionalArray() throws {
        #expect(try jsGenericAfterOptionalArray([1, 2], 42) == "[1,2]|42")
        #expect(try jsGenericAfterOptionalArray([1, 2], GenericRTPoint(x: 3, y: 4)) == #"[1,2]|{"x":3,"y":4}"#)
        #expect(try jsGenericAfterOptionalArray(nil, "x") == #"null|"x""#)
    }

    @Test func genericImportPropagatesJSException() throws {
        #expect(try jsGenericThrowOrRoundTrip(false, 42) == 42)
        #expect(try jsGenericThrowOrRoundTrip(false, GenericRTPoint(x: 1, y: 2)).x == 1)
        do {
            let _: Int = try jsGenericThrowOrRoundTrip(true, 0)
            Issue.record("Expected exception")
        } catch {
            #expect(error.description.contains("TestError"))
        }
        // A throwing generic call must not strand its argument on the shared
        // stack: the next call has to read its own value back.
        #expect(try jsGenericThrowOrRoundTrip(false, GenericRTPoint(x: 7, y: 8)).y == 8)
    }

    @Test func importGenericConstructor() throws {
        let boxedInt = try ImportGenericBoxed(42)
        #expect(try boxedInt.unwrap() == 42)
        let boxedText = try ImportGenericBoxed("boxed")
        #expect(try boxedText.unwrap() == "boxed")
        let boxedPoint = try ImportGenericBoxed(GenericRTPoint(x: 1, y: 2))
        let point: GenericRTPoint = try boxedPoint.unwrap()
        #expect(point.x == 1)
        #expect(point.y == 2)
    }

    @Test func importGenericStaticMethod() throws {
        #expect(try ImportGenericConsumer.box(7) == 7)
        #expect(try ImportGenericConsumer.box("s") == "s")
        #expect(try ImportGenericConsumer.box(true) == true)
        let color = try ImportGenericConsumer.box(GenericRTColor.green)
        #expect(color == .green)
    }
}

@JS protocol RefineIdentified {
    var id: String { get }
    var score: Int { get set }
}

@JS protocol RefineNamed {
    var name: String { get }
    func label() -> String
}

@JS protocol RefineEntity: RefineIdentified, RefineNamed {
    var id: String { get }
    func label() -> String
}

@JS func describeRefinedEntity(_ entity: RefineEntity) -> String {
    var identified: any RefineIdentified = entity
    identified.score = entity.score + 1
    return "\(entity.id):\(entity.name):\(entity.label()):\(identified.score)"
}

@JS protocol RefineTagged: RefineEntity {}

@JS func describeTaggedEntity(_ entity: RefineTagged) -> String {
    "\(entity.id)/\(entity.name)/\(entity.score)"
}
