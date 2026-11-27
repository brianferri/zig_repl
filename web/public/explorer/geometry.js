// Plane geometry for the explorer's drawings, in px with y growing downward: curves between
// points, shapes laid along them, and the SVG path data that draws a shape.

/**
 * @typedef {object} Point
 * @property {number} x
 * @property {number} y
 */

/**
 * A cubic Bezier curve.
 * @typedef {object} Cubic
 * @property {Point} start
 * @property {Point} control1
 * @property {Point} control2
 * @property {Point} end
 */

/**
 * An axis-aligned box.
 * @typedef {object} Box
 * @property {number} left
 * @property {number} top
 * @property {number} width
 * @property {number} height
 */

/**
 * The curve from `from` to `to` that leaves and arrives level, bending halfway across, the way
 * a row on the left joins a row on the right.
 * @param {Point} from
 * @param {Point} to
 * @returns {Cubic}
 */
export function levelCurve(from, to) {
    const middle = (from.x + to.x) / 2;
    return {
        start: from,
        control1: { x: middle, y: from.y },
        control2: { x: middle, y: to.y },
        end: to,
    };
}

/**
 * @param {Cubic} curve
 * @param {number} dy
 * @returns {Cubic} `curve` moved down by `dy`.
 */
export function shifted(curve, dy) {
    /** @param {Point} point */
    const move = (point) => ({ x: point.x, y: point.y + dy });
    return {
        start: move(curve.start),
        control1: move(curve.control1),
        control2: move(curve.control2),
        end: move(curve.end),
    };
}

/**
 * @param {Cubic} curve
 * @returns {Cubic} `curve` traced from its end to its start.
 */
export function reversed(curve) {
    return {
        start: curve.end,
        control1: curve.control2,
        control2: curve.control1,
        end: curve.start,
    };
}

/** @param {Point} point */
function coordinates(point) {
    return `${point.x} ${point.y}`;
}

/**
 * @param {Cubic} curve
 * @returns {string} the path command drawing `curve` from wherever the path stands.
 */
function cubicTo(curve) {
    const points = [curve.control1, curve.control2, curve.end].map(coordinates);
    return `C${points.join(" ")}`;
}

/**
 * The band `thickness` tall laid along `curve`: its top edge is the curve moved up by half the
 * thickness, its bottom edge the curve moved down by as much.
 * @param {Cubic} curve
 * @param {number} thickness
 * @returns {string} the SVG path data of the band's outline.
 */
export function band(curve, thickness) {
    const top = shifted(curve, -thickness / 2);
    const bottom = reversed(shifted(curve, thickness / 2));
    const along = `M${coordinates(top.start)} ${cubicTo(top)}`;
    const back = `L${coordinates(bottom.start)} ${cubicTo(bottom)}`;
    return `${along} ${back} Z`;
}

/**
 * The box drawing the axis-aligned segment from `from` to `to`, `thickness` wide.
 * @param {Point} from
 * @param {Point} to
 * @param {number} thickness
 * @returns {Box}
 */
export function segment(from, to, thickness) {
    return {
        left: Math.min(from.x, to.x),
        top: Math.min(from.y, to.y),
        width: Math.max(Math.abs(to.x - from.x), thickness),
        height: Math.max(Math.abs(to.y - from.y), thickness),
    };
}
