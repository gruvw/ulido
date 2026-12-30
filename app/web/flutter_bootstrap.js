// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

{{flutter_js}}
{{flutter_build_config}}

// not in debug mode ("flutter run"), the service worker would keep opening the old code
const isDebug = _flutter.buildConfig.builds.some(
  ({ compileTarget }) => compileTarget === "dartdevc",
);
const fontsFolder = "/fonts/";
const maxReplacementMilliseconds = 4000;
const canSave = "serviceWorker" in navigator && !isDebug;

// The service worker saves a new version while the application is open. It replaces the current one
// here, before anything is loaded, to never mix the files of both.
async function openNewVersion() {
  const registration = await navigator.serviceWorker.getRegistration();
  const newVersion = registration?.waiting;
  if (!newVersion) return false;

  return new Promise((resolve) => {
    const { port1, port2 } = new MessageChannel();
    port1.onmessage = () => resolve(false);
    navigator.serviceWorker.addEventListener("controllerchange", () => {
      resolve(true);
      location.reload();
    });
    // if the new version takes too long to start, the current one is opened
    setTimeout(resolve, maxReplacementMilliseconds, false);

    newVersion.postMessage("replace", [port2]);
  });
}

async function start() {
  if (canSave && (await openNewVersion().catch(() => false))) return;

  _flutter.loader.load({
    config: {
      // the same engine in all the browsers: otherwise, the service worker would have to save several
      canvasKitVariant: "full",
      // our fonts for the characters that Inter does not have, such as emojis or Japanese
      // without this line, Flutter would download them from Google
      // not needed anymore once Flutter can use the fonts of the system in all the browsers (it will
      // also need another canvasKitVariant): https://github.com/flutter/flutter/issues/172561
      fontFallbackBaseUrl: fontsFolder,
    },
  });
}

// The service worker saves the fonts that it sees being requested. On the first visit, some can be
// requested before it is ready: they are requested again, only for it to see them.
function saveFirstFonts() {
  const address = location.origin + fontsFolder;
  const readyTime = performance.now();

  // also gives the files that are still being downloaded, once they are there
  new PerformanceObserver((files) => {
    for (const { name, startTime } of files.getEntries()) {
      if (name.startsWith(address) && startTime < readyTime) {
        // without a connection, the font is saved the next time that it is displayed
        fetch(name).catch(() => {});
      }
    }
  }).observe({ type: "resource", buffered: true });
}

if (canSave) {
  if (!navigator.serviceWorker.controller) {
    navigator.serviceWorker.addEventListener("controllerchange", saveFirstFonts, { once: true });
  }

  // once the application is displayed, to not slow it down
  addEventListener(
    "flutter-first-frame",
    () =>
      navigator.serviceWorker
        .register("/service_worker.js", { updateViaCache: "none" })
        .catch((error) => console.warn("The application will need a connection:", error)),
    { once: true },
  );
}

start();
