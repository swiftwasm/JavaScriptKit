export type Direction = "up" | "down" | "left" | "right";

export function move(direction: Direction): void;

export function setAlignment(alignment: "start" | "end"): void;
export function getAlignment(): "start" | "end";

export interface Panel {
    side: "left" | "right";
    readonly direction: Direction;
}

export function createPanel(): Panel;
