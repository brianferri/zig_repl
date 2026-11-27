// The elements of a stage's column: one button per row, indented by its depth. A syntax node's
// row draws the tree's shape with guide lines: a trunk down from each ancestor with later
// siblings, and an elbow into the node itself.

import { segment } from "./geometry.js";

/** @typedef {import("./stages.js").StageRow} StageRow */
/** @typedef {import("./geometry.js").Point} Point */

/** The height of a row, in px (see `.stage-row`). */
export const ROW_PITCH = 24;
/** How far each level of depth indents a row, in px. */
const INDENT = 16;
/** The padding before a row's text, in px. */
const PADDING = 8;
/** How far right of a level's indent its trunk runs, in px. */
const TRUNK_OFFSET = 2;
/** The length of the elbow from a trunk into its node, in px. */
const ELBOW = 10;

/**
 * @param {Map<string, number>} colors
 * @param {string | null} span
 * @returns {string} the class coloring `span`.
 */
export function colorClass(colors, span) {
    const color = span === null ? undefined : colors.get(span);
    return color === undefined ? "uncolored" : `span-color-${color}`;
}

/**
 * @param {HTMLElement} row
 * @param {Point} from
 * @param {Point} to
 */
function guide(row, from, to) {
    const box = segment(from, to, 1);
    const line = document.createElement("span");
    line.className = "guide";
    Object.assign(line.style, {
        left: `${box.left}px`,
        top: `${box.top}px`,
        width: `${box.width}px`,
        height: `${box.height}px`,
    });
    row.appendChild(line);
}

/**
 * @param {HTMLElement} element
 * @param {StageRow} row
 */
function drawTree(element, row) {
    /** @param {number} level */
    const trunk = (level) => PADDING + TRUNK_OFFSET + (level - 1) * INDENT;
    const middle = ROW_PITCH / 2;
    row.trail.forEach((ancestorLast, index) => {
        const x = trunk(index + 1);
        if (!ancestorLast) guide(element, { x, y: 0 }, { x, y: ROW_PITCH });
    });
    if (row.depth >= 1) {
        const x = trunk(row.depth);
        guide(element, { x, y: 0 }, { x, y: row.last ? middle : ROW_PITCH });
        guide(element, { x, y: middle }, { x: x + ELBOW, y: middle });
    }
}

/**
 * @param {StageRow} row
 * @param {boolean} tree - whether the row is a syntax node, drawn as part of the tree.
 * @param {Map<string, number>} colors
 * @returns {HTMLButtonElement}
 */
export function rowElement(row, tree, colors) {
    const element = document.createElement("button");
    element.type = "button";
    element.className = "stage-row";
    element.style.paddingLeft = `${PADDING + row.depth * INDENT}px`;
    if (row.kind !== "node") element.classList.add(row.kind);
    if (row.outside) element.classList.add("outside");

    if (tree) {
        drawTree(element, row);
        const pill = document.createElement("span");
        pill.className = `pill ${colorClass(colors, row.span)}`;
        pill.textContent = row.text;
        const snippet = document.createElement("span");
        snippet.className = "snippet";
        snippet.textContent = ` ${row.detail.split("\n")[0]}`;
        element.append(pill, snippet);
        element.title = `${row.text}: ${row.detail}`;
    } else {
        if (row.kind === "node") element.classList.add(colorClass(colors, row.span));
        element.textContent = row.text;
        element.title = row.text;
    }
    return element;
}
