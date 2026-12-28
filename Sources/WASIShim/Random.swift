#if os(WASI) && compiler(>=6.4) && !_runtime(_multithreaded)

import JavaScriptKit

/// Random bytes from `crypto.getRandomValues`.
///
/// Short requests (hash seeds, `Int.random`) are served from a pooled block, so most don't cross
/// into JavaScript at all. Longer ones are filled in place.
struct RandomSource: ~Copyable {
    private static let directFillThreshold = 512
    /// `getRandomValues` throws for longer arrays.
    private static let maxChunkSize = 65_536

    private var block = InlineArray<4096, UInt8>(repeating: 0)
    private var remaining = 0

    mutating func fill(_ output: inout MutableSpan<UInt8>) throws(JSException) {
        if output.count < Self.directFillThreshold {
            for index in output.indices {
                if remaining == 0 {
                    try HostCrypto.getRandomValues(block.mutableSpan)
                    remaining = block.count
                }
                // Bytes handed out once are never reused.
                remaining -= 1
                output[index] = block[remaining]
            }
        } else {
            var start = 0
            while start < output.count {
                let end = min(start + Self.maxChunkSize, output.count)
                try HostCrypto.getRandomValues(output._mutatingExtracting(start..<end))
                start = end
            }
        }
    }
}

#endif
