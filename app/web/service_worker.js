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

// filled by app/scripts/build/service_worker.dart
const VERSION = "";
// the application, with the emojis
const FILES = {};
// too big to be all saved: only the ones of the languages that are displayed
const FONTS = {};

// to recognize the versions among everything that is saved
const VERSION_PREFIX = "version-";
const VERSION_CACHE = VERSION_PREFIX + VERSION;
// shared by all the versions, to not download the fonts again after each update
const FONTS_CACHE = "fonts";

self.addEventListener("install", (event) => event.waitUntil(saveFiles()));
self.addEventListener("activate", (event) => event.waitUntil(deleteOldVersions()));
// any message is accepted: it comes from the page of the previous version, which can not be changed
self.addEventListener("message", (event) => event.waitUntil(replaceCurrentVersion(event.ports[0])));

self.addEventListener("fetch", (event) => {
  const { request } = event;
  const { origin, pathname } = new URL(request.url);
  if (request.method !== "GET" || origin !== location.origin) return;

  // sent by the developer tools of Chrome to read the page, it would fail and show an error in them
  if (request.cache === "only-if-cached") return;

  if (pathname in FONTS) {
    event.respondWith(respondFont(pathname));
    event.waitUntil(saveDisplayedFont(fontName(pathname)));
  } else {
    event.respondWith(respond(request));
  }
});

// If a file is missing or does not have the right hash, for example because the new version is still
// being published, nothing is saved. The browser tries again the next time.
async function saveFiles() {
  // false if the server goes back to a version that is already saved, which can be the one being used,
  // or if the browser was closed while saving this one
  const isNew = !(await caches.has(VERSION_CACHE));
  const cache = await caches.open(VERSION_CACHE);

  try {
    await cache.addAll(Object.entries(FILES).map(createRequest));
    // this version can use newer files for the fonts already saved
    await saveFonts(new Set((await savedFonts()).map(fontName)));
  } catch (error) {
    if (isNew) await caches.delete(VERSION_CACHE);
    throw error;
  }

  await deleteWaitingVersion();
}

// The versions that were saved, the oldest first: the browser gives them in the order of their creation.
async function savedVersions() {
  return (await caches.keys()).filter((name) => name.startsWith(VERSION_PREFIX));
}

// The version that was waiting to be used never will be, this one takes its place.
//
// LIMIT: if it starts being used at this exact moment, its files are deleted too. They then come from
// the server: there is likely still a connection, as this version was just downloaded.
async function deleteWaitingVersion() {
  if (!self.registration.waiting) return;

  const versions = await savedVersions();
  const previous = versions[versions.indexOf(VERSION_CACHE) - 1];
  if (previous) await caches.delete(previous);
}

async function deleteOldVersions() {
  const versions = await savedVersions();
  const index = versions.indexOf(VERSION_CACHE);
  await Promise.all(versions.slice(0, index).map((version) => caches.delete(version)));

  // a newer version can already be saving its files and its fonts, it deletes the old fonts itself
  if (index === versions.length - 1) {
    const fonts = await caches.open(FONTS_CACHE);
    const unused = (await savedFonts()).filter((path) => !(path in FONTS));
    await Promise.all(unused.map((path) => fonts.delete(path)));
  }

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
  // all the addresses of the application open the same page
  const saved = await caches.match(request.mode === "navigate" ? "/" : request, {
    cacheName: VERSION_CACHE,
    // version.json is requested with a different parameter each time
    ignoreSearch: true,
    ignoreVary: true,
  });

  return saved ?? fetch(request);
}

// LIMIT: the server only has the fonts of its last version. If an older version is still used, and
// displays a language for the first time, its font can be missing: the characters are replaced by boxes
// until the application is opened again, with the new version.
async function respondFont(path) {
  const saved = await caches.match(path, { cacheName: FONTS_CACHE });

  return saved ?? fetch(createRequest([path, FONTS[path]]));
}

const fontsBeingSaved = new Map();

// Flutter asks for several files of the same font at the same time.
function saveDisplayedFont(name) {
  if (!fontsBeingSaved.has(name)) {
    const saving = saveFonts(new Set([name]))
      // tried again the next time that the font is displayed
      .catch((error) => console.warn(`The font ${name} will need a connection:`, error))
      .finally(() => fontsBeingSaved.delete(name));
    fontsBeingSaved.set(name, saving);
  }

  return fontsBeingSaved.get(name);
}

// A font is cut into many files, each with some of the characters. All of them are saved, as people
// can type any character of their language without a connection.
async function saveFonts(names) {
  const cache = await caches.open(FONTS_CACHE);
  const saved = new Set(await savedFonts());

  const missing = Object.entries(FONTS).filter(
    ([path]) => names.has(fontName(path)) && !saved.has(path),
  );
  await cache.addAll(missing.map(createRequest));
}

async function savedFonts() {
  const cache = await caches.open(FONTS_CACHE);

  return (await cache.keys()).map(({ url }) => new URL(url).pathname);
}

// "notosansjp" for "/fonts/notosansjp/v56/<file>"
const fontName = (path) => path.split("/")[2];

// The browser refuses a file that does not have the right hash. Without it, the page of the
// application could be saved in place of a missing file, as the server answers it instead of an error.
const createRequest = ([path, integrity]) => new Request(path, { cache: "no-cache", integrity });
