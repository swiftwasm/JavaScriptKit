function assertNever(x, message) {
    throw new Error(message);
}
const MAIN_THREAD_TID = -1;

const decode = (kind, payload1, payload2, objectSpace) => {
    switch (kind) {
        case 0 /* Kind.Boolean */:
            switch (payload1) {
                case 0:
                    return false;
                case 1:
                    return true;
            }
        // falls through
        case 2 /* Kind.Number */:
            return payload2;
        case 1 /* Kind.String */:
        case 3 /* Kind.Object */:
        case 7 /* Kind.Symbol */:
        case 8 /* Kind.BigInt */:
            return objectSpace.getObject(payload1);
        case 4 /* Kind.Null */:
            return null;
        case 5 /* Kind.Undefined */:
            return undefined;
        default:
            assertNever(kind, `JSValue Type kind "${kind}" is not supported`);
    }
};
// Note:
// `decodeValues` assumes that the size of RawJSValue is 16.
const decodeArray = (ptr, length, memory, objectSpace) => {
    const basePtr = ptr >>> 0;
    const count = length >>> 0;
    // fast path for empty array
    if (count === 0) {
        return [];
    }
    let result = [];
    for (let index = 0; index < count; index++) {
        const base = basePtr + 16 * index;
        const kind = memory.getUint32(base, true);
        const payload1 = memory.getUint32(base + 4, true);
        const payload2 = memory.getFloat64(base + 8, true);
        result.push(decode(kind, payload1, payload2, objectSpace));
    }
    return result;
};
// A helper function to encode a RawJSValue into a pointers.
// Please prefer to use `writeAndReturnKindBits` to avoid unnecessary
// memory stores.
// This function should be used only when kind flag is stored in memory.
const write = (value, kind_ptr, payload1_ptr, payload2_ptr, is_exception, memory, objectSpace) => {
    const kind = writeAndReturnKindBits(value, payload1_ptr, payload2_ptr, is_exception, memory, objectSpace);
    memory.setUint32(kind_ptr >>> 0, kind, true);
};
const writeAndReturnKindBits = (value, payload1_ptr, payload2_ptr, is_exception, memory, objectSpace) => {
    const exceptionBit = (is_exception ? 1 : 0) << 31;
    const payload1Offset = payload1_ptr >>> 0;
    const payload2Offset = payload2_ptr >>> 0;
    if (value === null) {
        return exceptionBit | 4 /* Kind.Null */;
    }
    const writeRef = (kind) => {
        memory.setUint32(payload1Offset, objectSpace.retain(value), true);
        return exceptionBit | kind;
    };
    const type = typeof value;
    switch (type) {
        case "boolean": {
            memory.setUint32(payload1Offset, value ? 1 : 0, true);
            return exceptionBit | 0 /* Kind.Boolean */;
        }
        case "number": {
            memory.setFloat64(payload2Offset, value, true);
            return exceptionBit | 2 /* Kind.Number */;
        }
        case "string": {
            return writeRef(1 /* Kind.String */);
        }
        case "undefined": {
            return exceptionBit | 5 /* Kind.Undefined */;
        }
        case "object": {
            return writeRef(3 /* Kind.Object */);
        }
        case "function": {
            return writeRef(3 /* Kind.Object */);
        }
        case "symbol": {
            return writeRef(7 /* Kind.Symbol */);
        }
        case "bigint": {
            return writeRef(8 /* Kind.BigInt */);
        }
        default:
            assertNever(type, `Type "${type}" is not supported yet`);
    }
    throw new Error("Unreachable");
};
function decodeObjectRefs(ptr, length, memory) {
    const basePtr = ptr >>> 0;
    const count = length >>> 0;
    const result = new Array(count);
    for (let i = 0; i < count; i++) {
        result[i] = memory.getUint32(basePtr + 4 * i, true);
    }
    return result;
}

function dynamicCalls(memory, view) {
    return {
        swjs_call_function: (id, argv, argc, p1, p2) => {
            const fn = memory.getObject(id);
            let result;
            try {
                const args = decodeArray(argv, argc, view(), memory);
                result = fn(...args);
            }
            catch (error) {
                return writeAndReturnKindBits(error, p1, p2, true, view(), memory);
            }
            return writeAndReturnKindBits(result, p1, p2, false, view(), memory);
        },
        swjs_call_function_no_catch: (id, argv, argc, p1, p2) => {
            const fn = memory.getObject(id);
            let result;
            const args = decodeArray(argv, argc, view(), memory);
            result = fn(...args);
            return writeAndReturnKindBits(result, p1, p2, false, view(), memory);
        },
        swjs_call_function_with_this: (receiver, id, argv, argc, p1, p2) => {
            const object = memory.getObject(receiver);
            const fn = memory.getObject(id);
            let result;
            try {
                const args = decodeArray(argv, argc, view(), memory);
                result = fn.apply(object, args);
            }
            catch (error) {
                return writeAndReturnKindBits(error, p1, p2, true, view(), memory);
            }
            return writeAndReturnKindBits(result, p1, p2, false, view(), memory);
        },
        swjs_call_function_with_this_no_catch: (receiver, id, argv, argc, p1, p2) => {
            const object = memory.getObject(receiver);
            const fn = memory.getObject(id);
            let result;
            const args = decodeArray(argv, argc, view(), memory);
            result = fn.apply(object, args);
            return writeAndReturnKindBits(result, p1, p2, false, view(), memory);
        },
    };
}

