// The service worker, loaded by `service-worker.js` at the site's root. It does two things for
// the pages in its scope:
//
// - It adds `Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy` to every same-origin
//   response that lacks them, which makes the page cross-origin isolated. Isolation is what lets
//   the page share memory with a program's worker (see `ConnectionQueue.js`), and a static host
//   can't set those headers; a policy the server sends itself stays in place.
// - It responds to requests under `./:<port>/` by forwarding them to the page whose program listens
//   on that port, which serves them through its listening socket. It asks each open page in turn,
//   and the first whose program listens on the port responds; a page whose compiler is still
//   starting declines at once (see `app.js`). The pages are the only record of which one serves,
//   since the browser ends an idle service worker along with its memory.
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

import { responseText } from "../http.js";
import { PORT_MAX } from "../Wasi.js";

/** @typedef {import("../http.js").HttpRequest} HttpRequest */
/** @typedef {import("../http.js").HttpResponse} HttpResponse */

/**
 * A page's reply to a forwarded request: whether its program listens on the request's port, and
 * if so, the program's response.
 * @typedef {object} PageReply
 * @property {boolean} serving
 * @property {HttpResponse} [response]
 */

const scope = /** @type {Scope} */ (/** @type {unknown} */ (self));

/** The path of the service worker's scope, which the ports' paths start with. */
const SCOPE_PATH = new URL(scope.registration.scope).pathname;
/** A path under the scope that starts with `:`, whose text up to the next `/` names a port. */
const PORT_PATH = /^:([^/]*)(.*)$/;

scope.addEventListener("install", () => {
    void scope.skipWaiting();
});

scope.addEventListener("activate", (event) => {
    event.waitUntil(scope.clients.claim());
});

scope.addEventListener("fetch", (event) => {
    const url = new URL(event.request.url);
    if (url.origin !== location.origin) return;
    const portPath = url.pathname.startsWith(SCOPE_PATH)
        ? PORT_PATH.exec(url.pathname.slice(SCOPE_PATH.length))
        : null;
    if (portPath !== null) {
        event.respondWith(serve(event.request, portPath[1], portPath[2], url.search));
        return;
    }
    event.respondWith(isolated(event.request));
});

/**
 * The statuses whose response must be built with a null body; a revalidated script comes back as
 * 304 (see https://fetch.spec.whatwg.org/#null-body-status).
 */
const STATUSES_NULL_BODY = new Set([101, 103, 204, 205, 304]);

/**
 * Fetches `request` and returns its response with each isolation header the server didn't send
 * added, so a policy the server sets itself, such as `credentialless` embedding, stays in place.
 * @param {Request} request
 * @returns {Promise<Response>}
 */
async function isolated(request) {
    const response = await fetch(request);
    if (response.status === 0) return response;
    const headers = new Headers(response.headers);
    if (!headers.has("Cross-Origin-Opener-Policy")) {
        headers.set("Cross-Origin-Opener-Policy", "same-origin");
    }
    if (!headers.has("Cross-Origin-Embedder-Policy")) {
        headers.set("Cross-Origin-Embedder-Policy", "require-corp");
    }
    const body = STATUSES_NULL_BODY.has(response.status) ? null : response.body;
    const { status, statusText } = response;
    return new Response(body, { status, statusText, headers });
}

/**
 * Forwards `request` to the first open page whose program listens on the port and returns the
 * program's response.
 * @param {Request} request
 * @param {string} portText - the port as the path spells it.
 * @param {string} path - the rest of the path, which the program sees.
 * @param {string} search - the query, `?` included.
 * @returns {Promise<Response>}
 */
async function serve(request, portText, path, search) {
    const port = /^[0-9]{1,5}$/.test(portText) ? Number(portText) : 0;
    if (port < 1 || port > PORT_MAX) {
        return pageResponse(responseText(400, `not a port: ${portText}\n`));
    }
    const body = new Uint8Array(await request.arrayBuffer());
    const target = `${path === "" ? "/" : path}${search}`;
    const headers = [...request.headers];
    const { method } = request;

    for (const client of await scope.clients.matchAll({ type: "window" })) {
        /** @type {HttpRequest & { type: "http-request", port: number }} */
        const forwarded = {
            type: "http-request",
            port,
            method,
            target,
            headers,
            body: body.slice(),
        };
        const channel = new MessageChannel();
        /** @type {Promise<PageReply>} */
        const reply = new Promise((resolve) => {
            channel.port1.onmessage = (event) => resolve(event.data);
        });
        client.postMessage(forwarded, [channel.port2, forwarded.body.buffer]);

        const { serving, response } = await reply;
        if (!serving || response === undefined) continue;
        return pageResponse(response);
    }
    return pageResponse(responseText(502, `no program in this browser listens on port ${port}\n`));
}

/**
 * `response` as the page receives it, marked as a same-origin resource so the isolated page may
 * load it.
 * @param {HttpResponse} response
 * @returns {Response}
 */
function pageResponse(response) {
    const headers = new Headers(response.headers);
    headers.set("Cross-Origin-Resource-Policy", "same-origin");
    const { status, statusText } = response;
    return new Response(response.body, { status, statusText, headers });
}
