#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")" || exit 1

need_node() {
  if ! command -v node >/dev/null 2>&1; then
    return 0
  fi

  major="$(node -p "process.versions.node.split('.')[0]" 2>/dev/null || echo 0)"
  [ "${major:-0}" -lt 18 ]
}

as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    echo "Node.js 18+ is required, but sudo is not available to install it." >&2
    exit 1
  fi
}

install_node_linux() {
  echo "Installing Node.js 20 LTS..."

  if command -v apt-get >/dev/null 2>&1; then
    as_root apt-get update
    as_root apt-get install -y ca-certificates curl gnupg
    curl -fsSL https://deb.nodesource.com/setup_20.x | as_root bash -
    as_root apt-get install -y nodejs
  elif command -v dnf >/dev/null 2>&1; then
    as_root dnf install -y nodejs npm
  elif command -v yum >/dev/null 2>&1; then
    curl -fsSL https://rpm.nodesource.com/setup_20.x | as_root bash -
    as_root yum install -y nodejs
  elif command -v pacman >/dev/null 2>&1; then
    as_root pacman -Sy --needed --noconfirm nodejs npm
  elif command -v zypper >/dev/null 2>&1; then
    as_root zypper --non-interactive install nodejs20 npm20
  elif command -v apk >/dev/null 2>&1; then
    as_root apk add nodejs npm
  else
    echo "No supported package manager found. Install Node.js 18+ manually, then run ./start.sh again." >&2
    exit 1
  fi
}

if need_node; then
  install_node_linux
fi

if need_node; then
  echo "Node.js 18+ is still not available after installation." >&2
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "npm is required but was not found after installing Node.js." >&2
  exit 1
fi

echo "Installing Node.js dependencies (skipping Puppeteer Chromium download)..."
PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=1 npm install

npm start

# If no system browser exists, try downloading Puppeteer's Chromium automatically
echo "Checking for a usable Chrome/Edge installation..."
node -e "try{const p=require('./browser').resolveChromePath(); if(p){console.log('Browser found: '+p); process.exit(0);} else process.exit(1);}catch(e){process.exit(1);}"
if [ $? -eq 0 ]; then
  echo "Found system browser. Starting Blackbat..."
  exit 0
fi

echo "No system Chrome/Edge found. Attempting to download Chromium (this requires internet)..."
BLACKBAT_AUTO_INSTALL=1 npx puppeteer browsers install chrome

echo "Re-checking for browser after download..."
node -e "try{const p=require('./browser').resolveChromePath(); if(p){console.log('Browser located: '+p); process.exit(0);} else process.exit(1);}catch(e){process.exit(1);}"
if [ $? -ne 0 ]; then
  echo "Could not obtain a browser automatically." >&2
  echo "Fix it with one of these options:" >&2
  echo "  1. Install Google Chrome from https://www.google.com/chrome/ and run ./start.sh again." >&2
  echo "  2. Run this command in the project folder to let Blackbat download Chromium manually:" >&2
  echo "     BLACKBAT_AUTO_INSTALL=1 npx puppeteer browsers install chrome" >&2
  echo "  3. If Chrome is installed in a non-standard location, set BLACKBAT_CHROME_PATH in .env to its full path and run ./start.sh again." >&2
  exit 1
fi

echo "Starting Blackbat..."
npm start
