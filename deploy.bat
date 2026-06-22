@echo off
setlocal enabledelayedexpansion
title EuroAqua - Full Build and Deploy

REM ===================================================================
REM  EuroAqua - Complete Build and Deploy Script
REM
REM  What this does:
REM    1. Runs database migrations
REM    2. Seeds test data (admin, products, QR codes)
REM    3. Builds Admin web panel (static files)
REM    4. Prepares and pushes code to GitHub
REM    5. Starts backend + admin locally so you can test
REM    6. Prints Render.com deploy instructions
REM
REM  What this does NOT do:
REM    - Does NOT build the mobile APK (you do that separately)
REM    - Does NOT create the Render service (one-click in browser)
REM ===================================================================

set "ROOT=%~dp0"

echo.
echo  ==========================================================
echo    EuroAqua - Build and Deploy
echo  ==========================================================
echo.

REM -- Pre-flight checks --
echo  [CHECK] Verifying tools...
where git >nul 2>nul
if errorlevel 1 (
    echo  [FAIL] Git not found. Install from https://git-scm.com
    pause
    exit /b 1
)
where node >nul 2>nul
if errorlevel 1 (
    echo  [FAIL] Node.js not found. Install from https://nodejs.org
    pause
    exit /b 1
)
where flutter >nul 2>nul
if errorlevel 1 (
    echo  [FAIL] Flutter not found. Install from https://docs.flutter.dev
    pause
    exit /b 1
)
echo  [OK] Git, Node.js, Flutter all found.
echo.

REM ===================================================================
REM  STEP 1: Database Migrations
REM ===================================================================
echo  ==========================================================
echo   STEP 1/6 : Database Migrations
echo  ==========================================================
cd /d "%ROOT%backend"
echo  Running migrations...
call npx prisma migrate deploy
if errorlevel 1 (
    echo  [FAIL] Migration failed. Make sure PostgreSQL is running.
    pause
    exit /b 1
)
echo  Generating Prisma client...
call npx prisma generate
echo  [OK] Migrations applied, client generated.
echo.

REM ===================================================================
REM  STEP 2: Seed Database
REM ===================================================================
echo  ==========================================================
echo   STEP 2/6 : Seed Database
echo  ==========================================================
cd /d "%ROOT%backend"
echo  Seeding admin, products, QR codes...
call node prisma/seed.js
echo  [OK] Database seeded.
echo.

REM ===================================================================
REM  STEP 3: Build Admin Web Panel
REM ===================================================================
echo  ==========================================================
echo   STEP 3/6 : Build Admin Web Panel
echo  ==========================================================
cd /d "%ROOT%admin"
echo  Getting dependencies...
call flutter pub get
if errorlevel 1 (
    echo  [FAIL] Flutter pub get failed.
    pause
    exit /b 1
)
echo  Building admin web app...
call flutter build web --release
if errorlevel 1 (
    echo  [FAIL] Admin web build failed.
    pause
    exit /b 1
)
echo  [OK] Admin web build complete.
echo.

REM ===================================================================
REM  STEP 4: Prepare Git Repository
REM ===================================================================
echo  ==========================================================
echo   STEP 4/6 : Prepare Git Repository
echo  ==========================================================
cd /d "%ROOT%"

REM Create .gitignore if missing
if not exist ".gitignore" (
    echo node_modules/ > .gitignore
    echo .dart_tool/ >> .gitignore
    echo build/ >> .gitignore
    echo .env >> .gitignore
    echo .env.local >> .gitignore
    echo *.apk >> .gitignore
    echo mobile/build/ >> .gitignore
    echo admin/build/ >> .gitignore
)

REM Initialize git if needed
if not exist ".git" (
    echo  Initializing git repo...
    call git init
    call git add -A
    call git commit -m "Initial commit: EuroAqua loyalty app"
    echo  [OK] Git repo initialized.
) else (
    echo  Git repo exists, staging changes...
    call git add -A
    call git diff --cached --quiet
    if errorlevel 1 (
        call git commit -m "Update: prepare for Render deploy"
        echo  [OK] Changes committed.
    ) else (
        echo  [OK] No new changes to commit.
    )
)
echo.

REM ===================================================================
REM  STEP 5: Push to GitHub
REM ===================================================================
echo  ==========================================================
echo   STEP 5/6 : Push to GitHub
echo  ==========================================================
cd /d "%ROOT%"