// Capture each instance's exports lazily. Its imports exist before instantiation.
function makeScheduler(exports$1) {
    const microtask = () => exports$1().swjs_run_microtask();
    const resume = () => exports$1().swjs_continue_job_drain();
    let post;
    let resolved;
    return {
        enqueueMicrotask() {
            if (typeof queueMicrotask === "function") {
                queueMicrotask(microtask);
            }
            else {
                (resolved !== null && resolved !== void 0 ? resolved : (resolved = Promise.resolve())).then(microtask);
            }
        },
        continueJobDrain() {
            post !== null && post !== void 0 ? post : (post = hostTaskScheduler(resume));
            post();
        },
    };
}
function hostTaskScheduler(resume) {
    const immediate = globalThis.setImmediate;
    if (typeof immediate === "function")
        return () => immediate(resume);
    if (typeof MessageChannel === "function") {
        const { port1, port2 } = new MessageChannel();
        port2.onmessage = resume;
        return () => port1.postMessage(undefined);
    }
    return () => setTimeout(resume, 0);
}

function coreImports(memory, exports$1) {
    const scheduler = makeScheduler(exports$1);
    return {
        bjs_core_enqueueMicrotask: scheduler.enqueueMicrotask,
        bjs_core_continueJobDrain: scheduler.continueJobDrain,
        bjs_core_getFullYear: (id) => numberResult(memory.getObject(id).getFullYear()),
        bjs_core_setFullYear: (id, arg0) => memory.getObject(id).setFullYear(arg0),
        bjs_core_getMonth: (id) => numberResult(memory.getObject(id).getMonth()),
        bjs_core_setMonth: (id, arg0) => memory.getObject(id).setMonth(arg0),
        bjs_core_getDate: (id) => numberResult(memory.getObject(id).getDate()),
        bjs_core_setDate: (id, arg0) => memory.getObject(id).setDate(arg0),
        bjs_core_getHours: (id) => numberResult(memory.getObject(id).getHours()),
        bjs_core_setHours: (id, arg0) => memory.getObject(id).setHours(arg0),
        bjs_core_getMinutes: (id) => numberResult(memory.getObject(id).getMinutes()),
        bjs_core_setMinutes: (id, arg0) => memory.getObject(id).setMinutes(arg0),
        bjs_core_getSeconds: (id) => numberResult(memory.getObject(id).getSeconds()),
        bjs_core_setSeconds: (id, arg0) => memory.getObject(id).setSeconds(arg0),
        bjs_core_getMilliseconds: (id) => numberResult(memory.getObject(id).getMilliseconds()),
        bjs_core_setMilliseconds: (id, arg0) => memory.getObject(id).setMilliseconds(arg0),
        bjs_core_getDay: (id) => numberResult(memory.getObject(id).getDay()),
        bjs_core_getUTCFullYear: (id) => numberResult(memory.getObject(id).getUTCFullYear()),
        bjs_core_setUTCFullYear: (id, arg0) => memory.getObject(id).setUTCFullYear(arg0),
        bjs_core_getUTCMonth: (id) => numberResult(memory.getObject(id).getUTCMonth()),
        bjs_core_setUTCMonth: (id, arg0) => memory.getObject(id).setUTCMonth(arg0),
        bjs_core_getUTCDate: (id) => numberResult(memory.getObject(id).getUTCDate()),
        bjs_core_setUTCDate: (id, arg0) => memory.getObject(id).setUTCDate(arg0),
        bjs_core_getUTCHours: (id) => numberResult(memory.getObject(id).getUTCHours()),
        bjs_core_setUTCHours: (id, arg0) => memory.getObject(id).setUTCHours(arg0),
        bjs_core_getUTCMinutes: (id) => numberResult(memory.getObject(id).getUTCMinutes()),
        bjs_core_setUTCMinutes: (id, arg0) => memory.getObject(id).setUTCMinutes(arg0),
        bjs_core_getUTCSeconds: (id) => numberResult(memory.getObject(id).getUTCSeconds()),
        bjs_core_setUTCSeconds: (id, arg0) => memory.getObject(id).setUTCSeconds(arg0),
        bjs_core_getUTCMilliseconds: (id) => numberResult(memory.getObject(id).getUTCMilliseconds()),
        bjs_core_setUTCMilliseconds: (id, arg0) => memory.getObject(id).setUTCMilliseconds(arg0),
        bjs_core_getUTCDay: (id) => numberResult(memory.getObject(id).getUTCDay()),
        bjs_core_getTimezoneOffset: (id) => numberResult(memory.getObject(id).getTimezoneOffset()),
        bjs_core_now: (id) => numberResult(memory.getObject(id).now()),
        bjs_core_valueOf: (id) => numberResult(memory.getObject(id).valueOf()),
        bjs_core_toISOString: (id) => memory.retain(stringResult(memory.getObject(id).toISOString())),
        bjs_core_toLocaleDateString: (id) => memory.retain(stringResult(memory.getObject(id).toLocaleDateString())),
        bjs_core_toLocaleTimeString: (id) => memory.retain(stringResult(memory.getObject(id).toLocaleTimeString())),
        bjs_core_toUTCString: (id) => memory.retain(stringResult(memory.getObject(id).toUTCString())),
        bjs_core_then: (id, arg0) => memory.retain(objectResult(memory.getObject(id).then(memory.getObject(arg0)))),
        bjs_core_catch: (id, arg0) => memory.retain(objectResult(memory.getObject(id).catch(memory.getObject(arg0)))),
        bjs_core_finally: (id, arg0) => memory.retain(objectResult(memory.getObject(id).finally(memory.getObject(arg0)))),
        bjs_core_filter: (id, arg0) => memory.retain(objectResult(memory.getObject(id).filter(memory.getObject(arg0)))),
        bjs_core_then2: (id, arg0, arg1) => memory.retain(objectResult(memory
            .getObject(id)
            .then(memory.getObject(arg0), memory.getObject(arg1)))),
        bjs_core_setTimeout2: (id, arg0, arg1) => memory.getObject(id).setTimeout(memory.getObject(arg0), arg1),
        bjs_core_observePromise: (id, arg0) => observePromise(memory.getObject(id), memory.getObject(arg0)),
        bjs_core_length: (id) => numberResult(memory.getObject(id).length),
        bjs_core_byteLength: (id) => numberResult(memory.getObject(id).byteLength),
        bjs_core_message: (id) => memory.retain(stringResult(memory.getObject(id).message)),
        bjs_core_name: (id) => memory.retain(stringResult(memory.getObject(id).name)),
    };
}
// Both reactions share one Swift registration. Do not retain the unused child Promise.
function observePromise(promise, resume) {
    promise.then((value) => resume(true, value), (error) => resume(false, error));
}
function objectResult(value) {
    if (value === null ||
        (typeof value !== "object" && typeof value !== "function")) {
        throw new TypeError("Expected an object");
    }
    return value;
}
function numberResult(value) {
    if (typeof value !== "number")
        throw new TypeError("Expected a number");
    return value;
}
function stringResult(value) {
    if (typeof value !== "string")
        throw new TypeError("Expected a string");
    return value;
}

