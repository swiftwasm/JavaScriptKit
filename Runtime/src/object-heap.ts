import { globalVariable } from "./find-global.js";
import { ref } from "./types.js";

const SLOT_BITS = 24;
const SLOT_MASK = (1 << SLOT_BITS) - 1;
const GEN_MASK = (1 << (32 - SLOT_BITS)) - 1;

const UNDEFINED = 2;
const NULL = 3;
const TRUE = 4;
const FALSE = 5;
const isConstant = (reference: ref) =>
    reference >= UNDEFINED && reference <= FALSE;

export class JSObjectSpace {
    private _values: (any | undefined)[];
    private _stateBySlot: number[];
    private _freeSlotStack: number[];

    constructor() {
        this._values = [];
        this._stateBySlot = [];
        this._freeSlotStack = [];

        // Note: 0 is preserved for invalid references, 1 is preserved for globalThis
        this._values[0] = undefined;
        this._values[1] = globalVariable;
        this._stateBySlot[1] = 1; // gen=0, rc=1

        // Each of these values always has the same reference. `JSValue` in Swift relies on it.
        for (const value of [undefined, null, true, false]) {
            this._stateBySlot[this._values.length] = 1;
            this._values.push(value);
        }
    }

    // Returns a reference to a new slot, even when another slot holds `value`.
    retain(value: any) {
        if (value === undefined) return UNDEFINED;
        if (value === null) return NULL;
        if (value === true) return TRUE;
        if (value === false) return FALSE;

        let newSlot: number;
        let state: number;
        if (this._freeSlotStack.length > 0) {
            newSlot = this._freeSlotStack.pop()!;
            const gen = this._stateBySlot[newSlot]! >>> SLOT_BITS;
            state = ((gen << SLOT_BITS) | 1) >>> 0;
        } else {
            newSlot = this._values.length;
            if (newSlot > SLOT_MASK) {
                throw new RangeError(
                    `Reference slot overflow: ${newSlot} exceeds ${SLOT_MASK}`,
                );
            }
            state = 1;
        }

        this._stateBySlot[newSlot] = state;
        this._values[newSlot] = value;
        return ((state & ~SLOT_MASK) | newSlot) >>> 0;
    }

    retainByRef(reference: ref) {
        if (isConstant(reference)) return reference;
        const state = this._getValidatedSlotState(reference);
        const slot = reference & SLOT_MASK;
        const nextState = (state + 1) >>> 0;
        if ((nextState & SLOT_MASK) === 0) {
            throw new RangeError(`Reference count overflow at slot ${slot}`);
        }
        this._stateBySlot[slot] = nextState;
        return reference;
    }

    release(reference: ref) {
        if (isConstant(reference)) return;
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

    getObject(reference: ref) {
        this._getValidatedSlotState(reference);
        return this._values[reference & SLOT_MASK];
    }

    // Returns the packed state for the slot, after validating the reference.
    private _getValidatedSlotState(reference: ref): number {
        const slot = reference & SLOT_MASK;
        if (slot === 0)
            throw new ReferenceError(
                `Attempted to use invalid reference ${reference}`,
            );
        const state = this._stateBySlot[slot];
        if (state === undefined || (state & SLOT_MASK) === 0) {
            throw new ReferenceError(
                `Attempted to use invalid reference ${reference}`,
            );
        }
        if (state >>> SLOT_BITS !== reference >>> SLOT_BITS) {
            throw new ReferenceError(
                `Attempted to use stale reference ${reference}`,
            );
        }
        return state;
    }
}
