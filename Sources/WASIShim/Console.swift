#if os(WASI) && compiler(>=6.4) && !_runtime(_multithreaded)

import JavaScriptKit

/// Turns `fd_write` calls on stdout or stderr into one console call per complete line.
struct LineBuffer: ~Copyable {
    let stream: StandardStream
    /// Bytes of the current, not yet terminated line.
    private var pending = UniqueArray<UInt8>()

    init(_ stream: StandardStream) {
        self.stream = stream
    }

    mutating func write(_ bytes: Span<UInt8>) {
        var lineStart = 0
        while let lineEnd = bytes.firstNewline(from: lineStart) {
            let line = bytes.extracting(lineStart..<lineEnd)
            if pending.isEmpty {
                emit(line)
            } else {
                pending.append(copying: line)
                emit(pending.span)
                pending.removeAll()
            }
            lineStart = lineEnd + 1
        }
        if lineStart < bytes.count {
            pending.append(copying: bytes.extracting(lineStart...))
        }
    }

    /// Emits a pending partial line.
    mutating func flush() {
        guard !pending.isEmpty else { return }
        emit(pending.span)
        pending.removeAll()
    }

    private func emit(_ line: Span<UInt8>) {
        if stream == .error {
            try? errorLine(line)
        } else {
            try? logLine(line)
        }
    }
}

struct Console: ~Copyable {
    var stdout = LineBuffer(.output)
    var stderr = LineBuffer(.error)

    mutating func write(_ bytes: Span<UInt8>, to stream: StandardStream) {
        switch stream {
        case .output: stdout.write(bytes)
        case .error: stderr.write(bytes)
        case .input: break
        }
    }

    mutating func flush(_ stream: StandardStream) {
        switch stream {
        case .output: stdout.flush()
        case .error: stderr.flush()
        case .input: break
        }
    }

    mutating func flush() {
        stdout.flush()
        stderr.flush()
    }
}

private let newline = UInt8(ascii: "\n")

extension Span<UInt8> {
    fileprivate func firstNewline(from start: Int) -> Int? {
        for index in start..<count where self[index] == newline {
            return index
        }
        return nil
    }
}

#endif
