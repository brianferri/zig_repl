// The explorer: the snippet in the editor and each stage the compiler takes it through, side by
// side (see `explorer/stages.js`). The syntax tree and the ZIR cover the whole snippet; AIR, MIR
// and assembly cover each function the backend compiles. A ribbon joins each row to the rows of
// the stage before it was made from, and every span an instruction has gets a color, shared by the
// instructions with that span and by its text in the editor.
//
// Pointing at a row, or clicking in the editor, picks a chain: up to the source the row came from
// and down to everything generated from it. The chain stays picked until another is, and the panel
// under the editor spells it out, with a note on each instruction it reaches.

import { element, requestSequence } from "./dom.js";
import { backdropRuns } from "./explorer/backdrop.js";
import { childrenByParent, reachable } from "./explorer/graph.js";
import { startNotes } from "./explorer/notes.js";
import { ribbonsElement } from "./explorer/ribbons.js";
import { colorClass, rowElement } from "./explorer/rows.js";
import { STAGES, buildStages, innermostSpan, nodesAt, spanBounds } from "./explorer/stages.js";

/** @typedef {import("./wasm.js").Binding} Binding */
/** @typedef {import("./wasm.js").Outline} Outline */
/** @typedef {import("./wasm.js").LoweredFunction} LoweredFunction */
/** @typedef {import("./explorer/stages.js").StageName} StageName */
/** @typedef {import("./explorer/stages.js").Stages} Stages */
/** @typedef {import("./explorer/ribbons.js").Ribbon} Ribbon */

/**
 * What the pointer picked: the nodes the chain starts from, and the span of the source it shows.
 * @typedef {object} Pick
 * @property {Array<string>} starts
 * @property {string | null} span
 */

/**
 * A row or a ribbon, and the nodes it shows: it is part of a chain that reaches all of them.
 * @typedef {object} Coupled
 * @property {Element} element
 * @property {Array<string>} nodes
 */

/** @type {Record<StageName, string>} */
const STAGE_TITLES = { ast: "AST", zir: "ZIR", air: "AIR", mir: "MIR", assembly: "assembly" };

/** How many lines of a stage the explanation shows. */
const EXPLANATION_LINES = 5;

/** How long the explorer waits after an edit before it outlines the snippet, in ms. */
const OUTLINE_IDLE = 150;
/** How long it waits before it lowers the snippet, a whole compile, in ms. */
const LOWERING_IDLE = 700;

/**
 * The characters the compiler trims off both ends of a snippet before it outlines, previews or
 * lowers it (see `outline` and `lower` in `src/drivers/wasm/Repl.zig`).
 */
const TRIMMED = " \t\r\n";

/**
 * @param {string} text
 * @returns {number} how many characters the compiler trims off the start of `text`; all of them
 *   when it is blank.
 */
function trimmedStart(text) {
    let start = 0;
    while (start < text.length && TRIMMED.includes(text[start])) start += 1;
    return start;
}

/**
 * @param {string} title
 * @param {Array<string>} texts
 * @returns {HTMLElement} one stage's line of the explanation.
 */
function explanationStage(title, texts) {
    const line = document.createElement("div");
    line.className = "explain-stage";
    const label = document.createElement("span");
    label.textContent = title;
    const shown = document.createElement("span");
    shown.className = "mono";
    const more = texts.length > EXPLANATION_LINES ? "\n..." : "";
    shown.textContent = texts.length === 0
        ? "-"
        : `${texts.slice(0, EXPLANATION_LINES).join("\n")}${more}`;
    line.append(label, shown);
    return line;
}

/**
 * Starts the explorer on the page's explorer view.
 * @param {Binding} binding
 * @returns {{ show: () => void }} what the page calls when the explorer comes on screen.
 */
