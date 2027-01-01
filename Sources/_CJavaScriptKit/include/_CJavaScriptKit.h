#ifndef _CJavaScriptKit_h
#define _CJavaScriptKit_h

#if __has_include("stdlib.h")
#include <stdlib.h>
#else
#include <stddef.h>
#endif
#include <stdbool.h>
#include <stdint.h>
#include <ptrcheck.h>
#include <lifetimebound.h>

/// `JavaScriptObjectRef` represents JavaScript object reference that is referenced by Swift side.
/// This value is an address of `SwiftRuntimeHeap`.
typedef unsigned int JavaScriptObjectRef;
/// `JavaScriptHostFuncRef` represents Swift closure that is referenced by JavaScript side.
/// This value is produced by `JSClosure`.
typedef uintptr_t JavaScriptHostFuncRef;

/// `JavaScriptValueKind` represents the kind of JavaScript primitive value.
typedef enum __attribute__((enum_extensibility(closed))) {
  JavaScriptValueKindBoolean = 0,
  JavaScriptValueKindString = 1,
  JavaScriptValueKindNumber = 2,
  JavaScriptValueKindObject = 3,
  JavaScriptValueKindNull = 4,
  JavaScriptValueKindUndefined = 5,
  JavaScriptValueKindSymbol = 7,
  JavaScriptValueKindBigInt = 8,
} JavaScriptValueKind;

typedef unsigned JavaScriptPayload1;
typedef double JavaScriptPayload2;

/// `RawJSValue` is abstract representation of JavaScript primitive value.
///
/// For boolean value:
///    payload1: 1 or 0
///    payload2: 0
///
/// For string value:
///    payload1: `JavaScriptObjectRef` of string
///    payload2: 0
///
/// For number value:
///    payload1: 0
///    payload2: double number
///
/// For object value:
///    payload1: `JavaScriptObjectRef`
///    payload2: 0
/// For null value:
///    payload1: 0
///    payload2: 0
///
/// For undefined value:
///    payload1: 0
///    payload2: 0
///
/// For function value:
///    payload1: the target `JavaScriptHostFuncRef`
///    payload2: 0
///
/// For symbol and bigint values:
///    payload1: `JavaScriptObjectRef`
///    payload2: 0
///
typedef struct {
  JavaScriptValueKind kind;
  JavaScriptPayload1 payload1;
  JavaScriptPayload2 payload2;
} RawJSValue;

