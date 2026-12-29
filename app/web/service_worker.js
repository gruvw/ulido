// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

"use strict";

// Saves the whole application in the browser, to open it without a connection.
//
// Each version has its own copy of the files, complete before it is used and never changed after:
// the files of two versions are never mixed. A new version is saved while the current one is used,
// and replaces it the next time that the application is opened, see flutter_bootstrap.js.
//
// Never rename or delete this file: the copies already saved look for new versions at this address,
// and would never be updated again.

// both filled by app/scripts/build/service_worker.dart
const VERSION = "";
const FILES = {};

self.addEventListener("install", (event) => event.waitUntil(saveFiles()));
self.addEventListener("activate", (event) => event.waitUntil(deleteOldVersions()));
self.addEventListener("message", (event) => event.waitUntil(replaceCurrentVersion(event.ports[0])));

self.addEventListener("fetch", (event) => {
  const { request } = event;

  if (request.method === "GET" && new URL(request.url).origin === location.origin) {
    event.respondWith(respond(request));
  }
});

// If a file is missing or does not have the right hash, for example because the new version is still
// being published, nothing is saved. The browser tries again the next time.
async function saveFiles() {
  const cache = await caches.open(VERSION);

  const requests = Object.entries(FILES).map(
    ([path, integrity]) => new Request(path, { cache: "no-cache", integrity }),
  );

  try {
    await cache.addAll(requests);
  } catch (error) {
    await caches.delete(VERSION);
    throw error;
  }
}

async function deleteOldVersions() {
  const versions = await caches.keys();

  await Promise.all(
    versions.filter((version) => version !== VERSION).map((version) => caches.delete(version)),
  );
  await self.clients.claim();
}

// Another page can still need the files of the current version.
async function replaceCurrentVersion(port) {
  const pages = await self.clients.matchAll({ type: "window", includeUncontrolled: true });

  if (pages.length > 1) {
    port.postMessage("refused");
  } else {
    await self.skipWaiting();
  }
}

async function respond(request) {
  const cache = await caches.open(VERSION);
  // all the addresses of the application open the same page
  const saved = await cache.match(request.mode === "navigate" ? "/" : request, {
    // version.json is requested with a different parameter each time
    ignoreSearch: true,
    ignoreVary: true,
  });

  return saved ?? fetch(request);
}
