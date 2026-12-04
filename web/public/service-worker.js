// A service worker controls the pages under the directory its script is served from, so the
// registered script sits at the site's root and loads the worker from `workers/`.
//
// @see https://w3c.github.io/ServiceWorker/#service-worker-allowed

import "./workers/service.js";
