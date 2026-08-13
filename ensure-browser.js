const { spawnSync } = require("child_process");
const { resolveChromePath } = require("./browser");

// Runs before "npm start". If no Chrome is available, download Puppeteer's build so
// whatsapp-web.js never fails with "Could not find Chrome (ver. ...)".

const existing = resolveChromePath();
if (existing) {
  console.log(`Blackbat will use this browser: ${existing}`);
  process.exit(0);
}

console.log("No Chrome/Edge found.");

// Downloading Puppeteer's Chromium can fail in offline, restricted, or
// permission-limited environments. To avoid making `npm install` and
// other scripted installs brittle, we only attempt an automatic download
// when the user explicitly opts in by setting BLACKBAT_AUTO_INSTALL=1 in
// the environment. Otherwise, we print clear manual instructions.

if (String(process.env.BLACKBAT_AUTO_INSTALL || "").trim() === "1") {
  console.log("Downloading the browser Blackbat needs (one time only)...");
  const result = spawnSync("npx", ["--yes", "puppeteer", "browsers", "install", "chrome"], {
    stdio: "inherit",
    shell: true,
  });

  if (result.error || result.status !== 0) {
    console.error("\nBlackbat could not download Chrome automatically.");
    console.error("If Chrome is already installed somewhere unusual, set BLACKBAT_CHROME_PATH in .env to its full path.");
    process.exit(1);
  }

  const installed = resolveChromePath();
  if (!installed) {
    console.error("\nChrome download finished but the browser still could not be located.");
    console.error("Set BLACKBAT_CHROME_PATH in .env to the full path of chrome.exe and run Blackbat again.");
    process.exit(1);
  }

  console.log(`Blackbat will use this browser: ${installed}`);
  process.exit(0);
} else {
  console.error("Blackbat could not find a Chrome/Edge installation.");
  console.error("Fix it with one of these options:");
  console.error("  1. Install Google Chrome from https://www.google.com/chrome/ and run Blackbat again.");
  console.error("  2. Run this command in this folder to let Blackbat download Chromium: BLACKBAT_AUTO_INSTALL=1 npx puppeteer browsers install chrome");
  console.error("  3. If Chrome is installed somewhere custom, set BLACKBAT_CHROME_PATH in .env to its full path and run Blackbat again.");
  process.exit(1);
}
