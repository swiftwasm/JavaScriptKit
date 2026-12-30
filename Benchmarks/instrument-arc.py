"""Append entry counters to a named, single-threaded wasm32 Benchmarks binary."""
import io
import sys
from pathlib import Path


def read(src):
    n = 0
    for shift in range(0, 35, 7):
        b = src.read(1)[0]
        n |= (b & 127) << shift
        if b < 128:
            return n
    raise ValueError("Invalid u32")


def leb(n):
    return bytes([n]) if n < 128 else bytes([128 | (n & 127)]) + leb(n >> 7)


def blob(data):
    return leb(len(data)) + data


def take(src):
    return src.read(read(src))


def sections(src):
    while tag := src.read(1):
        yield tag[0], take(src)


def instrument(data):
    src = io.BytesIO(data)
    header = src.read(8)
    parts = list(sections(src))
    core = dict(parts)
    imports = io.BytesIO(core[2])
    functions = read(imports)
    for _ in range(functions):
        take(imports)
        take(imports)
        if read(imports) != 0:
            raise ValueError("Expected only function imports")
        read(imports)

    names = {}
    for tag, payload in parts:
        if tag:
            continue
        custom = io.BytesIO(payload)
        if take(custom) == b"name":
            table = io.BytesIO(dict(sections(custom))[1])
            for _ in range(read(table)):
                idx = read(table)
                names[idx] = take(table).decode()

    globals_ = io.BytesIO(core[6])
    exports = io.BytesIO(core[7])
    first = read(globals_)
    old_exports = read(exports)
    extra = []
    sizes = {"swift_allocObject": 1, "swift_slowAlloc": 0, "malloc": 0,
             "realloc": 1, "aligned_alloc": 1, "posix_memalign": 2}
    targets = set(sizes) | {"free", "calloc", "swift_deallocObject", "swift_slowDealloc"}
    for stem in ("swift_retain", "swift_release", "swift_nonatomic_retain",
                 "swift_nonatomic_release", "swift_bridgeObjectRetain", "swift_bridgeObjectRelease"):
        targets.update((stem, stem + "_n"))

    def counter(label, value=b'\x42\x01'):
        index = leb(first + len(extra))
        extra.append(blob(b"count_" + label.encode()) + b'\x03' + index)
        # global.get, increment (i64), i64.add, global.set
        return b'\x23' + index + value + b'\x7c\x24' + index

    code = io.BytesIO(core[10])
    count = read(code)
    result = bytearray(leb(count))
    found = set()
    for i in range(functions, functions + count):
        body = take(code)
        name = names.get(i)
        if name in targets:
            found.add(name)
            locals_ = io.BytesIO(body)
            for _ in range(read(locals_)):
                read(locals_)
                locals_.read(1)
            offset = locals_.tell()
            probe = counter(name)
            # local.get followed by i64.extend_i32_u
            if name in sizes:
                probe += counter(name + "Bytes", bytes([32, sizes[name], 173]))
            if name.endswith("_n"):
                probe += counter(name + "Units", bytes([32, 1, 173]))
            body = body[:offset] + probe + body[offset:]
        result.extend(blob(body))
    required = {"swift_retain", "swift_release", "swift_allocObject", "malloc", "free"}
    if required - found:
        raise ValueError(f"Missing symbols {required - found}. Use the unstripped product.")
    core[6] = leb(first + len(extra)) + globals_.read() + b'\x7e\x01\x42\x00\x0b' * len(extra)
    core[7] = leb(old_exports + len(extra)) + exports.read() + b''.join(extra)
    core[10] = result
    # Debug sections contain stale code offsets.
    return header + b''.join(bytes([tag]) + blob(core[tag]) for tag, _ in parts if tag)


if __name__ == "__main__":
    Path(sys.argv[2]).write_bytes(instrument(Path(sys.argv[1]).read_bytes()))
