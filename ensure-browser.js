const { spawnSync } = require("child_process");
const { resolveChromePath } = require("./browser");

// Runs before "npm start". If no Chrome is available, download Puppeteer's build so
// whatsapp-web.js never fails with "Could not find Chrome (ver. ...)".

const existing = resolveChromePath();
if (existing) {
  console.log(`Blackbat will use this browser: ${existing}`);
  process.exit(0);
}

console.log("No Chrome/Edge found. Downloading the browser Blackbat needs (one time only)...");

const result = spawnSync("npx", ["--yes", "puppeteer", "browsers", "install", "chrome"], {
  stdio: "inherit",
  shell: true,
});

if (result.error || result.status !== 0) {
  console.error("\nBlackbat could not download Chrome automatically.");
  console.error("Fix it with either option:");
  console.error("  1. Install Google Chrome from https://www.google.com/chrome/ and run Blackbat again.");
  console.error("  2. Run this command in this folder: npx puppeteer browsers install chrome");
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