call git remote get-url origin >nul 2>nul
if errorlevel 1 (
    echo.
    echo  ----------------------------------------------------------
    echo   NO GitHub remote found.
    echo.
    echo   You need to create a GitHub repo first:
    echo.
    echo   1. Go to https://github.com/new
    echo   2. Name it: euroaqua
    echo   3. Click "Create repository" (do NOT init with README)
    echo   4. Copy the repo URL shown on the page
    echo.
    echo   Example URL:
    echo   https://github.com/yourname/euroaqua.git
    echo  ----------------------------------------------------------
    echo.
    set /p REMOTE_URL="  Paste your GitHub repo URL here: "
    if "!REMOTE_URL!"=="" (
        echo  [SKIP] No URL provided. You can push later manually.
        echo         Run: git remote add origin YOUR_URL
        echo         Then: git push -u origin main
    ) else (
        call git remote add origin "!REMOTE_URL!"
        call git branch -M main
        call git push -u origin main
        if errorlevel 1 (
            echo  [FAIL] Push failed. Check your GitHub URL and credentials.
        ) else (
            echo  [OK] Code pushed to GitHub!
        )
    )
) else (
    echo  Remote already exists, pushing...
    call git branch -M main
    call git push -u origin main 2>nul
    if errorlevel 1 (
        echo  [WARN] Push may have failed. You can push manually later.
    ) else (
        echo  [OK] Code pushed to GitHub!
    )
)
echo.

REM ===================================================================
REM  STEP 6: Start Backend + Admin Locally
REM ===================================================================
echo  ==========================================================
echo   STEP 6/6 : Start Backend + Admin Locally
echo  ==========================================================

echo  Starting Backend API on port 4000...
start "EuroAqua Backend" cmd /k "cd /d "%ROOT%backend" && title EuroAqua Backend [port 4000] && echo   Backend API: http://localhost:4000 && echo   OTP Dev Mode: ON (codes print here) && echo. && npm start"

echo  Waiting 8 seconds for backend to start...
timeout /t 8 /nobreak >nul

echo  Starting Admin Panel on port 8090...
start "EuroAqua Admin" cmd /k "cd /d "%ROOT%admin" && title EuroAqua Admin [port 8090] && echo   Admin Panel: http://localhost:8090 && echo   Login: admin@euroaqua.com / admin123 && echo. && flutter run -d web-server --web-port 8090"

echo.
echo  [OK] Backend and Admin started in separate windows.
echo.

REM ===================================================================
REM  FINAL SUMMARY
REM ===================================================================
echo.
echo  ==========================================================
echo              EVERYTHING IS RUNNING!
echo  ==========================================================
echo.
echo   Backend API  : http://localhost:4000
echo   Admin Panel  : http://localhost:8090
echo   Admin Login  : admin@euroaqua.com / admin123
echo.
echo  ==========================================================
echo   TEST QR CODES (type these in manual entry):
echo  ==========================================================
echo   EA-ro-solution-grand-star-8348EFE9   (earns Rs.100)
echo   EA-ro-solution-prime-star-4835838A     (earns Rs.50)
echo   EA-always-aqua-12l-FBB59872            (earns Rs.20)
echo.
echo  ==========================================================
echo   TO DEPLOY ON RENDER.COM:
echo  ==========================================================
echo   1. Go to https://dashboard.render.com
echo   2. Sign up with your GitHub account
echo   3. Click "New +" then "Web Service"
echo   4. Connect your euroaqua repo
echo   5. Set these values:
echo.
echo      Root Directory: backend
echo      Build Command:  npm install ^&^& npx prisma generate ^&^& npx prisma migrate deploy
echo      Start Command:  node src/index.js
echo.
echo   6. Create a PostgreSQL database on Render first:
echo      - Click "New +" then "PostgreSQL"
echo      - Name it euroaqua-db
echo      - Copy the "Internal Database URL"
echo.
echo   7. Back in the Web Service, add Environment Variables:
echo      DATABASE_URL         = (paste Internal DB URL from step 6)
echo      JWT_CUSTOMER_SECRET  = any-long-random-string
echo      JWT_ADMIN_SECRET     = any-long-random-string
echo      JWT_EXPIRES_IN       = 7d
echo      OTP_DEV_MODE         = true
echo      ADMIN_EMAIL          = admin@euroaqua.com
echo      ADMIN_PASSWORD       = admin123
echo      PORT                 = 4000
echo      NODE_ENV             = production
echo      RAZORPAY_MODE        = dev
echo.
echo   8. Click "Manual Deploy" then "Deploy latest commit"
echo   9. Wait 2 minutes. Your URL will be:
echo      https://euroaqua.onrender.com
echo.
echo  ==========================================================
echo   TO BUILD MOBILE APK (run separately when ready):
echo  ==========================================================
echo   cd C:\Users\abuha\ZCodeProject\euroaqua\mobile
echo   flutter build apk --release
echo.
echo   APK location:
echo   mobile\build\app\outputs\flutter-apk\app-release.apk
echo.
echo  ==========================================================

pause