/// Memory lifetime of closures in Swift are managed by Swift side
class SwiftClosureDeallocator {
    constructor(exports$1) {
        if (typeof FinalizationRegistry === "undefined") {
            throw new Error("The Swift part of JavaScriptKit was configured to require " +
                "the availability of JavaScript WeakRefs. Please build " +
                "with `-Xswiftc -DJAVASCRIPTKIT_WITHOUT_WEAKREFS` to " +
                "disable features that use WeakRefs.");
        }
        this.functionRegistry = new FinalizationRegistry((id) => {
            exports$1.swjs_free_host_function(id);
        });
    }
    track(func, func_ref) {
        this.functionRegistry.register(func, func_ref);
    }
}

class ITCInterface {
    constructor(memory) {
        this.memory = memory;
    }
    send(sendingObject, transferringObjects, sendingContext) {
        const object = this.memory.getObject(sendingObject);
        const transfer = transferringObjects.map((ref) => this.memory.getObject(ref));
        return { object, sendingContext, transfer };
    }
    sendObjects(sendingObjects, transferringObjects, sendingContext) {
        const objects = sendingObjects.map((ref) => this.memory.getObject(ref));
        const transfer = transferringObjects.map((ref) => this.memory.getObject(ref));
        return { object: objects, sendingContext, transfer };
    }
    invokeRemoteJSObjectBody(invocationContext) {
        return { object: undefined, transfer: [] };
    }
    release(objectRef) {
        this.memory.release(objectRef);
        return { object: undefined, transfer: [] };
    }
}
class MessageBroker {
    constructor(selfTid, threadChannel, handlers) {
        this.selfTid = selfTid;
        this.threadChannel = threadChannel;
        this.handlers = handlers;
    }
    request(message) {
        if (message.data.targetTid == this.selfTid) {
            // The request is for the current thread
            this.handlers.onRequest(message);
        }
        else if ("postMessageToWorkerThread" in this.threadChannel) {
            // The request is for another worker thread sent from the main thread
            this.threadChannel.postMessageToWorkerThread(message.data.targetTid, message, []);
        }
        else if ("postMessageToMainThread" in this.threadChannel) {
            // The request is for other worker threads or the main thread sent from a worker thread
            this.threadChannel.postMessageToMainThread(message, []);
        }
        else {
            throw new Error("unreachable");
        }
    }
    reply(message) {
        if (message.data.sourceTid == this.selfTid) {
            // The response is for the current thread
            this.handlers.onResponse(message);
            return;
        }
        const transfer = message.data.response.ok
            ? message.data.response.value.transfer
            : [];
        if ("postMessageToWorkerThread" in this.threadChannel) {
            // The response is for another worker thread sent from the main thread
            this.threadChannel.postMessageToWorkerThread(message.data.sourceTid, message, transfer);
        }
        else if ("postMessageToMainThread" in this.threadChannel) {
            // The response is for other worker threads or the main thread sent from a worker thread
            this.threadChannel.postMessageToMainThread(message, transfer);
        }
        else {
            throw new Error("unreachable");
        }
    }
    onReceivingRequest(message) {
        if (message.data.targetTid == this.selfTid) {
            this.handlers.onRequest(message);
        }
        else if ("postMessageToWorkerThread" in this.threadChannel) {
            // Receive a request from a worker thread to other worker on main thread.
            // Proxy the request to the target worker thread.
            this.threadChannel.postMessageToWorkerThread(message.data.targetTid, message, []);
        }
        else if ("postMessageToMainThread" in this.threadChannel) {
            // A worker thread won't receive a request for other worker threads
            throw new Error("unreachable");
        }
    }
    onReceivingResponse(message) {
        if (message.data.sourceTid == this.selfTid) {
            this.handlers.onResponse(message);
        }
        else if ("postMessageToWorkerThread" in this.threadChannel) {
            // Receive a response from a worker thread to other worker on main thread.
            // Proxy the response to the target worker thread.
            const transfer = message.data.response.ok
                ? message.data.response.value.transfer
                : [];
            this.threadChannel.postMessageToWorkerThread(message.data.sourceTid, message, transfer);
        }
        else if ("postMessageToMainThread" in this.threadChannel) {
            // A worker thread won't receive a response for other worker threads
            throw new Error("unreachable");
        }
    }
}
function serializeError(error) {
    if (error instanceof Error) {
        return {
            isError: true,
            value: {
                message: error.message,
                name: error.name,
                stack: error.stack,
            },
        };
    }
    return { isError: false, value: error };
}
function deserializeError(error) {
    if (error.isError) {
        return Object.assign(new Error(error.value.message), error.value);
    }
    return error.value;
}

