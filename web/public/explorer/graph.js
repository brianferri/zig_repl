// The coupling between the explorer's stages as a graph: each AST node and instruction is a node,
// joined to its parents, the nodes of the stage before it was made from. Picking a node reaches
// what it came from, by walking parents, and what was made from it, by walking children.

/**
 * @typedef {object} GraphNode
 * @property {Array<string>} parents - ids of the nodes it was made from.
 */

/**
 * @param {Map<string, GraphNode>} nodes
 * @returns {Map<string, Array<string>>} each node's children: the nodes made from it.
 */
export function childrenByParent(nodes) {
    /** @type {Map<string, Array<string>>} */
    const children = new Map();
    for (const [id, node] of nodes) {
        for (const parent of node.parents) {
            const listed = children.get(parent) ?? [];
            listed.push(id);
            children.set(parent, listed);
        }
    }
    return children;
}

/**
 * @param {Iterable<string>} starts
 * @param {(id: string) => Array<string>} next
 * @returns {Set<string>} `starts` and every node `next` leads to from them.
 */
function walk(starts, next) {
    const reached = new Set(starts);
    const pending = [...reached];
    for (let id = pending.pop(); id !== undefined; id = pending.pop()) {
        for (const following of next(id)) {
            if (reached.has(following)) continue;
            reached.add(following);
            pending.push(following);
        }
    }
    return reached;
}

/**
 * The nodes a pick of `starts` reaches: the ones they came from and the ones made from them.
 * @param {Map<string, GraphNode>} nodes
 * @param {Map<string, Array<string>>} children
 * @param {Iterable<string>} starts
 * @returns {Set<string>}
 */
export function reachable(nodes, children, starts) {
    const picked = [...starts];
    const up = walk(picked, (id) => nodes.get(id)?.parents ?? []);
    const down = walk(picked, (id) => children.get(id) ?? []);
    return new Set([...up, ...down]);
}
