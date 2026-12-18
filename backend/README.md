# VEYRA Backend API (Node.js + SQLite)

Runs a persistent local/production-ready REST API + SQLite database (`backend/veyra.db`) for **VEYRA**, handling:
- **Real Google OAuth 2.0 verification** (`POST /api/auth/google`)
- **Gmail 6-digit OTP verification via Gmail SMTP** (`POST /api/auth/otp/request`, `POST /api/auth/otp/verify`)
- **Persistent SQLite storage** for users, verified Gmail status, saved delivery addresses, registered brand storefronts, custom orders, quotes/escrow updates, and shopping bag.

## Quick Start

```powershell
cd backend
copy .env.example .env
node server.mjs
```

Server starts on `http://localhost:8787`.

## Enabling Real Gmail Login

1. **Google OAuth 2.0 Popup (`Continue with Google`)**:
   - Open [Google Cloud Console -> Credentials](https://console.cloud.google.com/apis/credentials).
   - Create an **OAuth 2.0 Client ID** (Application type: **Web application**).
   - Under **Authorized JavaScript origins**, add `http://localhost` (plus your Flutter web dev port shown in Chrome, e.g. `http://localhost:52000` or run Flutter web with `--web-port=8080` and add `http://localhost:8080`).
   - Set `GOOGLE_CLIENT_ID=your-id.apps.googleusercontent.com` in `backend/.env` (and/or inside `<meta name="google-signin-client_id">` in `web/index.html`).

2. **Real Gmail Inbox OTP Emails**:
   - Enable 2-Step Verification on your sender Gmail account.
   - Create an **App Password** for "Mail".
   - Put `GMAIL_USER=you@gmail.com` and `GMAIL_APP_PASSWORD=xxxx xxxx xxxx xxxx` in `backend/.env`.

