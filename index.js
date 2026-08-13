const path = require("path");

const ROOT = __dirname;

try {
  require(path.join(ROOT, "bot.js"));
} catch (err) {
  console.error("Blackbat failed to start.");
  console.error(err?.stack || err?.message || err);
  process.exit(1);
}
