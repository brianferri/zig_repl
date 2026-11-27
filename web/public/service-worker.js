// A service worker controls the pages under the directory its script is served from, so the
// registered script sits at the site's root and loads the worker from `workers/`. The cast types
// the worker's global scope, which the page's DOM typing declares as a window.
//
// @see https://w3c.github.io/ServiceWorker/#service-worker-allowed

const worker = /** @type {{ importScripts(...urls: Array<string>): void }} */ (
    /** @type {unknown} */ (self)
);
worker.importScripts("./workers/service.js");
