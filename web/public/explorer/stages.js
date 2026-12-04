// The explorer's stages as data: the graph of AST nodes and instructions (see `graph.js`), the
// rows each stage's column shows, and the color of every span an instruction has.
//
// The graph joins an AST node to the ZIR instructions with its span, a ZIR instruction to the AIR
// instructions analysis appended for it, an AIR instruction to the MIR the backend generated from
// it, and a MIR instruction to the assembly it lowers to.

/** @typedef {import("../repl.js").Outline} Outline */
/** @typedef {import("../repl.js").AstNode} AstNode */
/** @typedef {import("../repl.js").LoweredFunction} LoweredFunction */
/** @typedef {import("../repl.js").Span} Span */

/** @typedef {"ast" | "zir" | "air" | "mir" | "assembly"} StageName */

/**
 * The stages, in the order the compiler goes through them.
 * @type {Array<StageName>}
 */
export const STAGES = ["ast", "zir", "air", "mir", "assembly"];

/**
 * An AST node or an instruction.
 * @typedef {object} StageNode
 * @property {StageName} stage
 * @property {Array<string>} parents - the nodes of the stage before it was made from.
 * @property {string | null} span - its source range (see `spanKey`).
 * @property {string} text - how the explanation shows it.
 * @property {string | null} name - its AIR tag or assembly mnemonic, which name its note.
 */

/**
 * One row of a stage's column.
 * @typedef {object} StageRow
 * @property {"node" | "function" | "label"} kind - a node, a function's name, or a label inside
 * a function.
 * @property {string} text
 * @property {string | null} node - the node a `node` row shows.
 * @property {string | null} span
 * @property {number} depth - how far the row is indented.
 * @property {Array<boolean>} trail - for a syntax node, whether each of its ancestors below a
 * root is the last of its siblings.
 * @property {boolean} last - for a syntax node, whether it is the last of its siblings.
 * @property {boolean} outside - whether the backend added it around the function's body.
 * @property {string} detail - for a syntax node, its source.
 */

/**
 * @typedef {object} Stages
 * @property {Map<string, StageNode>} nodes
 * @property {Record<StageName, Array<StageRow>>} rows
 * @property {Map<string, number>} colors - the color of each span an instruction has.
 */

/** How many colors the spans cycle through. */
const SPAN_COLORS = 8;

/**
 * @overload
 * @param {Span} span
 * @returns {string}
 */
/**
 * @overload
 * @param {Span | null} span
 * @returns {string | null}
 */
/**
 * @param {Span | null} span
 * @returns {string | null}
 */
export function spanKey(span) {
    return span === null ? null : `${span.lo}:${span.hi}`;
}

/**
 * @param {string} key
 * @returns {[number, number]}
 */
export function spanBounds(key) {
    const [lo, hi] = key.split(":").map(Number);
    return [lo, hi];
}

/**
 * @param {Map<string, number>} colors
 * @param {number} offset
 * @returns {string | null} the narrowest colored span containing `offset`.
 */
export function innermostSpan(colors, offset) {
    let best = null;
    let width = Infinity;
    for (const key of colors.keys()) {
        const [lo, hi] = spanBounds(key);
        if (lo <= offset && offset < hi && hi - lo < width) {
            best = key;
            width = hi - lo;
        }
    }
    return best;
}

/**
 * @param {Map<string, StageNode>} nodes
 * @param {string} span
 * @returns {Array<string>} the nodes with `span`.
 */
export function nodesAt(nodes, span) {
    return [...nodes].filter(([, node]) => node.span === span).map(([id]) => id);
}

/**
 * @param {Partial<StageRow>} fields
 * @returns {StageRow}
 */
function row(fields) {
    return {
        kind: "node",
        text: "",
        node: null,
        span: null,
        depth: 0,
        trail: [],
        last: false,
        outside: false,
        detail: "",
        ...fields,
    };
}

/**
 * Gives each span a color, in source order with the wider of two spans at one start first, so
 * neighbors differ.
 * @param {Iterable<string>} spans
 * @returns {Map<string, number>}
 */
function colorSpans(spans) {
    const ordered = [...new Set(spans)].map(spanBounds);
    ordered.sort((a, b) => a[0] - b[0] || b[1] - a[1]);
    return new Map(ordered.map(([lo, hi], index) => [spanKey({ lo, hi }), index % SPAN_COLORS]));
}

/**
 * @param {Outline | null} outline
 * @param {Map<string, StageNode>} nodes
 * @returns {Array<StageRow>} the syntax tree's rows, in preorder.
 */
