/**
 * @template {HTMLElement} T
 * @param {string} id
 * @param {new () => T} type
 * @returns {T} the page's element `id`, which must be a `type`.
 */
export function element(id, type) {
    const found = document.getElementById(id);
    if (!(found instanceof type)) throw new Error(`index.html lacks a ${type.name} #${id}`);
    return found;
}

/**
 * What a worker's `error` event reports: an uncaught exception arrives as an `ErrorEvent`, and a
 * script that failed to load as a plain `Event` (see
 * https://html.spec.whatwg.org/multipage/workers.html#worker-processing-model).
 * @param {Event} event
 * @returns {string}
 */
export function workerError(event) {
    if (!(event instanceof ErrorEvent)) return "its script failed to load";
    return event.message;
}

/**
 * A sequence of requests in which each new one supersedes those before it, so a reply that
 * arrives after a newer request started is dropped.
 * @returns {() => () => boolean} starts a request, returning whether it is still the latest.
 */
export function requestSequence() {
    let latest = 0;
    return () => {
        latest += 1;
        const request = latest;
        return () => request === latest;
    };
}
