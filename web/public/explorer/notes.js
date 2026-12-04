// Notes on what an instruction does, shown when a picked chain reaches it. Each note is a
// Markdown file named after the instruction, in a folder per instruction set: `notes/air/<tag>.md`
// for AIR, `notes/<arch>/<mnemonic>.md` for assembly. Only an instruction with a file has a note.
//
// A note opens with a heading spelling the instruction's name out, its letters in bold, and quotes
// its manual: the compiler's doc comment for AIR, and for assembly the architecture manual's entry,
// a note of its own in `sdm/` that every mnemonic it covers links. The renderer reads the Markdown
// that takes: `#` headings, paragraphs, `>` quotes, `-` lists, `|` tables (`\|` inside a cell),
// `inline code`, `**bold**`, links, and fenced code blocks.
//
// A link to another note, a relative `.md` address, opens that note in place: a paragraph made of
// only the link embeds it when the note renders, and a link inside text expands it on a click. A
// block fenced as `zig` is a live example: it shows as an editable snippet with the result of
// evaluating it beneath, and evaluates again on each edit.

import { requestSequence } from "../dom.js";

/** Where the notes live; a link to a note resolves only inside it. */
const NOTES_ROOT = new URL("./notes/", import.meta.url);

/** The names a note's folder and file can have. */
const NAME = /^[a-z0-9_]+$/;

/** How long a live example waits after an edit before it evaluates, in ms. */
const EXAMPLE_IDLE = 300;

/** Inline code, a bold run, or a link with its text and target. */
const INLINE = /`([^`]+)`|\*\*([^*]+)\*\*|\[([^\]]+)\]\(([^)\s]+)\)/g;

/** A paragraph containing only a link to another note. */
const EMBED = /^\[([^\]]+)\]\(([^)\s]+\.md)\)$/;
/**
 * @typedef {{ kind: "heading", level: number, text: string }
 *     | { kind: "paragraph", text: string }
 *     | { kind: "quote", text: string }
 *     | { kind: "list", items: Array<string> }
 *     | { kind: "table", head: Array<string>, rows: Array<Array<string>> }
 *     | { kind: "code", language: string, text: string }} Block
 */

/**
 * What rendering a note needs beyond its text.
 * @typedef {object} Context
 * @property {URL} url - the note's address, which its relative links resolve against.
 * @property {number} depth - how many notes it is embedded in.
 * @property {(snippet: string) => Promise<string>} run - evaluates a live example's snippet.
 * @property {(url: URL, depth: number) => Promise<HTMLElement | null>} open - renders the note
 * at `url`, embedded `depth` notes deep.
 */

/**
 * @param {string} line
 * @returns {Array<string>} the cells of a table row; `\|` is a bar inside a cell.
 */
function cells(line) {
    const row = line.trim().replace(/^\|/, "").replace(/(?<!\\)\|$/, "");
    return row.split(/(?<!\\)\|/).map((cell) => cell.trim().replaceAll("\\|", "|"));
}

/**
 * @param {string} markdown
 * @returns {Array<Block>}
 */
function parse(markdown) {
    /** @type {Array<Block>} */
    const blocks = [];
    const lines = markdown.split("\n");
    let index = 0;
    /**
     * @param {(line: string) => boolean} inside
     * @returns {Array<string>} the lines from `index` on that are `inside`.
     */
    const run = (inside) => {
        const start = index;
        while (index < lines.length && inside(lines[index])) index += 1;
        return lines.slice(start, index);
    };

    while (index < lines.length) {
        const line = lines[index];
        const heading = /^(#{1,3}) (.*)$/.exec(line);
        if (line.trim().length === 0) {
            index += 1;
        } else if (heading !== null) {
            blocks.push({ kind: "heading", level: heading[1].length, text: heading[2] });
            index += 1;
        } else if (line.startsWith("```")) {
            const language = line.slice(3).trim();
            index += 1;
            const text = run((inside) => !inside.startsWith("```")).join("\n");
            index += 1;
            blocks.push({ kind: "code", language, text });
        } else if (line.startsWith(">")) {
            const text = run((inside) => inside.startsWith(">"))
                .map((inside) => inside.replace(/^>\s?/, "")).join(" ");
            blocks.push({ kind: "quote", text });
        } else if (line.startsWith("|")) {
            const [head, , ...rows] = run((inside) => inside.startsWith("|")).map(cells);
            blocks.push({ kind: "table", head, rows });
        } else if (line.startsWith("- ")) {
            /** @type {Array<string>} */
            const items = [];
            for (const inside of run((item) => item.startsWith("- ") || item.startsWith("  "))) {
                if (inside.startsWith("- ")) items.push(inside.slice(2));
                else items[items.length - 1] += ` ${inside.trim()}`;
            }
            blocks.push({ kind: "list", items });
        } else {
            /** @param {string} inside */
            const plain = (inside) => inside.trim().length > 0 && !/^(#|```|>|\||- )/.test(inside);
            const text = run(plain).map((inside) => inside.trim()).join(" ");
            blocks.push({ kind: "paragraph", text });
        }
    }
    return blocks;
}

