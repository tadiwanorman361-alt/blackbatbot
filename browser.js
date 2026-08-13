const fs = require("fs");
const os = require("os");
const path = require("path");

// whatsapp-web.js drives WhatsApp Web through Chrome. Puppeteer normally downloads
// its own Chrome build during "npm install", but that download is often skipped or
// blocked (offline installs, --ignore-scripts, corporate proxies), which shows up as
// "Could not find Chrome (ver. ...)" when the client starts. So we look for any
// usable Chrome/Edge on the machine first and only fall back to Puppeteer's copy.

function windowsCandidates() {
  const roots = [
    process.env["ProgramFiles"],
    process.env["ProgramFiles(x86)"],
    process.env["LOCALAPPDATA"],
  ].filter(Boolean);

  const suffixes = [
    path.join("Google", "Chrome", "Application", "chrome.exe"),
    path.join("Chromium", "Application", "chrome.exe"),
    path.join("Microsoft", "Edge", "Application", "msedge.exe"),
  ];

  const candidates = [];
  for (const root of roots) {
    for (const suffix of suffixes) candidates.push(path.join(root, suffix));
  }
  return candidates;
}

function macCandidates() {
  return [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
  ];
}

function linuxCandidates() {
  return [
    "/usr/bin/google-chrome",
    "/usr/bin/google-chrome-stable",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser",
    "/usr/bin/microsoft-edge",
    "/snap/bin/chromium",
  ];
}

function systemCandidates() {
  if (os.platform() === "win32") return windowsCandidates();
  if (os.platform() === "darwin") return macCandidates();
  return linuxCandidates();
}

function isExecutableFile(file) {
  try {
    return Boolean(file) && fs.statSync(file).isFile();
  } catch {
    return false;
  }
}

function findSystemChrome() {
  const configured = String(process.env.BLACKBAT_CHROME_PATH || "").trim();
  if (configured) {
    if (isExecutableFile(configured)) return configured;
    console.warn(`BLACKBAT_CHROME_PATH points at a missing file: ${configured}`);
  }

  return systemCandidates().find(isExecutableFile) || "";
}

function findPuppeteerChrome() {
  try {
    // Try to use `puppeteer-core` (no bundled Chromium) first to avoid
    // triggering automatic Chromium downloads during installs. Fall back to
    // `puppeteer` if `puppeteer-core` is not installed for whatever reason.
    let pup;
    try {
      pup = require("puppeteer-core");
    } catch {
      pup = require("puppeteer");
    }
    const file = typeof pup.executablePath === "function" ? pup.executablePath() : "";
    return isExecutableFile(file) ? file : "";
  } catch {
    return "";
  }
}

// Returns "" when nothing is installed yet; callers decide whether to install or fail.
function resolveChromePath() {
  return findSystemChrome() || findPuppeteerChrome();
}

module.exports = { findPuppeteerChrome, findSystemChrome, resolveChromePath };
