/// <reference path="../pb_data/types.d.ts" />

// Headers for the web app (not the API).
//
// The web app's local database runs SQLite in the browser. With these two
// headers the page is "cross-origin isolated", which lets it use the
// browser's fastest storage (OPFS with shared memory). Without them it
// still works, using IndexedDB. Everything the app loads comes from this
// server, so requiring same-origin resources costs nothing.

routerUse((e) => {
  const path = e.request.url.path;
  if (!path.startsWith("/api/") && !path.startsWith("/_/")) {
    e.response.header().set("Cross-Origin-Opener-Policy", "same-origin");
    e.response.header().set("Cross-Origin-Embedder-Policy", "require-corp");
  }
  return e.next();
});
