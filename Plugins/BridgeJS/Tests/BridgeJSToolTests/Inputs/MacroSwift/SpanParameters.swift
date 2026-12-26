typealias Samples = MutableSpan<Float>

@JSFunction func checksum(_ bytes: Span<UInt8>) throws(JSException) -> Double
@JSFunction func fillSamples(_ samples: consuming Samples) throws(JSException)
@JSFunction func scale(
    _ source: borrowing Swift.Span<Int16>,
    _ sourceCount: Int,
    label: String,
    into destination: consuming Swift.MutableSpan<Double>
) throws(JSException) -> Double

@JSClass struct ByteSink {
    @JSFunction init(_ header: Span<UInt8>) throws(JSException)
    @JSFunction func write(_ bytes: Span<UInt8>) throws(JSException)
}
