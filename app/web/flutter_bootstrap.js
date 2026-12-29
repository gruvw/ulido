// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

{{flutter_js}}
{{flutter_build_config}}

// not with "flutter run", which would keep opening the old code
const isDevelopment = _flutter.buildConfig.builds.some(
  ({ compileTarget }) => compileTarget === "dartdevc",
);
const canSave = "serviceWorker" in navigator && !isDevelopment;

// The service worker saves a new version while the application is open. It can only replace the
// current one here, before anything is loaded.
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
    // never block the application if there is no answer
    setTimeout(resolve, 3000, false);

    newVersion.postMessage("replace", [port2]);
  });
}

async function start() {
  if (canSave && (await openNewVersion().catch(() => false))) return;

  _flutter.loader.load({
    config: {
      // the same engine in all the browsers: otherwise, the service worker would have to save several
      canvasKitVariant: "full",
    },
  });
}

if (canSave) {
  // once the application is displayed, to not slow it down
  addEventListener(
    "flutter-first-frame",
    () =>
      navigator.serviceWorker
        .register("service_worker.js", { updateViaCache: "none" })
        .catch((error) => console.warn("The application will need a connection:", error)),
    { once: true },
  );
}

start();
