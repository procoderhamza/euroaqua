# EuroAqua Deployment Guide

This guide covers deploying the **backend** to Render.com and the **admin panel** to Netlify.com. After both are deployed, you'll update one config line and rebuild the mobile APK so the app talks to your live backend.

---

## Architecture

```
┌─────────────────┐        ┌──────────────────┐        ┌─────────────────┐
│  Mobile App     │──────▶│  Backend API     │──────▶│  PostgreSQL DB  │
│  (Android APK)  │  HTTPS │  (Render.com)    │        │  (Render.com)   │
└─────────────────┘        └──────────────────┘        └─────────────────┘
                                    ▲
                                    │
┌─────────────────┐        ┌──────────────────┐
│  Admin Panel    │──────▶│  Backend API     │
│  (Netlify.com)  │  HTTPS │  (Render.com)    │
└─────────────────┘        └──────────────────┘
```

- **Backend** → Render.com (Node.js Web Service)
- **Database** → Render.com (PostgreSQL)
- **Admin Panel** → Netlify.com (static Flutter Web)
- **Mobile App** → Distributed as APK (no hosting needed)

---

## Part 1 — Push Your Code to GitHub

Render and Netlify both deploy from a GitHub repo. You need one first.

1. Create a free account at **github.com** if you don't have one.
2. Go to **https://github.com/new** and create a new repository named `euroaqua` (private is fine).
3. In your project folder, run:

```bash
cd C:\Users\abuha\ZCodeProject\euroaqua
git init
git add .
git commit -m "EuroAqua loyalty app - spare parts redemption"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/euroaqua.git
git push -u origin main
```

> Replace `YOUR_USERNAME` with your GitHub username.

---

## Part 2 — Deploy the Backend to Render.com

### Step 1: Create the Database

1. Go to **https://render.com** and sign up (free, no credit card needed).
2. Click **New +** → **PostgreSQL**.
3. Fill in:
   - **Name:** `euroaqua-db`
   - **Database:** `euroaqua`
   - **User:** leave default
   - **Region:** closest to you (e.g. `Mumbai` or `Singapore`)
   - **Plan:** **Free** (free forever, DB resets after 90 days — fine for testing)
4. Click **Create Database**.
5. Once created, find the **Internal Database URL** and **External Database URL** — copy the **External** one. It looks like:
   ```
   postgresql://euroaqua_user:AbCd1234@dpg-xxxxx.mysql.render.com/euroaqua
   ```

### Step 2: Create the Backend Web Service

1. From your Render dashboard, click **New +** → **Web Service**.
2. Choose **Build and deploy from a Git repository** → click **Next**.
3. Connect your GitHub account and select your `euroaqua` repo.
4. Configure:
   - **Name:** `euroaqua-backend`
   - **Region:** same as your database
   - **Runtime:** Node (auto-detected)
   - **Root Directory:** `backend`
   - **Build Command:** `npm install && npx prisma generate`
   - **Start Command:** `bash start.sh`
   - **Instance Type:** **Free**
5. Scroll down to **Environment Variables** and add:

   | Key              | Value                                                |
   |------------------|------------------------------------------------------|
   | `DATABASE_URL`   | (paste the External Database URL from Step 1)        |
   | `JWT_SECRET`     | `euroaqua-super-secret-key-change-me`               |
   | `JWT_ADMIN_SECRET` | `euroaqua-admin-super-secret-key-change-me`       |
   | `OTP_DEV_MODE`   | `true`  (keep this for now — OTPs print to logs)     |
   | `ADMIN_EMAIL`    | `admin@euroaqua.com`                                |
   | `ADMIN_PASSWORD` | `admin123`  (change later!)                          |
   | `NODE_ENV`       | `production`                                         |

6. Click **Create Web Service**.

Render will now:
- Clone your repo
- Run `npm install`
- Generate the Prisma client
- Run `bash start.sh` which applies migrations, seeds the DB, and starts the server

This takes 3–5 minutes. Watch the **Logs** tab — when you see:
```
🚀 EuroAqua API running on http://0.0.0.0:10000
```
you're live. 🎉

### Step 3: Note Your Backend URL

At the top of your Render service page, you'll see a URL like:
```
https://euroaqua-backend.onrender.com
```
**Copy this** — you'll need it for the admin panel and mobile app.

Test it in your browser:
```
https://euroaqua-backend.onrender.com/health
```
Should return `{"status":"ok","timestamp":"..."}`.

---

## Part 3 — Deploy the Admin Panel to Netlify.com

### Step 1: Connect to Netlify

1. Go to **https://netlify.com** and sign up (free, no credit card).
2. From the dashboard, click **Add new site** → **Import an existing project**.
3. Choose **GitHub** and authorize Netlify.
4. Select your `euroaqua` repository.

### Step 2: Configure the Build

Set these fields:

- **Base directory:** `admin`
- **Build command:** `flutter build web --release --dart-define=BACKEND_URL=https://euroaqua-backend.onrender.com`
- **Publish directory:** `build/web`

> ⚠️ Replace `https://euroaqua-backend.onrender.com` with your **actual Render URL** from Part 2.

### Step 3: Set Flutter on Netlify

Netlify doesn't have Flutter pre-installed. You need to add a small plugin that installs Flutter during build.

