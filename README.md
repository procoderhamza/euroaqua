# EuroAqua — Loyalty & Rewards Platform

A complete rebuild of the EuroAqua customer loyalty system: customers scan QR codes on Euro Aqua water-filtration products to earn points, then redeem points for rewards. A web admin panel manages everything.

```
euroaqua/
├── backend/   Node.js + Express + Prisma + PostgreSQL API
├── shared/    Dart package: models + typed API client (shared by both apps)
├── mobile/    Flutter Android app (customer-facing)
└── admin/     Flutter Web admin panel
```

---

## Architecture

| Layer | Technology |
|-------|-----------|
| **Mobile app** | Flutter (Android), Provider state, mobile_scanner |
| **Admin panel** | Flutter Web, fl_chart, qr_flutter |
| **Backend API** | Node.js + Express + Prisma ORM |
| **Database** | PostgreSQL 18 |
| **Auth** | Customer: Phone OTP via MSG91 · Admin: Email + Password (JWT) |
| **Shared code** | `shared/` Dart package (models + API client), path-depended by both apps |

Both Flutter projects import `euroaqua_shared` so the data models and API client live in one place.

---

## Prerequisites

Installed during setup (already done on this machine):
- **Flutter 3.44+** at `C:\flutter` (on PATH)
- **Node.js 25+** + npm
- **PostgreSQL 18** — data dir `C:\pgdata`, service `postgresql-18`, port `5432`, password `postgres`

---

## Running Locally

### 1. Start the backend

```bash
cd euroaqua/backend
npm install                 # first time only
npm run db:migrate          # first time only (creates tables)
npm run db:seed             # first time only (loads rewards, products, admin)
npm run dev                 # starts API at http://localhost:4000
```

Backend runs at **http://localhost:4000**. Health check: `GET /health`.

**OTP Dev Mode is ON** by default — OTP codes print to the backend console (no SMS cost). To send real SMS, set `OTP_DEV_MODE=false` and fill in MSG91 keys in `.env` (see below).

### 2. Run the mobile app (Android)

```bash
cd euroaqua/mobile
flutter pub get             # first time only
flutter run                 # connect an Android device or start an emulator first
```

The app points at `http://localhost:4000` by default. On a physical Android device, change the API base URL to your computer's LAN IP (e.g. `http://192.168.x.x:4000`) — see "Configuration" below.

### 3. Run the admin panel (Web)

```bash
cd euroaqua/admin
flutter pub get             # first time only
flutter run -d chrome       # opens admin panel in Chrome
```

Admin login: **admin@euroaqua.com** / **admin123** (from `.env`, change in production).

---

## Testing the Full Flow

1. **Start the backend** (`npm run dev`) — keep it running.
2. **Open the admin panel** (`flutter run -d chrome` in `admin/`), log in.
3. Go to **Products & QR → Generate QR** for a product — this creates genuine, single-use QR codes shown on screen.
4. **Open the mobile app** (`flutter run` in `mobile/`), log in with any 10-digit phone number.
5. The OTP is logged in the **backend console** (DEV OTP line) — enter it to log in.
6. Tap **Scan**, scan one of the QR codes you generated (or use Manual Entry with the token).
7. Points are awarded and verified genuine. Check **Home** for the updated balance.
8. In **Rewards**, redeem a reward — points deduct, a redeem code is generated.
9. Back in the **admin panel**, the scan + redemption appear in Dashboard/Transactions instantly.

---

## Configuration

### Backend (`.env`)

```env
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/euroaqua?schema=public"
JWT_CUSTOMER_SECRET="change-me"
JWT_ADMIN_SECRET="change-me"
OTP_DEV_MODE="true"              # true = log OTP to console, false = real SMS
MSG91_AUTH_KEY=""                # get from msg91.com
MSG91_TEMPLATE_ID=""             # create an OTP template in MSG91
MSG91_SENDER_ID="EUROAQ"
ADMIN_EMAIL="admin@euroaqua.com"
ADMIN_PASSWORD="admin123"
PORT="4000"
```

### Mobile API URL

The app defaults to `http://localhost:4000`. To point at a different backend (e.g. a LAN IP for a real device, or your deployed URL), the `ApiClient` base URL is configurable in `shared/lib/src/api_client.dart`.

---

## "Unlisted Backend URL" Deployment Strategy

The admin panel and API are designed to sit on **private, unguessable URLs** so they aren't discoverable:

- **API**: deploy to Render, fly.io, or a VPS at an obscure path, e.g. `https://api-<random>.onrender.com` or behind a random subdomain. The URL is only known to the app and admin.
- **Admin panel**: build with `flutter build web` and host the static files at another unlisted URL. It's protected by admin login regardless, but the obscure URL is a first layer.
- **Never** put the admin panel on a public, indexed URL. Add `robots.txt` disallow, and don't link it from anywhere public.

### Deploy targets

- **Render.com** (easiest): create a Web Service for the backend (Node, build `npm install`, start `npm start`), add a managed PostgreSQL and set `DATABASE_URL`. Build the admin with `flutter build web` and serve via Render Static Site.
- **fly.io**: use the included Dockerfile pattern (`fly launch`), set secrets with `fly secrets set`.
- **VPS**: run the Node API behind nginx, serve the Flutter Web build from nginx static.

After deploying, update the mobile app's API base URL to the deployed backend URL.

---

## MSG91 (Real SMS OTP)

1. Sign up at **https://msg91.com**.
2. Create an **OTP template** (e.g. `Your EuroAqua verification code is ##OTP##`) and copy the template ID.
3. Get your **Auth Key** from the MSG91 dashboard.
4. Set in `backend/.env`:
   ```env
   OTP_DEV_MODE="false"
   MSG91_AUTH_KEY="your-key"
   MSG91_TEMPLATE_ID="your-template-id"
   MSG91_SENDER_ID="EUROAQ"
   ```
5. Restart the backend. OTPs now send via SMS to Indian (+91) numbers.

---

## Push Notifications (Future: FCM)

The current build uses **in-app notifications** (admin composes → stored in DB → customer sees a bell badge + notifications screen). This needs no Firebase project.

To add **background push** later:
1. Create a Firebase project, add `firebase_messaging` to the mobile app.
2. Register device tokens via the existing `POST /customer/device-token` endpoint (the `DeviceToken` table is already in the schema).
3. Wire the admin "send notification" flow to also push via FCM using stored tokens.

The DB schema and API already support this — only the FCM client + server push call need adding.

---

## QR Codes (Genuine-Product Model)

QR codes are **single-use**. Each code is a unique token tied to a product with a point value. Once scanned, it's marked `scanned` and can't be reused — this verifies the product is genuine and prevents fraud.

- **Admin** generates batches of QR codes per product (Products & QR page) and prints them (the QR images render client-side via `qr_flutter`).
- **Customer** scans → backend validates the token, marks it used, awards points.

---

## Tech Stack Summary

| | |
|---|---|
| **Mobile** | Flutter, Provider, mobile_scanner, google_fonts, url_launcher |
| **Admin** | Flutter Web, Provider, fl_chart, qr_flutter, google_fonts |
| **Shared** | Dart package: http, shared_preferences |
| **Backend** | Express 5, Prisma 6, jsonwebtoken, bcryptjs, helmet, cors, express-rate-limit, axios |
| **Database** | PostgreSQL 18 |

---

## Brand

- **EURO AQUA** · "Health Comes First"
- Primary color `#5562E9` (indigo), lavender accents `#F4F6FF`
- Font: Hanken Grotesk
- Contact: +91 83404 44913 · support@euroaqua.com · euroaquawatersolutions.com
