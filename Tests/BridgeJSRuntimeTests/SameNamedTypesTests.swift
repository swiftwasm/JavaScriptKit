import BridgeJSRuntimeTestSupport
import JavaScriptKit
import XCTest

// BridgeJSRuntimeTestSupport declares types with the same Swift names and different layouts.

@JS("RuntimeMarker") struct Marker {
    var x: Int
    var y: Int
}

@JS(namespace: "RuntimeSameName") enum Figure {
    case dot
    case line(Int)
}

@JS(namespace: "RuntimeSameName") final class Counter {
    private var count: Int

    @JS init(start: Int) {
        count = start
    }

    @JS func next() -> Int {
        count += 1
        return count
    }
}

@JS(namespace: "RuntimeSameName") func copyMarker(_ marker: JSObject) -> JSObject {
    Marker(unsafelyCopying: marker).toJSObject()
}

@JS(namespace: "RuntimeSameName") func roundTripFigure(_ figure: Figure) -> Figure { figure }

@JS(namespace: "RuntimeSameName") func measureMarker(_ marker: BridgeJSRuntimeTestSupport.Marker) -> Marker {
    Marker(x: marker.label.count, y: 0)
}

@JS(namespace: "RuntimeSameName") func startCounter(_ counter: BridgeJSRuntimeTestSupport.Counter) -> Counter {
    Counter(start: counter.next().count)
}

@_extern(wasm, module: "BridgeJSRuntimeTests", name: "runSameNamedTypesWork")
@_extern(c)
func runSameNamedTypesWork()

final class SameNamedTypesTests: XCTestCase {
    func testSameNamedTypesOfTwoModules() {
        runSameNamedTypesWork()
    }
}