1. Create file `admin/netlify/plugins/flutter.sh` — but easier: use the official approach. Add this to your repo as `admin/netlify.toml` (already created for you):

```toml
[build]
  publish = "build/web"
  command = "curl -sL https://raw.githubusercontent.com/nikki93/flutter-netlify/master/install.sh | bash && flutter build web --release --dart-define=BACKEND_URL=https://euroaqua-backend.onrender.com"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

> ⚠️ Again, replace the Render URL with your actual one.

2. Click **Deploy site**.

The first build takes 8–12 minutes (downloads Flutter SDK). Watch the **Deploy log** — when you see `Site deployed`, you're live.

Netlify gives you a URL like:
```
https://euroaqua-admin.netlify.app
```

### Step 4: Log In

Open your Netlify URL and log in:
- **Email:** `admin@euroaqua.com`
- **Password:** `admin123`

You should see the dashboard. The admin panel talks to your Render backend.

---

## Part 4 — Rebuild the Mobile APK with Production URL

Now update the mobile app to point to your live backend.

1. Edit `shared/lib/src/env.dart` and change the default URL:

```dart
static const String backendUrl = String.fromEnvironment(
  'BACKEND_URL',
  defaultValue: 'https://euroaqua-backend.onrender.com',  // ← your Render URL
);
```

2. Rebuild the APK:

```bash
cd C:\Users\abuha\ZCodeProject\euroaqua\mobile
flutter build apk --release
```

3. The APK will be at:
```
mobile\build\app\outputs\flutter-apk\app-release.apk
```

4. Share this APK with your customers (WhatsApp, Google Drive, your website). They install it like any Android app.

---

## Part 5 — Distributing the Mobile App

### Option A: Direct APK Install (Easiest)
- Share the APK file via WhatsApp / Drive / your website.
- Users enable "Install from unknown sources" and tap the file.
- No app store needed. Free. Works immediately.

### Option B: Google Play Store (Official)
- Costs **$25 one-time** for a Google Play Developer account.
- Upload the `.aab` (App Bundle) file:

```bash
cd C:\Users\abuha\ZCodeProject\euroaqua\mobile
flutter build appbundle --release
```
- File will be at `mobile/build/app/outputs/bundle/release/app-release.aab`.
- Upload at **https://play.google.com/console**.
- Takes 1–7 days for Google to review before it's live.

---

## Default Admin Login

```
Email:    admin@euroaqua.com
Password: admin123
```

⚠️ **Change this immediately after deploying.** Edit `backend/prisma/seed.js` to change the credentials before deploying, or run this one-time command against your Render DB:

```bash
node -e "
const {PrismaClient} = require('@prisma/client');
const bcrypt = require('bcryptjs');
const prisma = new PrismaClient();
(async () => {
  const hash = await bcrypt.hash('YOUR_NEW_PASSWORD', 12);
  await prisma.admin.update({where:{email:'admin@euroaqua.com'}, data:{passwordHash: hash}});
  console.log('Password updated');
})();
"
```

---

## OTP Setup (Optional — for real SMS)

By default, OTPs are in **dev mode** — they print to the Render logs. Users can't see them. For real users, integrate MSG91:

1. Sign up at **https://msg91.com**.
2. Add credits (₹500 ≈ 5,000 SMS).
3. Get your **Auth Key** from the dashboard.
4. Add env vars to your Render backend:
   ```
   OTP_DEV_MODE=false
   MSG91_AUTH_KEY=your_msg91_auth_key
   MSG91_TEMPLATE_ID=your_template_id
   ```
5. Redeploy. Users now get real SMS OTPs.

---

## Troubleshooting

**Backend won't start on Render:**
- Check Logs tab for errors.
- Confirm `DATABASE_URL` env var is set and is the **External** URL.
- Confirm the database is in the same region as the backend.

**Admin panel shows "Failed to load" on Netlify:**
- Open browser DevTools → Network tab → see what URL it's trying to hit.
- Make sure `BACKEND_URL` in the Netlify build command is correct.
- Make sure backend `/health` endpoint works.

**Mobile app can't connect:**
- Make sure the backend URL in `env.dart` starts with `https://` (Android blocks plain `http://` by default).
- Test the URL in a phone browser first.

**CORS errors in admin:**
- The backend allows all origins in dev mode. For production, you can restrict in `backend/src/index.js`.

---

## File Locations Summary

| Component | Location |
|-----------|----------|
| APK (ready to install) | `euroaqua-app.apk` (root) |
| Mobile source | `mobile/` |
| Admin source | `admin/` |
| Backend source | `backend/` |
| Shared code | `shared/` |
| Deploy script | `deploy.bat` |

---

## Quick Deploy Checklist

- [ ] Code pushed to GitHub
- [ ] PostgreSQL created on Render
- [ ] Backend deployed on Render, `/health` returns OK
- [ ] Backend URL copied (e.g. `https://euroaqua-backend.onrender.com`)
- [ ] Admin deployed on Netlify with `BACKEND_URL` set to Render URL
- [ ] Admin login works (`admin@euroaqua.com` / `admin123`)
- [ ] `env.dart` updated with Render URL
- [ ] APK rebuilt with production URL
- [ ] APK tested on a real phone
- [ ] Admin password changed
