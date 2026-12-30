#include <stdint.h>
#include "_CJavaScriptKit.h"
#include "WasmGlobalMacros.h"
#if __wasm32__
# ifndef __wasi__
# if __has_include("malloc.h")
#  include <malloc.h>
# endif
extern void *malloc(size_t size);
extern void free(void *ptr);
extern void *memset (void *, int, size_t);
extern void *memcpy (void *__restrict, const void *__restrict, size_t);
# else
#  include <stdlib.h>
#  include <stdbool.h>

# endif
/// The compatibility runtime library version.
/// Notes: If you change any interface of runtime library, please increment
/// this and `SwiftRuntime.version` in `./Runtime/src/index.ts`.
__attribute__((export_name("swjs_library_version")))
int swjs_library_version(void) {
    return 710;
}

WASM_GLOBAL_DEFINE_STORAGE(_swift_js_exception, i32)
WASM_EXPORT_NAME(_swift_js_exception, _swift_js_exception)
#endif

int swjs_get_worker_thread_id_cached(void) {
    _Thread_local static int tid = 0;
    if (tid == 0) {
        tid = swjs_get_worker_thread_id();
    }
    return tid;
}
