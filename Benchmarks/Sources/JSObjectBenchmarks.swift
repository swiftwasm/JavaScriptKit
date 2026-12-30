import JavaScriptKit

func runJSObjectBenchmarks() {
    let suite = Benchmark("JSObject")
    let holder = JSObject()
    holder.child = JSObject().jsValue
    suite.testSuite("create and drop") {
        for _ in 0..<100_000 {
            _ = JSObject()
        }
    }
    suite.testSuite("read object property and drop") {
        for _ in 0..<100_000 {
            _ = holder.child.object
        }
    }
    let kept = holder.child.object!
    suite.testSuite("read object property Swift also holds and drop") {
        _ = kept
        for _ in 0..<100_000 {
            _ = holder.child.object
        }
    }
    let other = holder.child.object!
    suite.testSuite("compare two JSObjects") {
        for _ in 0..<100_000 {
            _ = kept == other
        }
    }
}

func runCoreBenchmarks() {
    let suite = Benchmark("Core")
    let date = JSDate(millisecondsSinceEpoch: 0)
    let array = [1, 2, 3].jsValue.array!
    let wrappedError = JSError(message: "message")
    let typed = JSUint32Array(length: 10)
    let promise = JSPromise.resolve(JSValue.number(42))
    let max = JSObject.global.Math.max.object!
    let throwingMax = JSThrowingFunction(max)
    let holder = JSObject()
    let symbol = JSSymbol("key")
    holder[symbol] = .number(7)
    suite.testSuite("Date getter") {
        var total = 0
        for _ in 0..<100_000 { total += date.utcFullYear }
        precondition(total == 197_000_000)
    }
    suite.testSuite("Date setter") {
        for i in 0..<100_000 { date.utcSeconds = i % 60 }
    }
    suite.testSuite("Array length") {
        var total = 0
        for _ in 0..<100_000 { total += array.length }
        precondition(total == 300_000)
    }
    suite.testSuite("Typed array byte length") {
        var total = 0
        for _ in 0..<100_000 { total += typed.lengthInBytes }
        precondition(total == 4_000_000)
    }
    suite.testSuite("Date string") {
        for _ in 0..<100_000 { precondition(date.toISOString().hasPrefix("1970-")) }
    }
    suite.testSuite("Error message") {
        for _ in 0..<100_000 { precondition(wrappedError.message == "message") }
    }
    suite.testSuite("Symbol key") {
        for _ in 0..<100_000 { precondition(holder[symbol].number == 7) }
    }
    suite.testSuite("BigInt round trip") {
        let value = JSBigInt(_slowBridge: Int64(42))
        for _ in 0..<100_000 {
            holder.value = value.jsValue
            precondition(holder.value.bigInt == value)
        }
    }
    suite.testSuite("One-shot create and call") {
        for _ in 0..<10_000 {
            let callback = JSOneshotClosure { _ in .number(42) }
            precondition(callback().number == 42)
        }
    }
    suite.testSuite("Promise then registration") {
        for _ in 0..<1_000 { promise.then(success: { $0 }) }
    }
    suite.testSuite("Callback") {
        let callback = JSClosure { _ in .number(42) }
        #if JAVASCRIPTKIT_WITHOUT_WEAKREFS
        defer { callback.release() }
        #endif
        for _ in 0..<100_000 { precondition(callback().number == 42) }
    }
    for n in [0, 1, 3, 12] {
        let args = (0..<n).map { JSValue.number(Double($0)) }
        suite.testSuite("Call \(n)") {
            for _ in 0..<100_000 { precondition(max(arguments: args).number != nil) }
        }
        suite.testSuite("Throwing call \(n)") {
            for _ in 0..<100_000 { precondition((try! throwingMax(arguments: args)).number != nil) }
        }
    }
}
