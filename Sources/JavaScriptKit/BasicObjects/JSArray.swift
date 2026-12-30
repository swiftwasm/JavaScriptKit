/// A wrapper around [the JavaScript `Array`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/Array)
/// that exposes its properties in a type-safe and Swifty way.
@JSClass(jsName: "Array", from: .global)
public struct JSArray: JSBridgedClass {
    @JSFunction(jsName: "isArray") static func _isArray(_ value: JSObject) throws(JSException) -> Bool
    @JSFunction(jsName: "hasOwnProperty") func _hasOwnProperty(_ index: Int) throws(JSException) -> Bool
    @JSFunction(jsName: "filter") func _filter(_ callback: JSObject) throws(JSException) -> JSObject
    @JSGetter(jsName: "length") var _length: Double
}

extension JSArray {
    public static var constructor: JSObject? { try! arrayConstructor }

    static func isArray(_ object: JSObject) -> Bool {
        try! _isArray(object)
    }

    public init?(from value: JSValue) {
        guard let object = value.object else { return nil }
        self.init(object)
    }

    /// Construct a `JSArray` from Array `JSObject`.
    /// Return `nil` if the object is not an Array.
    ///
    /// - Parameter jsObject: A `JSObject` expected to be a JavaScript Array
    public init?(_ jsObject: JSObject) {
        guard Self.isArray(jsObject) else { return nil }
        self.init(unsafelyWrapping: jsObject)
    }
}

extension JSArray: RandomAccessCollection {
    public typealias Element = JSValue

    public func makeIterator() -> Iterator {
        Iterator(self)
    }

    /// Iterator type for `JSArray`, conforming to `IteratorProtocol` from the standard library, which allows
    /// easy iteration over elements of `JSArray` instances.
    public class Iterator: IteratorProtocol {
        private let array: JSArray
        private var index = 0
        init(_ array: JSArray) {
            self.array = array
        }

        public func next() -> Element? {
            let currentIndex = index
            guard currentIndex < array.length else {
                return nil
            }
            index += 1
            guard try! array._hasOwnProperty(currentIndex) else {
                return next()
            }
            let value = array[currentIndex]
            return value
        }
    }

    public subscript(position: Int) -> JSValue {
        jsObject[position]
    }

    public var startIndex: Int { 0 }

    public var endIndex: Int { length }

    /// The number of elements in that array including empty hole.
    /// Note that `length` respects JavaScript's `Array.prototype.length`
    ///
    /// e.g.
    /// ```javascript
    /// const array = [1, , 3];
    /// ```
    /// ```swift
    /// let array: JSArray = ...
    /// array.length // 3
    /// array.count  // 2
    /// ```
    public var length: Int {
        Int(try! _length)
    }

    /// The number of elements in that array **not** including empty hole.
    /// Note that `count` syncs with the number that `Iterator` can iterate.
    /// See also: `JSArray.length`
    public var count: Int {
        JSArray(unsafelyWrapping: try! _filter(alwaysTrue.wrappedValue)).length
    }
}

private let alwaysTrue = LazyThreadLocal(initialize: { JSClosure { _ in .boolean(true) } })

extension JSValue {
    public var array: JSArray? {
        object.flatMap(JSArray.init)
    }
}
