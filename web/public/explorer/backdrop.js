// The editor's backdrop: a copy of its text behind the transparent textarea, with each colored
// span as an element of its own. Where spans nest, the innermost one colors the text.

import { spanBounds, spanKey } from "./stages.js";
import { colorClass } from "./rows.js";

/**
 * @param {string} text - the editor's text.
 * @param {number} base - where the spans' snippet starts in `text`.
 * @param {Map<string, number>} colors
 * @param {(span: string, lo: number, hi: number) => boolean} picked - whether a run of the span,
 * from `lo` to `hi` in the snippet, is part of the picked chain.
 * @returns {Array<Node>} the backdrop's contents.
 */
export function backdropRuns(text, base, colors, picked) {
    /** @type {Array<string | null>} */
    const owners = new Array(text.length).fill(null);
    const widest = [...colors.keys()].map(spanBounds);
    widest.sort((a, b) => (b[1] - b[0]) - (a[1] - a[0]));
    for (const [lo, hi] of widest) {
        const from = Math.min(lo + base, text.length);
        owners.fill(spanKey({ lo, hi }), from, Math.min(hi + base, text.length));
    }

    /** @type {Array<Node>} */
    const runs = [];
    let start = 0;
    for (let index = 1; index <= text.length; index += 1) {
        if (index < text.length && owners[index] === owners[start]) continue;
        const owner = owners[start];
        const piece = text.slice(start, index);
        if (owner === null) {
            runs.push(document.createTextNode(piece));
        } else {
            const run = document.createElement("span");
            run.textContent = piece;
            run.className = colorClass(colors, owner);
            if (picked(owner, start - base, index - base)) run.classList.add("on");
            runs.push(run);
        }
        start = index;
    }
    // ? A trailing newline needs a character after it to take up its line.
    runs.push(document.createTextNode(" "));
    return runs;
}
