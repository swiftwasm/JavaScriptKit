export enum Direction {
    Down = -1,
    None,
    Up,
}

export enum Permission {
    Read = 1 << 0,
    Write = 1 << 1,
    ReadWrite = Read | Write,
}

export enum KeyCode {
    Left = 0x25,
    Up,
}

export function move(direction: Direction): Permission;
