#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_checksum")
fileprivate func bjs_checksum_extern(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Float64
#else
fileprivate func bjs_checksum_extern(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_checksum(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Float64 {
    return bjs_checksum_extern(bytesSpanAddress, bytesSpanCount)
}

func _$checksum(_ bytes: Span<UInt8>) throws(JSException) -> Double {
    let ret0 = bytes.bridgeJSWithLoweredParameter { (bytesSpanAddress, bytesSpanCount) in
        let ret = bjs_checksum(bytesSpanAddress, bytesSpanCount)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_fillSamples")
fileprivate func bjs_fillSamples_extern(_ samplesSpanAddress: Int32, _ samplesSpanCount: Int32) -> Void
#else
fileprivate func bjs_fillSamples_extern(_ samplesSpanAddress: Int32, _ samplesSpanCount: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_fillSamples(_ samplesSpanAddress: Int32, _ samplesSpanCount: Int32) -> Void {
    return bjs_fillSamples_extern(samplesSpanAddress, samplesSpanCount)
}

func _$fillSamples(_ samples: consuming MutableSpan<Float>) throws(JSException) -> Void {
    samples.bridgeJSWithLoweredParameter { (samplesSpanAddress, samplesSpanCount) in
        bjs_fillSamples(samplesSpanAddress, samplesSpanCount)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_scale")
fileprivate func bjs_scale_extern(_ sourceSpanAddress: Int32, _ sourceSpanCount: Int32, _ sourceCount: Int32, _ labelWord0: Int32, _ labelWord1: Int32, _ labelWord2: Int32, _ destinationSpanAddress: Int32, _ destinationSpanCount: Int32) -> Float64
#else
fileprivate func bjs_scale_extern(_ sourceSpanAddress: Int32, _ sourceSpanCount: Int32, _ sourceCount: Int32, _ labelWord0: Int32, _ labelWord1: Int32, _ labelWord2: Int32, _ destinationSpanAddress: Int32, _ destinationSpanCount: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_scale(_ sourceSpanAddress: Int32, _ sourceSpanCount: Int32, _ sourceCount: Int32, _ labelWord0: Int32, _ labelWord1: Int32, _ labelWord2: Int32, _ destinationSpanAddress: Int32, _ destinationSpanCount: Int32) -> Float64 {
    return bjs_scale_extern(sourceSpanAddress, sourceSpanCount, sourceCount, labelWord0, labelWord1, labelWord2, destinationSpanAddress, destinationSpanCount)
}

func _$scale(_ source: Span<Int16>, _ sourceCount: Int, _ label: String, _ destination: consuming MutableSpan<Double>) throws(JSException) -> Double {
    let ret0 = source.bridgeJSWithLoweredParameter { (sourceSpanAddress, sourceSpanCount) in
        let ret1 = label.bridgeJSWithLoweredParameter { (labelWord0, labelWord1, labelWord2) in
            let ret2 = destination.bridgeJSWithLoweredParameter { (destinationSpanAddress, destinationSpanCount) in
                let sourceCountValue = sourceCount.bridgeJSLowerParameter()
                let ret = bjs_scale(sourceSpanAddress, sourceSpanCount, sourceCountValue, labelWord0, labelWord1, labelWord2, destinationSpanAddress, destinationSpanCount)
                return ret
            }
            return ret2
        }
        return ret1
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ByteSink_init")
fileprivate func bjs_ByteSink_init_extern(_ headerSpanAddress: Int32, _ headerSpanCount: Int32) -> Int32
#else
fileprivate func bjs_ByteSink_init_extern(_ headerSpanAddress: Int32, _ headerSpanCount: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ByteSink_init(_ headerSpanAddress: Int32, _ headerSpanCount: Int32) -> Int32 {
    return bjs_ByteSink_init_extern(headerSpanAddress, headerSpanCount)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ByteSink_write")
fileprivate func bjs_ByteSink_write_extern(_ self: Int32, _ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void
#else
fileprivate func bjs_ByteSink_write_extern(_ self: Int32, _ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ByteSink_write(_ self: Int32, _ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void {
    return bjs_ByteSink_write_extern(self, bytesSpanAddress, bytesSpanCount)
}

func _$ByteSink_init(_ header: Span<UInt8>) throws(JSException) -> JSObject {
    let ret0 = header.bridgeJSWithLoweredParameter { (headerSpanAddress, headerSpanCount) in
        let ret = bjs_ByteSink_init(headerSpanAddress, headerSpanCount)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$ByteSink_write(_ self: JSObject, _ bytes: Span<UInt8>) throws(JSException) -> Void {
    bytes.bridgeJSWithLoweredParameter { (bytesSpanAddress, bytesSpanCount) in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_ByteSink_write(selfValue, bytesSpanAddress, bytesSpanCount)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}