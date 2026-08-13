@echo off
setlocal
cd /d "%~dp0"

call :NeedNode
if errorlevel 1 (
  call :InstallNode
)

set "PATH=%ProgramFiles%\nodejs;%ProgramFiles(x86)%\nodejs;%PATH%"

call :NeedNode
if errorlevel 1 (
  echo Node.js 18 or newer is still not available.
  echo Install Node.js LTS manually from https://nodejs.org/ and run start.bat again.
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo npm is required but was not found after installing Node.js.
  pause
  exit /b 1
)
echo Installing Node.js dependencies (skipping Puppeteer Chromium download)...
set "PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=1"
call npm install

echo Checking for a usable Chrome/Edge installation...
node -e "try{const p=require('./browser').resolveChromePath(); if(p) process.exit(0); else process.exit(1);}catch(e){process.exit(1);}"
if not errorlevel 1 (
  echo Found system browser. Starting Blackbat...
  call npm start
  goto :EOF
)

echo No system Chrome/Edge found. Attempting to download Chromium (this requires internet)...
set "BLACKBAT_AUTO_INSTALL=1"
npx puppeteer browsers install chrome

echo Re-checking for browser after download...
node -e "try{const p=require('./browser').resolveChromePath(); if(p) {console.log('Browser located: '+p); process.exit(0);} else process.exit(1);}catch(e){process.exit(1);}"
if errorlevel 1 (
  echo.
  echo Could not obtain a browser automatically.
  echo Fix it with one of these options:
  echo   1. Install Google Chrome from https://www.google.com/chrome/ and run Blackbat again.
  echo   2. Run this command in the project folder to let Blackbat download Chromium manually:
  echo      BLACKBAT_AUTO_INSTALL=1 npx puppeteer browsers install chrome
  echo   3. If Chrome is installed in a non-standard location, set BLACKBAT_CHROME_PATH in .env to its full path and run Blackbat again.
  pause
  exit /b 1
)

echo Starting Blackbat...
call npm start
set "BLACKBAT_EXIT_CODE=%errorlevel%"

echo.
if not "%BLACKBAT_EXIT_CODE%"=="0" (
  echo Blackbat stopped because an error occurred. See the details above.
) else (
  echo Blackbat has stopped.
)
echo Press any key to close this window...
pause >nul
exit /b %BLACKBAT_EXIT_CODE%

:NeedNode
set "NODE_MAJOR="
where node >nul 2>nul
if errorlevel 1 exit /b 1
for /f "usebackq delims=" %%v in (`node -p "Number(process.versions.node.split('.')[0])" 2^>nul`) do set "NODE_MAJOR=%%v"
if not defined NODE_MAJOR exit /b 1
if %NODE_MAJOR% LSS 18 exit /b 1
exit /b 0

:InstallNode
echo Installing Node.js LTS...
where winget >nul 2>nul
if not errorlevel 1 (
  winget install --id OpenJS.NodeJS.LTS --exact --silent --accept-package-agreements --accept-source-agreements
  exit /b %errorlevel%
)

where choco >nul 2>nul
if not errorlevel 1 (
  choco install nodejs-lts -y
  exit /b %errorlevel%
)

echo Could not find winget or Chocolatey to install Node.js automatically.
echo Install Node.js LTS manually from https://nodejs.org/ and run start.bat again.
pause
exit /b 1