function syntaxRows(outline, nodes) {
    /** @type {Array<StageRow>} */
    const rows = [];
    const source = outline?.source ?? "";
    /** @type {Array<{ node: AstNode, depth: number, last: boolean, trail: Array<boolean> }>} */
    const pending = [...(outline?.ast ?? [])].reverse().map((node, index) => {
        return { node, depth: 0, last: index === 0, trail: [] };
    });
    for (let entry = pending.pop(); entry !== undefined; entry = pending.pop()) {
        const { node, depth, last, trail } = entry;
        const id = `ast:${node.id}`;
        const span = spanKey(node);
        const detail = source.slice(node.lo, node.hi);
        nodes.set(id, { stage: "ast", parents: [], span, text: node.label, name: null });
        rows.push(row({ text: node.label, node: id, span, depth, trail, last, detail }));

        const childTrail = depth >= 1 ? [...trail, last] : [];
        const lastIndex = node.children.length - 1;
        for (let index = lastIndex; index >= 0; index -= 1) {
            const child = node.children[index];
            const childLast = index === lastIndex;
            pending.push({ node: child, depth: depth + 1, last: childLast, trail: childTrail });
        }
    }
    return rows;
}

/**
 * Builds the graph and the rows of every stage from the outline and the functions the backend
 * compiled. A node that only tells the debugger something gets a row only with `debug`.
 * @param {Outline | null} outline
 * @param {Array<LoweredFunction>} functions
 * @param {boolean} debug
 * @returns {Stages}
 */
export function buildStages(outline, functions, debug) {
    /** @type {Map<string, StageNode>} */
    const nodes = new Map();
    /** @type {Record<StageName, Array<StageRow>>} */
    const rows = { ast: syntaxRows(outline, nodes), zir: [], air: [], mir: [], assembly: [] };

    /** @type {Map<string, Array<string>>} */
    const syntaxBySpan = new Map();
    for (const [id, node] of nodes) {
        if (node.span === null) continue;
        syntaxBySpan.set(node.span, [...(syntaxBySpan.get(node.span) ?? []), id]);
    }

    for (const instruction of outline?.zir ?? []) {
        const { lo, hi } = instruction;
        const span = lo === undefined || hi === undefined ? null : spanKey({ lo, hi });
        const id = `zir:${instruction.id}`;
        const parents = span === null ? [] : (syntaxBySpan.get(span) ?? []);
        nodes.set(id, { stage: "zir", parents, span, text: instruction.text, name: null });
        if (instruction.debug && !debug) continue;
        rows.zir.push(row({ text: instruction.text, node: id, span }));
    }

    functions.forEach((fn, fnIndex) => {
        for (const stage of /** @type {Array<StageName>} */ (["air", "mir", "assembly"])) {
            rows[stage].push(row({ kind: "function", text: `${fn.name}:` }));
        }

        for (const instruction of fn.air) {
            const { text, depth } = instruction;
            if (instruction.id === null) {
                rows.air.push(row({ kind: "label", text, depth }));
                continue;
            }
            const id = `air:${fnIndex}:${instruction.id}`;
            const span = spanKey(instruction.span);
            const parents = instruction.zir === null ? [] : [`zir:${instruction.zir}`];
            nodes.set(id, { stage: "air", parents, span, text, name: instruction.tag });
            if (instruction.debug && !debug) continue;
            rows.air.push(row({ text, node: id, span, depth }));
        }

        for (const instruction of fn.mir) {
            const id = `mir:${fnIndex}:${instruction.id}`;
            const span = spanKey(instruction.span);
            const parents = instruction.air === null ? [] : [`air:${fnIndex}:${instruction.air}`];
            // ? One MIR instruction can print as several lines, which arrive as rows of one id.
            const before = nodes.get(id)?.text;
            const text = before === undefined ? instruction.text : `${before}\n${instruction.text}`;
            nodes.set(id, { stage: "mir", parents, span, text, name: null });
            if (instruction.debug && !debug) continue;
            const outside = instruction.air === null;
            rows.mir.push(row({ text: instruction.text, node: id, span, outside }));
        }

        fn.assembly.forEach((instruction, index) => {
            const { text, mnemonic } = instruction;
            if (instruction.mir === null) {
                rows.assembly.push(row({ kind: "label", text }));
                return;
            }
            const id = `assembly:${fnIndex}:${index}`;
            const mir = `mir:${fnIndex}:${instruction.mir}`;
            const span = spanKey(instruction.span);
            nodes.set(id, { stage: "assembly", parents: [mir], span, text, name: mnemonic });
            const outside = (nodes.get(mir)?.parents.length ?? 0) === 0;
            rows.assembly.push(row({ text, node: id, span, depth: 1, outside }));
        });
    });

    /** @type {Array<string>} */
    const spans = [];
    for (const node of nodes.values()) {
        const instruction = node.stage === "zir" || node.stage === "air";
        if (instruction && node.span !== null) spans.push(node.span);
    }
    return { nodes, rows, colors: colorSpans(spans) };
}
