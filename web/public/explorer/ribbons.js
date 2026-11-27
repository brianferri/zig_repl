// The ribbons in the gutter between two stages: a band laid along the level curve from the middle
// of a row on the left to the middle of a row on the right.

import { band, levelCurve } from "./geometry.js";
import { ROW_PITCH } from "./rows.js";

/** The width of a gutter, in px (see `#stages-grid`). */
export const RIBBON_WIDTH = 56;
/** How thick a ribbon is, in px. */
const RIBBON_THICKNESS = 10;

const SVG = "http://www.w3.org/2000/svg";

/**
 * A ribbon from row `from` of the left stage to row `to` of the right one.
 * @typedef {object} Ribbon
 * @property {number} from
 * @property {number} to
 * @property {string} className - its color (see `colorClass`).
 */

/** @param {number} row */
function middle(row) {
    return row * ROW_PITCH + ROW_PITCH / 2;
}

/**
 * @param {Array<Ribbon>} ribbons
 * @param {number} height - in rows.
 * @returns {{ svg: SVGSVGElement, paths: Array<SVGPathElement> }} the gutter's drawing, and the
 * path of each ribbon in order.
 */
export function ribbonsElement(ribbons, height) {
    const svg = document.createElementNS(SVG, "svg");
    svg.setAttribute("aria-hidden", "true");
    svg.setAttribute("width", String(RIBBON_WIDTH));
    svg.setAttribute("height", String(height * ROW_PITCH));
    const paths = ribbons.map((ribbon) => {
        const from = { x: 0, y: middle(ribbon.from) };
        const to = { x: RIBBON_WIDTH, y: middle(ribbon.to) };
        const curve = levelCurve(from, to);
        const path = document.createElementNS(SVG, "path");
        path.setAttribute("d", band(curve, RIBBON_THICKNESS));
        path.setAttribute("class", ribbon.className);
        svg.appendChild(path);
        return path;
    });
    return { svg, paths };
}