export function startExplorer(binding) {
    const editor = element("editor", HTMLTextAreaElement);
    const backdrop = element("editor-backdrop", HTMLElement);
    const outResult = element("out-result", HTMLElement);
    const explainSource = element("explain-source", HTMLElement);
    const explainStages = element("explain-stages", HTMLElement);
    const explainNotes = element("explain-notes", HTMLElement);
    const status = element("lowering-status", HTMLElement);
    const showDebug = element("show-debug", HTMLInputElement);
    const lowerArch = element("lower-arch", HTMLSelectElement);
    const columns = STAGES.map((stage) => element(`out-${stage}`, HTMLElement));
    const counts = STAGES.map((stage) => element(`count-${stage}`, HTMLElement));
    const gutters = STAGES.slice(1).map((stage, index) => {
        return element(`ribbons-${STAGES[index]}-${stage}`, HTMLElement);
    });
    const notes = startNotes(binding.preview);

    /** The outline of the snippet in the editor, once it arrives. */
    /** @type {Outline | null} */
    let outlineShown = null;
    /** The functions the backend compiled from the snippet in the editor. */
    /** @type {Array<LoweredFunction>} */
    let functionsShown = [];
    /** How far the snippet the outline and the lowering address starts into `editor.value`. */
    let sourceBase = 0;
    /** @type {Pick | null} */
    let pick = null;

    // ? These hold the current render, which the pick is applied to.
    /** @type {Stages} */
    let stages = buildStages(null, [], false);
    /** @type {Map<string, Array<string>>} */
    let children = new Map();
    /** @type {Array<Coupled>} */
    let coupled = [];
    /** Starts an explanation; notes that arrive after a newer pick are dropped. */
    const startExplanation = requestSequence();

    /**
     * @param {Pick | null} picked
     */
    function setPick(picked) {
        pick = picked;
        applyPick();
    }

    function applyPick() {
        const reached = pick === null ? new Set() : reachable(stages.nodes, children, pick.starts);
        const picking = pick !== null;
        for (const { element: target, nodes } of coupled) {
            const on = picking && nodes.every((id) => reached.has(id));
            target.classList.toggle("on", on);
            target.classList.toggle("dim", picking && !on);
            // ? A ribbon paints over the ones before it, so the chain's go last.
            if (on && target instanceof SVGPathElement) target.parentNode?.appendChild(target);
        }
        renderBackdrop(reached);
        renderExplanation(reached);
    }

    /** @returns {[number, number]} the picked span's bounds, or an empty range at 0. */
    function pickSpanBounds() {
        return pick?.span == null ? [0, 0] : spanBounds(pick.span);
    }

    /** Scrolls the backdrop to where the editor is scrolled. */
    function scrollBackdrop() {
        backdrop.scrollTop = editor.scrollTop;
        backdrop.scrollLeft = editor.scrollLeft;
    }

    /**
     * @param {Set<string>} reached
     */
    function renderBackdrop(reached) {
        /** @type {Set<string | null>} */
        const spans = new Set([...reached].map((id) => stages.nodes.get(id)?.span ?? null));
        const [pickLo, pickHi] = pickSpanBounds();
        /** @type {(span: string, lo: number, hi: number) => boolean} */
        const picked = (span, lo, hi) => {
            return pick !== null && (spans.has(span) || (lo >= pickLo && hi <= pickHi));
        };
        backdrop.replaceChildren(...backdropRuns(editor.value, sourceBase, stages.colors, picked));
        scrollBackdrop();
    }

    /**
     * @param {Set<string>} reached
     */
    function renderExplanation(reached) {
        const isLatest = startExplanation();
        if (pick === null) {
            explainSource.textContent = "";
            explainStages.replaceChildren();
            explainNotes.replaceChildren();
            return;
        }
        const source = outlineShown?.source ?? "";
        const [lo, hi] = pickSpanBounds();
        explainSource.textContent = pick.span === null ? "-" : source.slice(lo, hi);

        const nodes = [...reached].map((id) => stages.nodes.get(id)).filter((node) => {
            return node !== undefined;
        });
        explainStages.replaceChildren(...STAGES.map((stage) => {
            const texts = nodes.filter((node) => node.stage === stage).map((node) => node.text);
            return explanationStage(STAGE_TITLES[stage], texts);
        }));

        // ? The target names its architecture first, as in `x86_64-linux`.
        const arch = lowerArch.value.split("-")[0];
        /** @type {Map<string, [string, string]>} */
        const named = new Map();
        for (const node of nodes) {
            if (node.name === null) continue;
            if (node.stage === "air") named.set(`air/${node.name}`, ["air", node.name]);
            if (node.stage === "assembly") named.set(`${arch}/${node.name}`, [arch, node.name]);
        }
        explainNotes.replaceChildren();
        void Promise.all([...named.values()].map(([set, name]) => notes.note(set, name)))
            .then((loaded) => {
                if (!isLatest()) return;
                explainNotes.replaceChildren(...loaded.filter((note) => note !== null));
            });
    }

    /**
     * Rebuilds every stage from the outline and the lowering on screen.
     */
    function render() {
        stages = buildStages(outlineShown, functionsShown, showDebug.checked);
        children = childrenByParent(stages.nodes);
        coupled = [];

        /** @type {Array<Map<string, number>>} the first row of each node, per stage. */
        const firstRows = STAGES.map(() => new Map());
        STAGES.forEach((stage, index) => {
            const elements = stages.rows[stage].map((row, at) => {
                const shown = rowElement(row, stage === "ast", stages.colors);
                const node = row.node;
                if (node === null) return shown;
                if (!firstRows[index].has(node)) firstRows[index].set(node, at);
                const picked = { starts: [node], span: row.span };
                shown.addEventListener("mouseenter", () => setPick(picked));
                shown.addEventListener("focus", () => setPick(picked));
                coupled.push({ element: shown, nodes: [node] });
                return shown;
            });
            columns[index].replaceChildren(...elements);
        });

        gutters.forEach((gutter, index) => {
            const left = STAGES[index];
            const right = STAGES[index + 1];
            /** @type {Array<Ribbon>} */
            const ribbons = [];
            /** @type {Array<Array<string>>} */
            const joined = [];
            stages.rows[right].forEach((row, to) => {
                const node = row.node === null ? undefined : stages.nodes.get(row.node);
                if (row.node === null || node === undefined) return;
                for (const parent of node.parents) {
                    const from = firstRows[index].get(parent);
                    if (from === undefined) continue;
                    ribbons.push({ from, to, className: colorClass(stages.colors, node.span) });
                    joined.push([parent, row.node]);
                }
            });
            const height = Math.max(stages.rows[left].length, stages.rows[right].length);
            const { svg, paths } = ribbonsElement(ribbons, height);
            paths.forEach((path, at) => coupled.push({ element: path, nodes: joined[at] }));
            gutter.replaceChildren(svg);
        });

        STAGES.forEach((stage, index) => {
            const empty = stage === "ast" || stage === "zir"
                ? outlineShown === null
                : functionsShown.length === 0;
            const shown = stages.rows[stage].filter((row) => row.kind === "node").length;
            counts[index].textContent = empty ? "" : String(shown);
        });

        applyPick();
    }

    // ? Clicking in the editor picks the innermost colored span holding the caret. The caret stays
    // where it was clicked, so picking composes with editing.
    editor.addEventListener("click", () => {
        const span = innermostSpan(stages.colors, editor.selectionStart - sourceBase);
        setPick(span === null ? null : { starts: nodesAt(stages.nodes, span), span });
    });

    editor.addEventListener("scroll", scrollBackdrop);

    /** Starts an outline request; a reply that arrives after a newer edit is dropped. */
    const startOutline = requestSequence();

    async function renderOutline() {
        const isLatest = startOutline();
        const value = editor.value;
        const start = trimmedStart(value);
        if (start === value.length) {
            outlineShown = null;
            outResult.textContent = "";
            render();
            return;
        }
        const outlined = await binding.outline(value);
        const result = (await binding.preview(value)).trim();
        if (!isLatest()) return;
        // ? The outline's offsets address the input as the compiler trims it, which starts in the
        // editor after the characters trimmed off.
        sourceBase = start;
        outlineShown = outlined;
        outResult.textContent = result || outlined.error || "";
        render();
    }

    /**
     * The source last lowered, so coming back to the explorer compiles again only after an edit.
     * @type {string | null}
     */
    let sourceLowered = null;

    async function renderLowering() {
        const source = editor.value;
        if (source === sourceLowered) return;
        sourceLowered = source;
        status.classList.remove("error");
        if (trimmedStart(source) === source.length) {
            status.textContent = "";
            return;
        }
        status.textContent = "compiling...";
        const result = await binding.lower(source);
        if (source !== sourceLowered) return;
        if (result.ok) {
            status.textContent = "";
            functionsShown = result.functions;
        } else {
            status.textContent = result.text;
            status.classList.add("error");
            functionsShown = [];
        }
        render();
    }

    /** @type {number | undefined} */
    let loweringTimer;
    function scheduleLowering() {
        clearTimeout(loweringTimer);
        loweringTimer = setTimeout(() => void renderLowering(), LOWERING_IDLE);
    }

    /** @type {number | undefined} */
    let outlineTimer;
    editor.addEventListener("input", () => {
        // ? An edit moves the text under every span, so the stages wait for the new source.
        pick = null;
        functionsShown = [];
        stages = buildStages(null, [], false);
        renderBackdrop(new Set());
        clearTimeout(outlineTimer);
        outlineTimer = setTimeout(() => void renderOutline(), OUTLINE_IDLE);
        scheduleLowering();
    });
    showDebug.addEventListener("change", render);
    lowerArch.addEventListener("change", () => {
        sourceLowered = null;
        void renderLowering();
    });

    // ? The seed mixes an exported function, a declaration and a trailing expression: the preview
    // evaluates the expression, and the lowering compiles the function.
    editor.value = [
        "export fn add(a: u32, b: u32) u32 {",
        "    return a +% b;",
        "}",
        "",
        "const c = add(40, 2);",
        "",
        "c",
    ].join("\n");
    renderBackdrop(new Set());
    void renderOutline();

    return {
        show() {
            editor.focus();
            scheduleLowering();
        },
    };
}