const globalVariable = globalThis;

const SLOT_BITS = 24;
const SLOT_MASK = (1 << SLOT_BITS) - 1;
const GEN_MASK = (1 << (32 - SLOT_BITS)) - 1;
class JSObjectSpace {
    constructor() {
        this._values = [];
        this._stateBySlot = [];
        this._freeSlotStack = [];
        // Note: 0 is preserved for invalid references, 1 is preserved for globalThis
        this._values[0] = undefined;
        this._values[1] = globalVariable;
        this._stateBySlot[1] = 1; // gen=0, rc=1
    }
    // Returns a reference to a new slot, even when another slot holds `value`.
    retain(value) {
        let newSlot;
        let state;
        if (this._freeSlotStack.length > 0) {
            newSlot = this._freeSlotStack.pop();
            const gen = this._stateBySlot[newSlot] >>> SLOT_BITS;
            state = ((gen << SLOT_BITS) | 1) >>> 0;
        }
        else {
            newSlot = this._values.length;
            if (newSlot > SLOT_MASK) {
                throw new RangeError(`Reference slot overflow: ${newSlot} exceeds ${SLOT_MASK}`);
            }
            state = 1;
        }
        this._stateBySlot[newSlot] = state;
        this._values[newSlot] = value;
        return ((state & ~SLOT_MASK) | newSlot) >>> 0;
    }
    retainByRef(reference) {
        const state = this._getValidatedSlotState(reference);
        const slot = reference & SLOT_MASK;
        const nextState = (state + 1) >>> 0;
        if ((nextState & SLOT_MASK) === 0) {
            throw new RangeError(`Reference count overflow at slot ${slot}`);
        }
        this._stateBySlot[slot] = nextState;
        return reference;
    }
    release(reference) {
        const state = this._getValidatedSlotState(reference);
        const slot = reference & SLOT_MASK;
        if ((state & SLOT_MASK) > 1) {
            this._stateBySlot[slot] = (state - 1) >>> 0;
            return;
        }
        this._values[slot] = undefined;
        const nextGen = ((state >>> SLOT_BITS) + 1) & GEN_MASK;
        this._stateBySlot[slot] = (nextGen << SLOT_BITS) >>> 0;
        this._freeSlotStack.push(slot);
    }
    getObject(reference) {
        this._getValidatedSlotState(reference);
        return this._values[reference & SLOT_MASK];
    }
    // Returns the packed state for the slot, after validating the reference.
    _getValidatedSlotState(reference) {
        const slot = reference & SLOT_MASK;
        if (slot === 0)
            throw new ReferenceError(`Attempted to use invalid reference ${reference}`);
        const state = this._stateBySlot[slot];
        if (state === undefined || (state & SLOT_MASK) === 0) {
            throw new ReferenceError(`Attempted to use invalid reference ${reference}`);
        }
        if (state >>> SLOT_BITS !== reference >>> SLOT_BITS) {
            throw new ReferenceError(`Attempted to use stale reference ${reference}`);
        }
        return state;
    }
}