#if __wasm32__
# define IMPORT_JS_FUNCTION(name, returns, args) \
__attribute__((__import_module__("javascript_kit"), __import_name__(#name))) extern returns name args;
#else
# define IMPORT_JS_FUNCTION(name, returns, args) \
  static inline returns name args { \
    abort(); \
  }
#endif

/// Creates a JavaScript thunk function that calls Swift side closure.
/// See also comments on JSFunction.swift
///
/// @param host_func_id The target Swift side function called by the created thunk function.
/// @param line The line where the function is created. Will be used for diagnostics
/// @param file The file name where the function is created. Will be used for diagnostics
/// @returns A reference to the newly-created JavaScript thunk function
IMPORT_JS_FUNCTION(swjs_create_function, JavaScriptObjectRef, (const JavaScriptHostFuncRef host_func_id,
                                                               unsigned int line,
                                                               JavaScriptObjectRef file))

/// Creates a oneshot JavaScript thunk function that calls Swift side closure.
///
/// @param host_func_id The target Swift side function called by the created thunk function.
/// @param line The line where the function is created. Will be used for diagnostics
/// @param file The file name where the function is created. Will be used for diagnostics
/// @returns A reference to the newly-created JavaScript thunk function
IMPORT_JS_FUNCTION(swjs_create_oneshot_function, JavaScriptObjectRef, (const JavaScriptHostFuncRef host_func_id,
                                                                       unsigned int line,
                                                                       JavaScriptObjectRef file))

/// Instantiates a new `TypedArray` object with given elements
/// This is used to provide an efficient way to create `TypedArray`.
///
/// @param constructor The `TypedArray` constructor.
/// @param elements_ptr The elements to copy into the new typed array. May be NULL
///                     when `length` is 0 (Swift's `Array.baseAddress` is NULL for
///                     empty arrays). The pointee bytes are copied; the pointer
///                     does not escape the call.
/// @param length The number of elements at `elements_ptr`.
/// @param element_size The size in bytes of each element. Should match the byte
///                     width of `constructor`'s element type
///                     (`constructor.BYTES_PER_ELEMENT`). The JS side ignores this
///                     value; it exists so clang's bounds-safety analyzer can
///                     express the buffer size as `length * element_size`.
/// @returns A reference to the constructed typed array
IMPORT_JS_FUNCTION(swjs_create_typed_array, JavaScriptObjectRef, (const JavaScriptObjectRef constructor,
                                                                  const void * _Nullable __sized_by_or_null(length * element_size) __noescape elements_ptr,
                                                                  const int length,
                                                                  const int element_size))

/// Copies the byte contents of a typed array into a Swift side memory buffer.
///
/// @param ref A JavaScript typed array object.
/// @param buffer A Swift side buffer into which to copy the bytes.
IMPORT_JS_FUNCTION(swjs_load_typed_array, void, (const JavaScriptObjectRef ref, unsigned char * _Nonnull buffer))

/// Decrements reference count of `ref` retained by `SwiftRuntimeHeap` in JavaScript side.
///
/// @param ref The target JavaScript object.
IMPORT_JS_FUNCTION(swjs_release, void, (const JavaScriptObjectRef ref))

/// Ends the program with `code` when it runs without a WASI implementation.
/// The JavaScript side throws or stops the process, so this doesn't return.
///
/// @param code The exit code.
IMPORT_JS_FUNCTION(swjs_proc_exit, void, (const int code))

/// Decrements reference count of `ref` retained by `SwiftRuntimeHeap` in `object_tid` thread.
///
/// @param object_tid The TID of the thread that owns the target object.
/// @param ref The target JavaScript object.
IMPORT_JS_FUNCTION(swjs_release_remote, void, (int object_tid, const JavaScriptObjectRef ref))

/// Yields current program control by throwing `UnsafeEventLoopYield` JavaScript exception.
/// See note on `UnsafeEventLoopYield` for more details
///
/// @note This function never returns
IMPORT_JS_FUNCTION(swjs_unsafe_event_loop_yield, void, (void))

IMPORT_JS_FUNCTION(swjs_send_job_to_main_thread, void, (uintptr_t job))

IMPORT_JS_FUNCTION(swjs_listen_message_from_main_thread, void, (void))

IMPORT_JS_FUNCTION(swjs_wake_up_worker_thread, void, (int tid))

IMPORT_JS_FUNCTION(swjs_listen_message_from_worker_thread, void, (int tid))

IMPORT_JS_FUNCTION(swjs_terminate_worker_thread, void, (int tid))

IMPORT_JS_FUNCTION(swjs_get_worker_thread_id, int, (void))

#define SWJS_MAIN_THREAD_ID -1

int swjs_get_worker_thread_id_cached(void);

/// Requests sending a JavaScript object to another worker thread.
///
/// This must be called from the destination thread of the transfer.
IMPORT_JS_FUNCTION(swjs_request_sending_object, void, (JavaScriptObjectRef sending_object,
                                                       const JavaScriptObjectRef * _Nonnull transferring_objects,
                                                       int transferring_objects_count,
                                                       int object_source_tid,
                                                       void * _Nonnull sending_context))

IMPORT_JS_FUNCTION(swjs_request_sending_objects, void, (const JavaScriptObjectRef * _Nonnull sending_objects,
                                                       int sending_objects_count,
                                                       const JavaScriptObjectRef * _Nonnull transferring_objects,
                                                       int transferring_objects_count,
                                                       int object_source_tid,
                                                       void * _Nonnull sending_context))

/// Requests invoking a Swift closure associated with `invocation_context` on `object_source_tid`.
/// This must be called from a non-owner thread and will asynchronously notify completion.
IMPORT_JS_FUNCTION(swjs_request_remote_jsobject_body, void, (int object_source_tid,
                                                             void * _Nonnull invocation_context))

#endif /* _CJavaScriptKit_h */
