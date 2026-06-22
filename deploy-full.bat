@echo off
setlocal enabledelayedexpansion
title EuroAqua - Full Deployment

REM ===================================================================
REM  EuroAqua - Full Deployment Batch File
REM
REM  What this automates:
REM    Stage 1: Push code to GitHub (triggers Render + Netlify auto-deploy)
REM    Stage 2: Wait for Render backend to go live, capture the URL
REM    Stage 3: Deploy admin panel to Netlify via CLI
REM    Stage 4: Update mobile app with production URL + rebuild APK
REM
REM  One-time browser setup you must do FIRST (only once, ever):
REM    - Create GitHub repo
REM    - Create Render account + PostgreSQL + Web Service
REM    - Create Netlify account + connect repo
REM  See DEPLOYMENT.md for screenshots and details.
REM ===================================================================

set "ROOT=%~dp0"
cd /d "%ROOT%"

echo.
echo  ==========================================================
echo    EuroAqua - Full Deployment
echo  ==========================================================
echo.

REM -- Pre-flight checks --
echo  [CHECK] Verifying tools...
where git >nul 2>nul
if errorlevel 1 (
  echo  [ERROR] Git not found. Install from https://git-scm.com
  pause
  exit /b 1
)
where flutter >nul 2>nul
if errorlevel 1 (
  echo  [ERROR] Flutter not found. Add Flutter to PATH.
  pause
  exit /b 1
)
where node >nul 2>nul
if errorlevel 1 (
  echo  [ERROR] Node.js not found. Install from https://nodejs.org
  pause
  exit /b 1
)
echo  [OK] Git, Flutter, Node all present.
echo.

REM ===================================================================
REM  STAGE 1 - Push to GitHub
REM ===================================================================
:stage1
echo  ----------------------------------------------------------
echo   STAGE 1 of 4: Push code to GitHub
echo  ----------------------------------------------------------
echo.

REM Check if git is initialized
if not exist ".git" (
  echo  [INIT] Initializing git repository...
  git init >nul 2>nul
)

REM Check if remote is configured
git remote get-url origin >nul 2>nul
if errorlevel 1 (
  echo  No GitHub remote configured yet.
  echo  Create a repo at https://github.com/new ^(name it euroaqua^)
  echo.
  set /p "REPO_URL=Paste your GitHub repo URL (https://github.com/USER/euroaqua.git): "
  if "!REPO_URL!"=="" (
    echo  [ERROR] No URL provided. Skipping Stage 1.
    goto stage2
  )
  git remote add origin "!REPO_URL!"
  echo  [OK] Remote added.
)

echo  [PUSH] Adding and committing all files...
git add . >nul 2>nul
git commit -m "EuroAqua spare parts redemption system" >nul 2>nul

echo  [PUSH] Pushing to GitHub...
git branch -M main >nul 2>nul
git push -u origin main
if errorlevel 1 (
  echo.
  echo  [WARN] Push failed. Check your GitHub credentials / repo URL.
  echo  If this is a new repo, make sure it is EMPTY on GitHub.
  echo  After fixing, re-run this script.
)
echo.
echo  [DONE] Stage 1 complete.
echo  Code is on GitHub. Render + Netlify will auto-deploy from here
echo  once they are connected to your repo (see DEPLOYMENT.md).
echo.
pause

REM ===================================================================
REM  STAGE 2 - Render backend
REM ===================================================================
:stage2
cls
echo  ----------------------------------------------------------
echo   STAGE 2 of 4: Render backend
echo  ----------------------------------------------------------
echo.
echo  If you have NOT yet set up Render, do this in your browser:
echo    1. https://render.com  -^> New -^> PostgreSQL (Free)
echo    2. New -^> Web Service -^> connect your euroaqua repo
echo       Root Directory: backend
echo       Build Command : npm install ^&^& npx prisma generate
echo       Start Command: bash start.sh
echo       Add env var DATABASE_URL = your Render PostgreSQL URL
echo    3. Wait for "Live" status, copy your backend URL.
echo.
echo  Full details in DEPLOYMENT.md (Part 2).
echo.
echo  ==========================================================
set /p "BACKEND_URL=Paste your Render backend URL (https://euroaqua-backend.onrender.com): "
if "!BACKEND_URL!"=="" (
  echo  [WARN] No URL entered. You will need to update env.dart manually.
  set "BACKEND_URL=https://euroaqua-backend.onrender.com"
)

