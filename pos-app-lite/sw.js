// Minimal pass-through service worker: no caching, no offline interception.
self.addEventListener("install", event => self.skipWaiting());
self.addEventListener("activate", event => event.waitUntil(self.clients.claim()));
self.addEventListener("fetch", event => {
  // Intentionally leave all requests to the browser network stack.
});