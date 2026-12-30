export type ref = number;
export type pointer = number;
export type bool = number;

export interface ExportedFunctions {
    swjs_library_version(): number;
    swjs_enqueue_main_job_from_worker(unowned_job: number): void;
    swjs_wake_worker_thread(): void;
    swjs_receive_response(object: ref, transferring: pointer): void;
    swjs_receive_error(error: ref, context: number): void;
    swjs_invoke_remote_jsobject_body(context: pointer): number;
}

export function assertNever(x: never, message: string) {
    throw new Error(message);
}

export const MAIN_THREAD_TID = -1;