/**
 * @param {string} target
 * @param {URL} base
 * @returns {URL | null} the note `target` links, when it is one.
 */
function noteUrl(target, base) {
    if (/^[a-z]+:/.test(target) || !target.endsWith(".md")) return null;
    const url = new URL(target, base);
    return url.href.startsWith(NOTES_ROOT.href) ? url : null;
}

/**
 * @param {string} label
 * @param {URL} url
 * @param {Context} context
 * @returns {HTMLAnchorElement} a link that expands the note at `url` after its block, and folds
 * it on a second click.
 */
function noteLink(label, url, context) {
    const link = document.createElement("a");
    link.href = url.href;
    link.className = "note-link";
    appendInline(link, label, context);
    /** @type {HTMLElement | null} */
    let expanded = null;
    link.addEventListener("click", (event) => {
        event.preventDefault();
        if (expanded !== null) {
            expanded.remove();
            expanded = null;
            return;
        }
        const block = link.closest("article > *");
        void context.open(url, context.depth + 1).catch(failureElement).then((note) => {
            if (note === null || block === null || expanded !== null) return;
            expanded = note;
            block.after(note);
        });
    });
    return link;
}

/**
 * Appends `text` to `parent`, with its inline code, bold runs and links as elements. A link is
 * taken when it is an http or https address or another note.
 * @param {HTMLElement} parent
 * @param {string} text
 * @param {Context} context
 */
function appendInline(parent, text, context) {
    let last = 0;
    for (const match of text.matchAll(INLINE)) {
        parent.append(text.slice(last, match.index));
        last = match.index + match[0].length;
        const [, code, bold, label, target] = match;
        if (code !== undefined) {
            const element = document.createElement("code");
            element.textContent = code;
            parent.append(element);
        } else if (bold !== undefined) {
            const element = document.createElement("strong");
            appendInline(element, bold, context);
            parent.append(element);
        } else if (/^https?:\/\//.test(target)) {
            const link = document.createElement("a");
            link.href = target;
            link.target = "_blank";
            link.rel = "noopener noreferrer";
            appendInline(link, label, context);
            parent.append(link);
        } else {
            const url = noteUrl(target, context.url);
            if (url === null) appendInline(parent, label, context);
            else parent.append(noteLink(label, url, context));
        }
    }
    parent.append(text.slice(last));
}

/**
 * @template {keyof HTMLElementTagNameMap} K
 * @param {K} tag
 * @param {string} text
 * @param {Context} context
 * @returns {HTMLElementTagNameMap[K]}
 */
function inlineElement(tag, text, context) {
    const element = document.createElement(tag);
    appendInline(element, text, context);
    return element;
}

/**
 * @param {string} text
 * @param {(snippet: string) => Promise<string>} run
 * @returns {HTMLElement} the example's editable snippet and its result.
 */
function exampleElement(text, run) {
    const example = document.createElement("div");
    example.className = "note-example";
    const snippet = document.createElement("textarea");
    snippet.spellcheck = false;
    snippet.rows = text.split("\n").length;
    snippet.value = text;
    const result = document.createElement("pre");
    result.className = "note-result";
    example.append(snippet, result);

    /** Starts an evaluation; a result that arrives after a newer edit is dropped. */
    const startEvaluation = requestSequence();
    const evaluate = async () => {
        const isLatest = startEvaluation();
        result.textContent = "...";
        const shown = (await run(snippet.value)).trim();
        if (isLatest()) result.textContent = shown;
    };
    /** @type {number | undefined} */
    let timer;
    snippet.addEventListener("input", () => {
        snippet.rows = snippet.value.split("\n").length;
        clearTimeout(timer);
        timer = setTimeout(() => void evaluate(), EXAMPLE_IDLE);
    });
    void evaluate();
    return example;
}