class SwiftRuntime {
    constructor(options) {
        this.version = 710;
        this.textDecoder = new TextDecoder("utf-8");
        this.textEncoder = new TextEncoder(); // Only support utf-8
        this.UnsafeEventLoopYield = UnsafeEventLoopYield;
        /** @deprecated Use `wasmImports` instead */
        this.importObjects = () => this.wasmImports;
        this._instance = null;
        this.memory = new JSObjectSpace();
        this._closureDeallocator = null;
        this.tid = null;
        this.options = options || {};
        this.getDataView = () => {
            throw new Error("Please call setInstance() before using any JavaScriptKit APIs from Swift.");
        };
        this.getUint8Array = () => {
            throw new Error("Please call setInstance() before using any JavaScriptKit APIs from Swift.");
        };
        this.wasmMemory = null;
    }
    setInstance(instance) {
        this._instance = instance;
        const wasmMemory = instance.exports.memory;
        if (wasmMemory instanceof WebAssembly.Memory) {
            // Cache the DataView as it's not a cheap operation
            let cachedDataView = new DataView(wasmMemory.buffer);
            let cachedUint8Array = new Uint8Array(wasmMemory.buffer);
            // Check the constructor name of the buffer to determine if it's backed by a SharedArrayBuffer.
            // We can't reference SharedArrayBuffer directly here because:
            // 1. It may not be available in the global scope if the context is not cross-origin isolated.
            // 2. The underlying buffer may be still backed by SAB even if the context is not cross-origin
            //    isolated (e.g. localhost on Chrome on Android).
            if (Object.getPrototypeOf(wasmMemory.buffer).constructor.name ===
                "SharedArrayBuffer") {
                // When the wasm memory is backed by a SharedArrayBuffer, growing the memory
                // doesn't invalidate the data view by setting the byte length to 0. Instead,
                // the data view points to an old buffer after growing the memory. So we have
                // to check the buffer identity to determine if the data view is valid.
                this.getDataView = () => {
                    if (cachedDataView.buffer !== wasmMemory.buffer) {
                        cachedDataView = new DataView(wasmMemory.buffer);
                    }
                    return cachedDataView;
                };
                this.getUint8Array = () => {
                    if (cachedUint8Array.buffer !== wasmMemory.buffer) {
                        cachedUint8Array = new Uint8Array(wasmMemory.buffer);
                    }
                    return cachedUint8Array;
                };
            }
            else {
                this.getDataView = () => {
                    if (cachedDataView.buffer.byteLength === 0) {
                        // If the wasm memory is grown, the data view is invalidated,
                        // so we need to create a new data view.
                        cachedDataView = new DataView(wasmMemory.buffer);
                    }
                    return cachedDataView;
                };
                this.getUint8Array = () => {
                    if (cachedUint8Array.byteLength === 0) {
                        cachedUint8Array = new Uint8Array(wasmMemory.buffer);
                    }
                    return cachedUint8Array;
                };
            }
            this.wasmMemory = wasmMemory;
        }
        else {
            throw new Error("instance.exports.memory is not a WebAssembly.Memory!?");
        }
        if (typeof this.exports._start === "function") {
            throw new Error(`JavaScriptKit supports only WASI reactor ABI.
                Please make sure you are building with:
                -Xswiftc -Xclang-linker -Xswiftc -mexec-model=reactor
                `);
        }
        if (this.exports.swjs_library_version() != this.version) {
            throw new Error(`The versions of JavaScriptKit are incompatible.
                WebAssembly runtime ${this.exports.swjs_library_version()} != JS runtime ${this.version}`);
        }
    }
    main() {
        const instance = this.instance;
        try {
            if (typeof instance.exports.main === "function") {
                instance.exports.main();
            }
            else if (typeof instance.exports.__main_argc_argv === "function") {
                // Swift 6.0 and later use `__main_argc_argv` instead of `main`.
                instance.exports.__main_argc_argv(0, 0);
            }
        }
        catch (error) {
            if (error instanceof UnsafeEventLoopYield) {
                // Ignore the error
                return;
            }
            // Rethrow other errors
            throw error;
        }
    }
    /**
     * Start a new thread with the given `tid` and `startArg`, which
     * is forwarded to the `wasi_thread_start` function.
     * This function is expected to be called from the spawned Web Worker thread.
     */
    startThread(tid, startArg) {
        this.tid = tid;
        const instance = this.instance;
        try {
            if (typeof instance.exports.wasi_thread_start === "function") {
                instance.exports.wasi_thread_start(tid, startArg);
            }
            else {
                throw new Error(`The WebAssembly module is not built for wasm32-unknown-wasip1-threads target.`);
            }
        }
        catch (error) {
            if (error instanceof UnsafeEventLoopYield) {
                // Ignore the error
                return;
            }
            // Rethrow other errors
            throw error;
        }
    }
    get instance() {
        if (!this._instance)
            throw new Error("WebAssembly instance is not set yet");
        return this._instance;
    }
    get exports() {
        return this.instance.exports;
    }
    get closureDeallocator() {
        if (this._closureDeallocator)
            return this._closureDeallocator;
        const features = this.exports.swjs_library_features();
        const librarySupportsWeakRef = (features & 1 /* LibraryFeatures.WeakRefs */) != 0;
        if (librarySupportsWeakRef) {
            this._closureDeallocator = new SwiftClosureDeallocator(this.exports);
        }
        return this._closureDeallocator;
    }
    callHostFunction(host_func_id, line, file, args) {
        const argc = args.length;
        const argv = this.exports.swjs_prepare_host_function_call(argc);
        const memory = this.memory;
        const dataView = this.getDataView();
        for (let index = 0; index < args.length; index++) {
            const argument = args[index];
            const base = argv + 16 * index;
            write(argument, base, base + 4, base + 8, false, dataView, memory);
        }
        let output;
        // This ref is released by the swjs_call_host_function implementation
        const callback_func_ref = memory.retain((result) => {
            output = result;
        });
        const alreadyReleased = this.exports.swjs_call_host_function(host_func_id, argv, argc, callback_func_ref);
        this.exports.swjs_cleanup_host_function_call(argv);
        if (alreadyReleased) {
            throw new Error(`The JSClosure has been already released by Swift side. The closure is created at ${file}:${line} @${host_func_id}`);
        }
        return output;
    }
    get wasmImports() {
        let broker = null;
        const getMessageBroker = (threadChannel) => {
            var _a;
            if (broker)
                return broker;
            const itcInterface = new ITCInterface(this.memory);
            const defaultRequestHandler = (message) => {
                const request = message.data.request;
                // @ts-ignore dynamic dispatch by method name
                const result = itcInterface[request.method].apply(itcInterface, request.parameters);
                return { ok: true, value: result };
            };
            const requestHandlers = {
                invokeRemoteJSObjectBody: (message) => {
                    const invocationContext = message.data.request
                        .parameters[0];
                    const hasError = this.exports.swjs_invoke_remote_jsobject_body(invocationContext);
                    return {
                        ok: true,
                        value: {
                            object: hasError,
                            sendingContext: message.data.context,
                            transfer: [],
                        },
                    };
                },
            };
            const defaultResponseHandler = (message) => {
                if (message.data.response.ok) {
                    const object = this.memory.retain(message.data.response.value.object);
                    this.exports.swjs_receive_response(object, message.data.context);
                }
                else {
                    const error = deserializeError(message.data.response.error);
                    const errorObject = this.memory.retain(error);
                    this.exports.swjs_receive_error(errorObject, message.data.context);
                }
            };
            const responseHandlers = {
                invokeRemoteJSObjectBody: (_message) => {
                    // Swift continuation is resumed on the owner thread.
                },
            };
            const newBroker = new MessageBroker((_a = this.tid) !== null && _a !== void 0 ? _a : -1, threadChannel, {
                onRequest: (message) => {
                    var _a;
                    let returnValue;
                    try {
                        const method = message.data.request.method;
                        const handler = (_a = requestHandlers[method]) !== null && _a !== void 0 ? _a : defaultRequestHandler;
                        returnValue = handler(message);
                    }
                    catch (error) {
                        returnValue = {
                            ok: false,
                            error: serializeError(error),
                        };
                    }
                    const responseMessage = {
                        type: "response",
                        data: {
                            sourceTid: message.data.sourceTid,
                            context: message.data.context,
                            requestMethod: message.data.request.method,
                            response: returnValue,
                        },
                    };
                    try {
                        newBroker.reply(responseMessage);
                    }
                    catch (error) {
                        responseMessage.data.response = {
                            ok: false,
                            error: serializeError(new TypeError(`Failed to serialize message: ${error}`)),
                        };
                        newBroker.reply(responseMessage);
                    }
                },
                onResponse: (message) => {
                    var _a;
                    const method = message.data.requestMethod;
                    const handler = (_a = responseHandlers[method]) !== null && _a !== void 0 ? _a : defaultResponseHandler;
                    handler(message);
                },
            });
            broker = newBroker;
            return newBroker;
        };
        const imports = coreImports(this.memory, () => this.exports);
        const calls = dynamicCalls(this.memory, () => this.getDataView());
        return Object.assign(imports, calls, {
            swjs_set_prop: (ref, name, kind, payload1, payload2) => {
                const memory = this.memory;
                const obj = memory.getObject(ref);
                const key = memory.getObject(name);
                const value = decode(kind, payload1, payload2, memory);
                obj[key] = value;
            },
            swjs_get_prop: (ref, name, payload1_ptr, payload2_ptr) => {
                const memory = this.memory;
                const obj = memory.getObject(ref);
                const key = memory.getObject(name);
                const result = obj[key];
                return writeAndReturnKindBits(result, payload1_ptr, payload2_ptr, false, this.getDataView(), this.memory);
            },
            swjs_set_subscript: (ref, index, kind, payload1, payload2) => {
                const memory = this.memory;
                const obj = memory.getObject(ref);
                const value = decode(kind, payload1, payload2, memory);
                obj[index] = value;
            },
            swjs_get_subscript: (ref, index, payload1_ptr, payload2_ptr) => {
                const obj = this.memory.getObject(ref);
                const result = obj[index];
                return writeAndReturnKindBits(result, payload1_ptr, payload2_ptr, false, this.getDataView(), this.memory);
            },
            swjs_encode_string: (ref, bytes_ptr_result) => {
                const memory = this.memory;
                const bytes = this.textEncoder.encode(memory.getObject(ref));
                const bytes_ptr = memory.retain(bytes);
                this.getDataView().setUint32(bytes_ptr_result >>> 0, bytes_ptr, true);
                return bytes.length;
            },
            swjs_decode_string: 
            // NOTE: TextDecoder can't decode typed arrays backed by SharedArrayBuffer
            this.options.sharedMemory == true
                ? (bytes_ptr, length) => {
                    const bytesOffset = bytes_ptr >>> 0;
                    const byteLength = length >>> 0;
                    const bytes = this.getUint8Array().slice(bytesOffset, bytesOffset + byteLength);
                    const string = this.textDecoder.decode(bytes);
                    return this.memory.retain(string);
                }
                : (bytes_ptr, length) => {
                    const bytesOffset = bytes_ptr >>> 0;
                    const byteLength = length >>> 0;
                    const bytes = this.getUint8Array().subarray(bytesOffset, bytesOffset + byteLength);
                    const string = this.textDecoder.decode(bytes);
                    return this.memory.retain(string);
                },
            swjs_load_string: (ref, buffer) => {
                const bytes = this.memory.getObject(ref);
                this.getUint8Array().set(bytes, buffer >>> 0);
            },
            swjs_call_new: (ref, argv, argc) => {
                const memory = this.memory;
                const constructor = memory.getObject(ref);
                const args = decodeArray(argv, argc, this.getDataView(), memory);
                const instance = new constructor(...args);
                return this.memory.retain(instance);
            },
            swjs_call_throwing_new: (ref, argv, argc, exception_kind_ptr, exception_payload1_ptr, exception_payload2_ptr) => {
                let memory = this.memory;
                const constructor = memory.getObject(ref);
                let result;
                try {
                    const args = decodeArray(argv, argc, this.getDataView(), memory);
                    result = new constructor(...args);
                }
                catch (error) {
                    write(error, exception_kind_ptr, exception_payload1_ptr, exception_payload2_ptr, true, this.getDataView(), this.memory);
                    return -1;
                }
                memory = this.memory;
                write(null, exception_kind_ptr, exception_payload1_ptr, exception_payload2_ptr, false, this.getDataView(), memory);
                return memory.retain(result);
            },
            swjs_instanceof: (obj_ref, constructor_ref) => {
                const memory = this.memory;
                const obj = memory.getObject(obj_ref);
                const constructor = memory.getObject(constructor_ref);
                return obj instanceof constructor;
            },
            swjs_value_equals: (lhs_ref, rhs_ref) => {
                const memory = this.memory;
                const lhs = memory.getObject(lhs_ref);
                const rhs = memory.getObject(rhs_ref);
                return lhs == rhs;
            },
            swjs_value_strict_equals: (lhs_ref, rhs_ref) => {
                const memory = this.memory;
                return memory.getObject(lhs_ref) === memory.getObject(rhs_ref);
            },
            swjs_create_function: (host_func_id, line, file) => {
                var _a;
                const fileString = this.memory.getObject(file);
                const func = (...args) => this.callHostFunction(host_func_id, line, fileString, args);
                const func_ref = this.memory.retain(func);
                (_a = this.closureDeallocator) === null || _a === void 0 ? void 0 : _a.track(func, host_func_id);
                return func_ref;
            },
            swjs_create_oneshot_function: (host_func_id, line, file) => {
                var _a;
                const fileString = this.memory.getObject(file);
                const func = (...args) => this.callHostFunction(host_func_id, line, fileString, args);
                const func_ref = this.memory.retain(func);
                // A oneshot closure frees itself when called. This covers the ones
                // that JavaScript drops without calling.
                (_a = this.closureDeallocator) === null || _a === void 0 ? void 0 : _a.track(func, host_func_id);
                return func_ref;
            },
            swjs_create_typed_array: (constructor_ref, elementsPtr, length) => {
                const ArrayType = this.memory.getObject(constructor_ref);
                if (length == 0) {
                    // The elementsPtr can be unaligned in Swift's Array
                    // implementation when the array is empty. However,
                    // TypedArray requires the pointer to be aligned.
                    // So, we need to create a new empty array without
                    // using the elementsPtr.
                    // See https://github.com/swiftwasm/swift/issues/5599
                    return this.memory.retain(new ArrayType());
                }
                const array = new ArrayType(this.wasmMemory.buffer, elementsPtr >>> 0, length >>> 0);
                // Call `.slice()` to copy the memory
                return this.memory.retain(array.slice());
            },
            swjs_create_object: () => {
                return this.memory.retain({});
            },
            swjs_load_typed_array: (ref, buffer) => {
                const memory = this.memory;
                const typedArray = memory.getObject(ref);
                // Copy only the window the view describes. `typedArray.buffer`
                // is the whole backing `ArrayBuffer`, which may be larger than
                // the view and may start before it; the guest sizes the
                // destination from the view's own length, so viewing the entire
                // buffer would both shift the bytes and overrun the destination.
                const bytes = new Uint8Array(typedArray.buffer, typedArray.byteOffset, typedArray.byteLength);
                this.getUint8Array().set(bytes, buffer >>> 0);
            },
            swjs_release: (ref) => {
                this.memory.release(ref);
            },
            swjs_proc_exit: (code) => {
                throw new ProcessExit(code);
            },
            swjs_release_remote: (tid, ref) => {
                var _a;
                if (!this.options.threadChannel) {
                    throw new Error("threadChannel is not set in options given to SwiftRuntime. Please set it to release objects on remote threads.");
                }
                const broker = getMessageBroker(this.options.threadChannel);
                broker.request({
                    type: "request",
                    data: {
                        sourceTid: (_a = this.tid) !== null && _a !== void 0 ? _a : MAIN_THREAD_TID,
                        targetTid: tid,
                        context: 0,
                        request: {
                            method: "release",
                            parameters: [ref],
                        },
                    },
                });
            },
            swjs_i64_to_bigint: (value, signed) => {
                return this.memory.retain(signed ? value : BigInt.asUintN(64, value));
            },
            swjs_bigint_to_i64: (ref, signed) => {
                const object = this.memory.getObject(ref);
                if (typeof object !== "bigint") {
                    throw new Error(`Expected a BigInt, but got ${typeof object}`);
                }
                if (signed) {
                    return object;
                }
                else {
                    if (object < BigInt(0)) {
                        return BigInt(0);
                    }
                    return BigInt.asIntN(64, object);
                }
            },
            swjs_i64_to_bigint_slow: (lower, upper, signed) => {
                const value = BigInt.asUintN(32, BigInt(lower)) +
                    (BigInt.asUintN(32, BigInt(upper)) << BigInt(32));
                return this.memory.retain(signed
                    ? BigInt.asIntN(64, value)
                    : BigInt.asUintN(64, value));
            },
            swjs_unsafe_event_loop_yield: () => {
                throw new UnsafeEventLoopYield();
            },
            swjs_send_job_to_main_thread: (unowned_job) => {
                this.postMessageToMainThread({
                    type: "job",
                    data: unowned_job,
                });
            },
            swjs_listen_message_from_main_thread: () => {
                const threadChannel = this.options.threadChannel;
                if (!(threadChannel &&
                    "listenMessageFromMainThread" in threadChannel)) {
                    throw new Error("listenMessageFromMainThread is not set in options given to SwiftRuntime. Please set it to listen to wake events from the main thread.");
                }
                const broker = getMessageBroker(threadChannel);
                threadChannel.listenMessageFromMainThread((message) => {
                    switch (message.type) {
                        case "wake":
                            this.exports.swjs_wake_worker_thread();
                            break;
                        case "request": {
                            broker.onReceivingRequest(message);
                            break;
                        }
                        case "response": {
                            broker.onReceivingResponse(message);
                            break;
                        }
                        default: {
                            const unknownMessage = message;
                            throw new Error(`Unknown message type: ${unknownMessage}`);
                        }
                    }
                });
            },
            swjs_wake_up_worker_thread: (tid) => {
                this.postMessageToWorkerThread(tid, { type: "wake" });
            },
            swjs_listen_message_from_worker_thread: (tid) => {
                const threadChannel = this.options.threadChannel;
                if (!(threadChannel &&
                    "listenMessageFromWorkerThread" in threadChannel)) {
                    throw new Error("listenMessageFromWorkerThread is not set in options given to SwiftRuntime. Please set it to listen to jobs from worker threads.");
                }
                const broker = getMessageBroker(threadChannel);
                threadChannel.listenMessageFromWorkerThread(tid, (message) => {
                    switch (message.type) {
                        case "job":
                            this.exports.swjs_enqueue_main_job_from_worker(message.data);
                            break;
                        case "request": {
                            broker.onReceivingRequest(message);
                            break;
                        }
                        case "response": {
                            broker.onReceivingResponse(message);
                            break;
                        }
                        default: {
                            const unknownMessage = message;
                            throw new Error(`Unknown message type: ${unknownMessage}`);
                        }
                    }
                });
            },
            swjs_terminate_worker_thread: (tid) => {
                var _a;
                const threadChannel = this.options.threadChannel;
                if (threadChannel && "terminateWorkerThread" in threadChannel) {
                    (_a = threadChannel.terminateWorkerThread) === null || _a === void 0 ? void 0 : _a.call(threadChannel, tid);
                } // Otherwise, just ignore the termination request
            },
            swjs_get_worker_thread_id: () => {
                // Main thread's tid is always -1
                return this.tid || -1;
            },
            swjs_request_sending_object: (sending_object, transferring_objects, transferring_objects_count, object_source_tid, sending_context) => {
                var _a;
                if (!this.options.threadChannel) {
                    throw new Error("threadChannel is not set in options given to SwiftRuntime. Please set it to request transferring objects.");
                }
                const broker = getMessageBroker(this.options.threadChannel);
                const transferringObjects = decodeObjectRefs(transferring_objects, transferring_objects_count, this.getDataView());
                broker.request({
                    type: "request",
                    data: {
                        sourceTid: (_a = this.tid) !== null && _a !== void 0 ? _a : MAIN_THREAD_TID,
                        targetTid: object_source_tid,
                        context: sending_context,
                        request: {
                            method: "send",
                            parameters: [
                                sending_object,
                                transferringObjects,
                                sending_context,
                            ],
                        },
                    },
                });
            },
            swjs_request_sending_objects: (sending_objects, sending_objects_count, transferring_objects, transferring_objects_count, object_source_tid, sending_context) => {
                var _a;
                if (!this.options.threadChannel) {
                    throw new Error("threadChannel is not set in options given to SwiftRuntime. Please set it to request transferring objects.");
                }
                const broker = getMessageBroker(this.options.threadChannel);
                const dataView = this.getDataView();
                const sendingObjects = decodeObjectRefs(sending_objects, sending_objects_count, dataView);
                const transferringObjects = decodeObjectRefs(transferring_objects, transferring_objects_count, dataView);
                broker.request({
                    type: "request",
                    data: {
                        sourceTid: (_a = this.tid) !== null && _a !== void 0 ? _a : MAIN_THREAD_TID,
                        targetTid: object_source_tid,
                        context: sending_context,
                        request: {
                            method: "sendObjects",
                            parameters: [
                                sendingObjects,
                                transferringObjects,
                                sending_context,
                            ],
                        },
                    },
                });
            },
            swjs_request_remote_jsobject_body: (object_source_tid, invocation_context) => {
                var _a;
                if (!this.options.threadChannel) {
                    throw new Error("threadChannel is not set in options given to SwiftRuntime. Please set it to request remote JSObject access.");
                }
                const broker = getMessageBroker(this.options.threadChannel);
                broker.request({
                    type: "request",
                    data: {
                        sourceTid: (_a = this.tid) !== null && _a !== void 0 ? _a : MAIN_THREAD_TID,
                        targetTid: object_source_tid,
                        context: invocation_context,
                        request: {
                            method: "invokeRemoteJSObjectBody",
                            parameters: [invocation_context],
                        },
                    },
                });
            },
        });
    }
    postMessageToMainThread(message, transfer = []) {
        const threadChannel = this.options.threadChannel;
        if (!(threadChannel && "postMessageToMainThread" in threadChannel)) {
            throw new Error("postMessageToMainThread is not set in options given to SwiftRuntime. Please set it to send messages to the main thread.");
        }
        threadChannel.postMessageToMainThread(message, transfer);
    }
    postMessageToWorkerThread(tid, message, transfer = []) {
        const threadChannel = this.options.threadChannel;
        if (!(threadChannel && "postMessageToWorkerThread" in threadChannel)) {
            throw new Error("postMessageToWorkerThread is not set in options given to SwiftRuntime. Please set it to send messages to worker threads.");
        }
        threadChannel.postMessageToWorkerThread(tid, message, transfer);
    }
}
/// This error is thrown when yielding event loop control from `swift_task_asyncMainDrainQueue`
/// to JavaScript. This is usually thrown when:
/// - The entry point of the Swift program is `func main() async`
/// - The Swift Concurrency's global executor is hooked by `JavaScriptEventLoop.installGlobalExecutor()`
/// - Calling exported `main` or `__main_argc_argv` function from JavaScript
///
/// This exception must be caught by the caller of the exported function and the caller should
/// catch this exception and just ignore it.
///
/// FAQ: Why this error is thrown?
/// This error is thrown to unwind the call stack of the Swift program and return the control to
/// the JavaScript side. Otherwise, the `swift_task_asyncMainDrainQueue` ends up with `abort()`
/// because the event loop expects `exit()` call before the end of the event loop.
class UnsafeEventLoopYield extends Error {
}
/// Thrown by the default `swjs_proc_exit` import when the Swift program exits
/// without a WASI implementation (see `WASIShim`). A host can
/// replace the import to handle the exit itself, such as with `process.exit`.
class ProcessExit extends Error {
    constructor(code) {
        super(`Process exited with code ${code}`);
        this.code = code;
    }
}

export { ProcessExit, SwiftRuntime };