REM Verify the backend responds
echo.
echo  [CHECK] Testing backend health endpoint...
curl -s -o nul -w "%%{http_code}" "!BACKEND_URL!/health" > "%TEMP%\ea_status.txt" 2>nul
set /p HTTP_CODE=<"%TEMP%\ea_status.txt"
del "%TEMP%\ea_status.txt" >nul 2>nul
if "!HTTP_CODE!"=="200" (
  echo  [OK] Backend is LIVE and responding.
) else (
  echo  [WARN] Backend returned !HTTP_CODE! - it may still be starting up.
  echo  Free Render services sleep and take ~50 seconds to wake.
  echo  You can continue anyway.
)
echo.
echo  [DONE] Stage 2 complete. Backend URL captured.
echo.
pause

REM ===================================================================
REM  STAGE 3 - Deploy admin to Netlify via CLI
REM ===================================================================
:stage3
cls
echo  ----------------------------------------------------------
echo   STAGE 3 of 4: Admin panel on Netlify
echo  ----------------------------------------------------------
echo.
echo  Two options for Netlify. Pick ONE:
echo.
echo   A) Dashboard (recommended for first time):
echo      https://app.netlify.com -^> Add new site -^> Import
echo      -^> pick euroaqua repo
echo      Base directory : admin
echo      Build command  : flutter build web --release --dart-define=BACKEND_URL=!BACKEND_URL!
echo      Publish dir    : build/web
echo      -^> Deploy site
echo.
echo   B) This script deploys the pre-built admin folder for you
echo      via the Netlify CLI (installs + logs in if needed).
echo.
set /p "NETLIFY_CHOICE=Use dashboard (A) or CLI auto-deploy (B)? [A/B]: "

if /i "!NETLIFY_CHOICE!"=="B" (
  echo.
  echo  [CLI] Checking for Netlify CLI...
  where netlify >nul 2>nul
  if errorlevel 1 (
    echo  [INSTALL] Installing Netlify CLI...
    call npm install -g netlify-cli
    where netlify >nul 2>nul
    if errorlevel 1 (
      echo  [ERROR] Netlify CLI install failed. Use dashboard option (A).
      goto stage3_done
    )
  )
  echo  [CLI] Logging in to Netlify (a browser tab will open)...
  call netlify login
  echo.
  echo  [BUILD] Rebuilding admin web with BACKEND_URL=!BACKEND_URL!...
  cd /d "%ROOT%admin"
  call flutter build web --release --dart-define=BACKEND_URL=!BACKEND_URL!
  if errorlevel 1 (
    echo  [ERROR] Admin build failed.
    cd /d "%ROOT%"
    goto stage3_done
  )
  echo.
  echo  [DEPLOY] Pushing to Netlify...
  call netlify deploy --prod --dir=build\web
  cd /d "%ROOT%"
  echo.
  echo  [DONE] Admin deployed. Netlify printed your site URL above.
) else (
  echo.
  echo  [INFO] Using dashboard. Configure Netlify in your browser.
  echo  After your first dashboard deploy, future git pushes will
  echo  auto-redeploy the admin panel.
)
:stage3_done
echo.
echo  [DONE] Stage 3 complete.
echo.
pause

REM ===================================================================
REM  STAGE 4 - Update mobile app + rebuild APK
REM ===================================================================
:stage4
cls
echo  ----------------------------------------------------------
echo   STAGE 4 of 4: Update mobile app + rebuild APK
echo  ----------------------------------------------------------
echo.
echo  [UPDATE] Writing backend URL into shared/lib/src/env.dart...
set "ENV_FILE=%ROOT%shared\lib\src\env.dart"
if not exist "!ENV_FILE!" (
  echo  [ERROR] !ENV_FILE! not found.
  pause
  exit /b 1
)

REM Rewrite env.dart with the captured backend URL using set-env-url.js helper
node "%ROOT%set-env-url.js" "!BACKEND_URL!" "%ROOT%shared\lib\src\env.dart"
if errorlevel 1 (
  echo  [ERROR] Failed to update env.dart.
  pause
  exit /b 1
)

echo  [OK] env.dart updated with: !BACKEND_URL!
echo.

echo  [BUILD] Building release APK (this takes 5-10 minutes)...
cd /d "%ROOT%mobile"
call flutter build apk --release
if errorlevel 1 (
  echo  [ERROR] APK build failed. Check the errors above.
  cd /d "%ROOT%"
  pause
  exit /b 1
)

REM Copy APK to project root for easy access
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "%ROOT%euroaqua-app.apk" >nul
cd /d "%ROOT%"

echo.
echo  ==========================================================
echo   DEPLOYMENT COMPLETE
echo  ==========================================================
echo.
echo   Backend URL : !BACKEND_URL!
echo   APK file    : %ROOT%euroaqua-app.apk
echo.
echo  Next steps:
echo   - Test backend:  open !BACKEND_URL!/health in a browser
echo   - Test admin:    open your Netlify URL
echo   - Test mobile:   copy euroaqua-app.apk to your phone, install
echo   - Change admin password (see DEPLOYMENT.md)
echo.
pause
exit /b 0