/**
 * @param {URL} url
 * @param {Context} context
 * @returns {HTMLElement} the note at `url`, embedded where its link stood.
 */
function embedElement(url, context) {
    const embed = document.createElement("div");
    embed.className = "note-embed";
    void context.open(url, context.depth + 1).catch(failureElement).then((note) => {
        if (note !== null) embed.append(note);
    });
    return embed;
}

/**
 * @param {unknown} error
 * @returns {HTMLElement} a paragraph saying why a note failed to load, in the note's place.
 */
function failureElement(error) {
    const failure = document.createElement("p");
    failure.textContent = `the note failed to load: ${String(error)}`;
    return failure;
}

/**
 * @param {Block} block
 * @param {Context} context
 * @returns {HTMLElement}
 */
function blockElement(block, context) {
    switch (block.kind) {
        case "heading":
            return inlineElement(block.level === 1 ? "h3" : "h4", block.text, context);
        case "paragraph": {
            // ? An embedded note's own embeds stay links, so notes that link each other end.
            const embed = EMBED.exec(block.text);
            const url = embed === null ? null : noteUrl(embed[2], context.url);
            if (url !== null && context.depth === 0) return embedElement(url, context);
            return inlineElement("p", block.text, context);
        }
        case "quote":
            return inlineElement("blockquote", block.text, context);
        case "list": {
            const list = document.createElement("ul");
            list.append(...block.items.map((item) => inlineElement("li", item, context)));
            return list;
        }
        case "table": {
            const table = document.createElement("table");
            const head = document.createElement("tr");
            head.append(...block.head.map((cell) => inlineElement("th", cell, context)));
            table.createTHead().append(head);
            const body = table.createTBody();
            for (const line of block.rows) {
                const row = document.createElement("tr");
                row.append(...line.map((cell) => inlineElement("td", cell, context)));
                body.append(row);
            }
            return table;
        }
        case "code": {
            if (block.language === "zig") return exampleElement(block.text, context.run);
            const code = document.createElement("pre");
            code.textContent = block.text;
            return code;
        }
    }
}

/**
 * Starts loading notes. Each note's text loads once. The note of an instruction renders once, on
 * its first request, so a live example stores its edits and evaluates only when edited. A note
 * that fails to load shows why, and loads again on its next request.
 * @param {(snippet: string) => Promise<string>} run - evaluates a live example's snippet.
 * @returns {{ note: (set: string, name: string) => Promise<HTMLElement | null> }}
 */
export function startNotes(run) {
    /** @type {Map<string, Promise<string | null>>} */
    const texts = new Map();
    /** @type {Map<string, Promise<HTMLElement | null>>} */
    const instructions = new Map();

    /**
     * @template T
     * @param {Map<string, Promise<T>>} loaded
     * @param {URL} url
     * @param {() => Promise<T>} load
     * @returns {Promise<T>} what `load` returned on the first request for `url` that didn't fail.
     */
    function loadOnce(loaded, url, load) {
        const existing = loaded.get(url.href);
        if (existing !== undefined) return existing;
        const pending = load();
        loaded.set(url.href, pending);
        pending.catch(() => {
            if (loaded.get(url.href) === pending) loaded.delete(url.href);
        });
        return pending;
    }

    /**
     * @param {URL} url
     * @returns {Promise<string | null>} the note's text, or null when there is no note at `url`.
     */
    function text(url) {
        return loadOnce(texts, url, async () => {
            const response = await fetch(url);
            if (response.status === 404) return null;
            if (!response.ok) throw new Error(`${url.pathname}: ${response.status}`);
            return response.text();
        });
    }

    /**
     * @param {URL} url
     * @param {number} depth
     * @returns {Promise<HTMLElement | null>}
     */
    async function open(url, depth) {
        const markdown = await text(url);
        if (markdown === null) return null;
        /** @type {Context} */
        const context = { url, depth, run, open };
        const note = document.createElement("article");
        note.className = "note";
        note.append(...parse(markdown).map((block) => blockElement(block, context)));
        return note;
    }

    return {
        note(set, name) {
            if (!NAME.test(set) || !NAME.test(name)) return Promise.resolve(null);
            const url = new URL(`${set}/${name}.md`, NOTES_ROOT);
            return loadOnce(instructions, url, () => open(url, 0)).catch(failureElement);
        },
    };
}
