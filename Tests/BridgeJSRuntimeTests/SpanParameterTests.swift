import JavaScriptKit
import Testing

@JSClass struct SpanParameterImports {
    @JSFunction static func jsSumUInt8(_ values: Span<UInt8>) throws(JSException) -> Double
    @JSFunction static func jsSumFloat(_ values: Span<Float>) throws(JSException) -> Double
    @JSFunction static func jsIsViewOfWasmMemory(_ values: Span<UInt8>) throws(JSException) -> Bool
    @JSFunction static func jsScale(
        _ source: borrowing Span<Int16>,
        by factor: Double,
        label: String,
        into destination: consuming MutableSpan<Double>
    ) throws(JSException) -> String
    @JSFunction static func jsFillThenThrow(_ values: consuming MutableSpan<Int32>) throws(JSException)
}

@JSClass struct SpanHeaderStore {
    @JSFunction init(_ header: Span<UInt8>) throws(JSException)
    @JSFunction func readHeader(into bytes: consuming MutableSpan<UInt8>) throws(JSException)
}

@Suite struct SpanParameterTests {
    @Test func passSpan() throws {
        let bytes: [UInt8] = [1, 2, 250]
        #expect(try SpanParameterImports.jsSumUInt8(bytes.span) == 253)
        #expect(try SpanParameterImports.jsSumUInt8(bytes.span.extracting(1...)) == 252)
        #expect(try SpanParameterImports.jsIsViewOfWasmMemory(bytes.span))
        let floats: [Float] = [0.5, -2]
        #expect(try SpanParameterImports.jsSumFloat(floats.span) == -1.5)
    }

    @Test func passEmptySpan() throws {
        let bytes: [UInt8] = []
        #expect(try SpanParameterImports.jsSumUInt8(bytes.span) == 0)
        #expect(try SpanParameterImports.jsSumUInt8(Span()) == 0)
    }

    @Test func writeToMutableSpan() throws {
        let source: [Int16] = [1, -2, 3]
        var destination: [Double] = [0, 0, 0, 9]
        let label = try SpanParameterImports.jsScale(
            source.span,
            by: 0.5,
            label: "half",
            into: destination.mutableSpan
        )
        #expect(label == "half")
        #expect(destination == [0.5, -1, 1.5, 9])
    }

    @Test func keepWritesBeforeThrow() {
        var values: [Int32] = [0, 0]
        #expect(throws: JSException.self) {
            try SpanParameterImports.jsFillThenThrow(values.mutableSpan)
        }
        #expect(values == [-1, -1])
    }

    @Test func passToInitializerAndMethod() throws {
        let header: [UInt8] = [42, 43]
        let store = try SpanHeaderStore(header.span)
        var copy: [UInt8] = [0, 0]
        try store.readHeader(into: copy.mutableSpan)
        #expect(copy == header)
    }
}
