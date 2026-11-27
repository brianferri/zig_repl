// The service worker, loaded by `service-worker.js` at the site's root. It does two things for
// the pages in its scope:
//
// - It adds `Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy` to every same-origin
//   response, which makes the page cross-origin isolated. Isolation is what lets the page share
//   memory with a program's worker (see `ConnectionQueue.js`), and a static host can't set those
//   headers.
// - It answers requests under `./serve/` by forwarding them to a page running a program, whose
//   program serves them through its listening socket. It asks each open page in turn, and the
//   first that runs a program answers. The pages are the only record of which one serves, since
//   the browser ends an idle service worker along with its memory.
//
// @see https://web.dev/articles/coop-coep

/**
 * The part of the service worker's global scope this script uses; the page's DOM typing declares
 * `self` as a window.
 * @typedef {object} Scope
 * @property {{ scope: string }} registration
 * @property {Clients} clients
 * @property {() => Promise<void>} skipWaiting
 * @property {(type: string, listener: (event: any) => void) => void} addEventListener
 */

/**
 * The pages in the service worker's scope.
 * @typedef {object} Clients
 * @property {(options: { type: "window" }) => Promise<Array<PageClient>>} matchAll
 * @property {() => Promise<void>} claim
 */

/**
 * An open page, as the service worker reaches it.
 * @typedef {object} PageClient
 * @property {(message: unknown, transfer: Array<Transferable>) => void} postMessage
 */

/**
 * A program's response, as a page passes it back.
 * @typedef {object} PageResponse
 * @property {number} status
 * @property {string} statusText
 * @property {Array<[string, string]>} headers
 * @property {Uint8Array<ArrayBuffer>} body
 */

/**
 * A page's answer to a forwarded request: whether it runs a program, and if so, the program's
 * response.
 * @typedef {object} PageReply
 * @property {boolean} serving
 * @property {PageResponse} [response]
 */

const scope = /** @type {Scope} */ (/** @type {unknown} */ (self));

/** Requests whose path starts here reach the running program. */
const SERVE_PREFIX = new URL("./serve/", scope.registration.scope).pathname;

scope.addEventListener("install", () => {
    void scope.skipWaiting();
});

scope.addEventListener("activate", (event) => {
    event.waitUntil(scope.clients.claim());
});

scope.addEventListener("fetch", (event) => {
    const url = new URL(event.request.url);
    if (url.origin !== location.origin) return;
    if (url.pathname.startsWith(SERVE_PREFIX)) {
        event.respondWith(serve(event.request, url));
        return;
    }
    event.respondWith(isolated(event.request));
});

/**
 * The statuses whose response must be built without a body; a revalidated script comes back as
 * 304 (see https://fetch.spec.whatwg.org/#null-body-status).
 */
const STATUSES_NULL_BODY = new Set([101, 103, 204, 205, 304]);

/**
 * Fetches `request` and returns its response with the isolation headers added.
 * @param {Request} request
 * @returns {Promise<Response>}
 */
async function isolated(request) {
    const response = await fetch(request);
    if (response.status === 0) return response;
    const headers = new Headers(response.headers);
    headers.set("Cross-Origin-Opener-Policy", "same-origin");
    headers.set("Cross-Origin-Embedder-Policy", "require-corp");
    const body = STATUSES_NULL_BODY.has(response.status) ? null : response.body;
    const { status, statusText } = response;
    return new Response(body, { status, statusText, headers });
}

/**
 * Forwards `request` to the first open page that runs a program and returns the program's
 * response.
 * @param {Request} request
 * @param {URL} url
 * @returns {Promise<Response>}
 */
async function serve(request, url) {
    const body = new Uint8Array(await request.arrayBuffer());
    const target = `/${url.pathname.slice(SERVE_PREFIX.length)}${url.search}`;
    const headers = [...request.headers];
    const { method } = request;

    for (const client of await scope.clients.matchAll({ type: "window" })) {
        const forwarded = { type: "http-request", method, target, headers, body: body.slice() };
        const channel = new MessageChannel();
        /** @type {Promise<PageReply>} */
        const reply = new Promise((resolve) => {
            channel.port1.onmessage = (event) => resolve(event.data);
        });
        client.postMessage(forwarded, [channel.port2, forwarded.body.buffer]);

        const { serving, response } = await reply;
        if (!serving || response === undefined) continue;
        const responseHeaders = new Headers(response.headers);
        responseHeaders.set("Cross-Origin-Resource-Policy", "same-origin");
        const { status, statusText } = response;
        return new Response(response.body, { status, statusText, headers: responseHeaders });
    }
    return text(503, "no program is running; run one from the environment tab\n");
}

/**
 * @param {number} status
 * @param {string} message
 * @returns {Response}
 */
function text(status, message) {
    const headers = { "content-type": "text/plain; charset=utf-8" };
    return new Response(message, { status, headers });
}
