"use strict";

// --- theme: the one of the system, unless the other one was chosen with the button

const THEME_KEY = "theme";
const root = document.documentElement;
const systemDark = matchMedia("(prefers-color-scheme: dark)");

// the storage can be blocked by the browser, the choice then only lasts until the page is closed
function readTheme() {
  try {
    return localStorage.getItem(THEME_KEY);
  } catch {
    return null;
  }
}

function saveTheme(theme) {
  try {
    if (theme) {
      localStorage.setItem(THEME_KEY, theme);
    } else {
      localStorage.removeItem(THEME_KEY);
    }
  } catch {}
}

const systemTheme = () => (systemDark.matches ? "dark" : "light");
const currentTheme = () => root.dataset.theme ?? systemTheme();
const otherTheme = () => (currentTheme() === "dark" ? "light" : "dark");

const savedTheme = readTheme();
if (savedTheme === "light" || savedTheme === "dark") {
  root.dataset.theme = savedTheme;
}

function setUpTheme() {
  const button = document.getElementById("theme");
  const update = () => {
    // shows the icon of the theme it switches to
    button.dataset.next = otherTheme();
    button.title = otherTheme() === "dark" ? "Dark theme" : "Light theme";
    button.setAttribute("aria-label", button.title);
  };

  button.addEventListener("click", () => {
    const theme = otherTheme();

    // back to the theme of the system: follow it again
    if (theme === systemTheme()) {
      delete root.dataset.theme;
      saveTheme(null);
    } else {
      root.dataset.theme = theme;
      saveTheme(theme);
    }

    update();
  });

  systemDark.addEventListener("change", update);
  update();
  button.hidden = false;
}

// --- title: a checklist that can be ticked

function setUpTitle() {
  for (const tick of document.querySelectorAll(".tick")) {
    tick.addEventListener("click", () => {
      tick.setAttribute("aria-pressed", String(tick.getAttribute("aria-pressed") !== "true"));
    });
  }
}

// --- main button: downloads the right file directly, the same as the card of the system

const PLATFORMS = [
  // before Linux, as Android is also a Linux
  { id: "android", name: "Android", pattern: /android/i },
  { id: "windows", name: "Windows", pattern: /windows/i },
  { id: "macos", name: "macOS", pattern: /macintosh/i },
  { id: "linux", name: "Linux", pattern: /linux/i },
];

function setUpDownload() {
  const download = document.getElementById("download");
  const agent = navigator.userAgent;

  // recent iPads pretend to be a Mac, but have a touch screen
  if (/iphone|ipad|ipod/i.test(agent) || (/macintosh/i.test(agent) && navigator.maxTouchPoints > 1)) {
    download.remove();
    document.getElementById("web").classList.add("primary");
    document.getElementById("apple").hidden = false;
    return;
  }

  const platform = PLATFORMS.find(({ pattern }) => pattern.test(agent));

  if (platform) {
    download.href = document.getElementById(platform.id).href;
    download.textContent = `Download for ${platform.name}`;
  } else {
    download.href = "#downloads";
  }
}

document.addEventListener("DOMContentLoaded", () => {
  setUpTheme();
  setUpTitle();
  setUpDownload();
});
