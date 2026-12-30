// @ts-check
// Reads xfail.txt and rejected.txt, and says what should happen to a combination.

import { readFileSync } from "node:fs";

/** @typedef {{ position: string, type: string, declaration: string, support: string[] }} Combination */

/** @param {string} pattern A name in which `*` stands for any text. */
function matcher(pattern) {
    const parts = pattern.split("*").map((part) => part.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
    return new RegExp(`^${parts.join(".*")}$`);
}

/** @param {string} name A file in this directory. */
function readList(name) {
    const lines = readFileSync(new URL(name, import.meta.url), "utf8").split("\n");
    return lines.flatMap((line, index) => {
        if (line.trim() === "" || line.startsWith("#")) return [];
        const location = `${name}:${index + 1}`;
        const [position, type, ...rest] = line.trim().split(/\s+/);
        if (!type || rest.length)
            throw new Error(`${location}: expected a position and a type, found "${line}"`);
        return [{ line, location, position: matcher(position), type: matcher(type) }];
    });
}

export class Expectations {
    #rejected = readList("rejected.txt");
    #xfail = readList("xfail.txt");

    /**
     * The status a combination should have, and the line that says so.
     * @param {Combination} combination
     * @returns {{ status: "supported" | "rejected" | "broken", location?: string }}
     */
    of({ position, type }) {
        const matches = (/** @type {{ position: RegExp, type: RegExp }} */ entry) =>
            entry.position.test(position) && entry.type.test(type);
        const rejected = this.#rejected.find(matches);
        if (rejected) return { status: "rejected", location: rejected.location };
        const xfail = this.#xfail.find(matches);
        if (xfail) return { status: "broken", location: xfail.location };
        return { status: "supported" };
    }

    /**
     * Lines that say nothing about any combination.
     * @param {Combination[]} combinations
     */
    unusedLines(combinations) {
        const notRejected = combinations.filter((combination) => this.of(combination).status !== "rejected");
        const isUnused =
            (/** @type {Combination[]} */ candidates) =>
            (/** @type {{ position: RegExp, type: RegExp }} */ entry) =>
                !candidates.some(
                    ({ position, type }) => entry.position.test(position) && entry.type.test(type),
                );
        const unused = [
            ...this.#rejected.filter(isUnused(combinations)),
            ...this.#xfail.filter(isUnused(notRejected)),
        ];
        return unused.map(({ location, line }) => `${location}: no combination matches "${line}"`);
    }
}
