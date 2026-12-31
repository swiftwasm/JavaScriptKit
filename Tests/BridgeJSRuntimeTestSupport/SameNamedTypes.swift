import JavaScriptKit

@JS("SupportMarker") public struct Marker {
    public var label: String
}

@JS(namespace: "SupportSameName") public enum Figure {
    case text(String)
    case empty
}

@JS(namespace: "SupportSameName") public final class Counter {
    private var label: String

    @JS public init(label: String) {
        self.label = label
    }

    @JS public func next() -> String {
        label += "+"
        return label
    }
}

@JS(namespace: "SupportSameName") public func copyMarker(_ marker: JSObject) -> JSObject {
    Marker(unsafelyCopying: marker).toJSObject()
}

@JS(namespace: "SupportSameName") public func roundTripFigure(_ figure: Figure) -> Figure { figure }
