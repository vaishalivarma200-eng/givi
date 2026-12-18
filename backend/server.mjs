import crypto from 'node:crypto';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import tls from 'node:tls';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ENV_PATH = path.join(__dirname, '.env');
const SECRET_PATH = path.join(__dirname, '.session_secret');
const DB_PATH = path.join(__dirname, 'veyra.db');

function loadEnvFile(filePath) {
  const result = {};
  if (!fs.existsSync(filePath)) return result;
  const raw = fs.readFileSync(filePath, 'utf8');
  for (const line of raw.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const eq = trimmed.indexOf('=');
    if (eq === -1) continue;
    const key = trimmed.slice(0, eq).trim();
    let val = trimmed.slice(eq + 1).trim();
    if (
      (val.startsWith('"') && val.endsWith('"')) ||
      (val.startsWith("'") && val.endsWith("'"))
    ) {
      val = val.slice(1, -1);
    }
    result[key] = val;
  }
  return result;
}

const fileEnv = loadEnvFile(ENV_PATH);
const PORT = Number(process.env.PORT || fileEnv.PORT || 8787);
let GOOGLE_CLIENT_ID = (process.env.GOOGLE_CLIENT_ID || fileEnv.GOOGLE_CLIENT_ID || '').trim();
const GMAIL_USER = (process.env.GMAIL_USER || fileEnv.GMAIL_USER || '').trim();
const GMAIL_APP_PASSWORD = (process.env.GMAIL_APP_PASSWORD || fileEnv.GMAIL_APP_PASSWORD || '').replace(/\s+/g, '');

function loadOrCreateSecret() {
  if (process.env.SESSION_SECRET || fileEnv.SESSION_SECRET) {
    return (process.env.SESSION_SECRET || fileEnv.SESSION_SECRET).trim();
  }
  if (fs.existsSync(SECRET_PATH)) {
    return fs.readFileSync(SECRET_PATH, 'utf8').trim();
  }
  const secret = crypto.randomBytes(32).toString('hex');
  fs.writeFileSync(SECRET_PATH, secret, 'utf8');
  return secret;
}

const SESSION_SECRET = loadOrCreateSecret();

// Initialize SQLite database
const db = new DatabaseSync(DB_PATH);
db.exec(`
  PRAGMA journal_mode = WAL;
  CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'customer',
    phone TEXT NOT NULL DEFAULT '',
    upi TEXT NOT NULL DEFAULT '',
    gmail_verified INTEGER NOT NULL DEFAULT 0,
    google_sub TEXT,
    avatar_url TEXT,
    seller_creator_id TEXT DEFAULT 'c1',
    wallet_balance_inr INTEGER NOT NULL DEFAULT 850,
    dark_mode INTEGER NOT NULL DEFAULT 0,
    language TEXT NOT NULL DEFAULT 'EN',
    order_alerts INTEGER NOT NULL DEFAULT 1,
    drop_alerts INTEGER NOT NULL DEFAULT 1,
    two_factor INTEGER NOT NULL DEFAULT 1,
    cod_preferred INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS email_otps (
    id TEXT PRIMARY KEY,
    email TEXT NOT NULL,
    code_hash TEXT NOT NULL,
    expires_at INTEGER NOT NULL,
    attempts INTEGER NOT NULL DEFAULT 0,
    verified_at INTEGER
  );

  CREATE TABLE IF NOT EXISTS addresses (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    label TEXT NOT NULL,
    recipient_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    address_line TEXT NOT NULL,
    city_pin TEXT NOT NULL,
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS custom_creators (
    id TEXT PRIMARY KEY,
    owner_user_id TEXT NOT NULL,
    payload_json TEXT NOT NULL,
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS custom_orders (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    payload_json TEXT NOT NULL,
    updated_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS bag_state (
    user_id TEXT PRIMARY KEY,
    items_json TEXT NOT NULL DEFAULT '[]',
    coupon TEXT NOT NULL DEFAULT '',
    gift_wrap INTEGER NOT NULL DEFAULT 0,
    updated_at TEXT NOT NULL
  );
`);

// HMAC Session Token Helpers
function b64Url(input) {
  return Buffer.from(input).toString('base64url');
}

function signToken(user) {
  const header = b64Url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = b64Url(
    JSON.stringify({
      sub: user.id,
      email: user.email,
      exp: Math.floor(Date.now() / 1000) + 60 * 60 * 24 * 30,
    }),
  );
  const sig = crypto
    .createHmac('sha256', SESSION_SECRET)
    .update(`${header}.${payload}`)
    .digest('base64url');
  return `${header}.${payload}.${sig}`;
}

function verifyToken(token) {
  if (!token) return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, payload, sig] = parts;
  const expected = crypto
    .createHmac('sha256', SESSION_SECRET)
    .update(`${header}.${payload}`)
    .digest('base64url');
  const sigBuf = Buffer.from(sig);
  const expBuf = Buffer.from(expected);
  if (sigBuf.length !== expBuf.length || !crypto.timingSafeEqual(sigBuf, expBuf)) {
    return null;
  }
  try {
    const decoded = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    if (!decoded.sub || decoded.exp < Math.floor(Date.now() / 1000)) return null;
    return decoded;
  } catch {
    return null;
  }
}

function hashOtp(email, code) {
  return crypto
    .createHash('sha256')
    .update(`${email.toLowerCase()}:${code}:${SESSION_SECRET}`)
    .digest('hex');
}

function maskEmail(email) {
  const [local, domain] = email.split('@');
  if (!domain) return email;
  const visible = local.slice(0, Math.min(2, local.length));
  return `${visible}***@${domain}`;
}

function defaultUpiFromEmail(email) {
  const prefix = email.split('@')[0].replace(/[^a-zA-Z0-9._]/g, '');
  return `${prefix || 'member'}@okicici`;
}

// Minimal Pure-Node TLS SMTP Client for Gmail App Passwords (smtp.gmail.com:465)
async function sendGmailSmtp({ to, subject, textBody }) {
  if (!GMAIL_USER || !GMAIL_APP_PASSWORD) {
    return { sent: false, reason: 'not_configured' };
  }

  return new Promise((resolve, reject) => {
    const socket = tls.connect(465, 'smtp.gmail.com', { servername: 'smtp.gmail.com' });
    socket.setEncoding('utf8');
    let buffer = '';
    const queue = [];

    const readReply = () =>
      new Promise((res) => {
        const check = () => {
          const lines = buffer.split(/\r?\n/);
          for (let i = 0; i < lines.length - 1; i++) {
            const line = lines[i];
            if (/^\d{3} /.test(line)) {
              const code = Number(line.slice(0, 3));
              buffer = lines.slice(i + 1).join('\r\n');
              res({ code, line });
              return true;
            }
          }
          return false;
        };
        if (!check()) {
          queue.push(check);
        }
      });

    socket.on('data', (chunk) => {
      buffer += chunk;
      while (queue.length > 0 && queue[0]()) {
        queue.shift();
      }
    });

    socket.on('error', (err) => reject(err));
    socket.setTimeout(12000, () => {
      socket.destroy();
      reject(new Error('Gmail SMTP connection timed out'));
    });

    const cmd = async (line, expectedPrefix) => {
      if (line !== null) socket.write(`${line}\r\n`);
      const reply = await readReply();
      if (!String(reply.code).startsWith(String(expectedPrefix))) {
        throw new Error(`SMTP error (${reply.code}): ${reply.line}`);
      }
      return reply;
    };

    (async () => {
      try {
        await cmd(null, 2);
        await cmd('EHLO givi.local', 2);
        await cmd('AUTH LOGIN', 3);
        await cmd(Buffer.from(GMAIL_USER).toString('base64'), 3);
        await cmd(Buffer.from(GMAIL_APP_PASSWORD).toString('base64'), 2);
        await cmd(`MAIL FROM:<${GMAIL_USER}>`, 2);
        await cmd(`RCPT TO:<${to}>`, 2);
        await cmd('DATA', 3);
        const msg = [
          `From: "GIVI Verification" <${GMAIL_USER}>`,
          `To: <${to}>`,
          `Subject: ${subject}`,
          'MIME-Version: 1.0',
          'Content-Type: text/plain; charset=UTF-8',
          '',
          textBody,
          '.',
        ].join('\r\n');
        await cmd(msg, 2);
        await cmd('QUIT', 2);
        socket.end();
        resolve({ sent: true });
      } catch (err) {
        socket.destroy();
        reject(err);
      }
    })();
  });
}

function serializeUser(row) {
  return {
    id: row.id,
    email: row.email,
    name: row.name,
    role: row.role,
    phone: row.phone,
    upi: row.upi,
    gmailVerified: Boolean(row.gmail_verified),
    googleSub: row.google_sub || null,
    avatarUrl: row.avatar_url || null,
    sellerCreatorId: row.seller_creator_id || 'c1',
    walletBalanceInr: row.wallet_balance_inr,
    darkMode: Boolean(row.dark_mode),
    language: row.language,
    orderAlerts: Boolean(row.order_alerts),
    dropAlerts: Boolean(row.drop_alerts),
    twoFactor: Boolean(row.two_factor),
    codPreferred: Boolean(row.cod_preferred),
  };
}

function getHydrationBundle(userRow) {
  const addresses = db
    .prepare('SELECT id, label, recipient_name, phone, address_line, city_pin FROM addresses WHERE user_id = ? ORDER BY created_at DESC')
    .all(userRow.id)
    .map((a) => ({
      id: a.id,
      label: a.label,
      recipientName: a.recipient_name,
      phone: a.phone,
      addressLine: a.address_line,
      cityPin: a.city_pin,
    }));

  const orders = db
    .prepare('SELECT payload_json FROM custom_orders WHERE user_id = ? ORDER BY updated_at DESC')
    .all(userRow.id)
    .map((r) => JSON.parse(r.payload_json));

  const creators = db
    .prepare('SELECT payload_json FROM custom_creators ORDER BY created_at DESC')
    .all()
    .map((r) => JSON.parse(r.payload_json));

  const bagRow = db
    .prepare('SELECT items_json, coupon, gift_wrap FROM bag_state WHERE user_id = ?')
    .get(userRow.id);

  return {
    user: serializeUser(userRow),
    addresses,
    orders,
    creators,
    bag: bagRow
      ? {
          items: JSON.parse(bagRow.items_json),
          coupon: bagRow.coupon,
          giftWrap: Boolean(bagRow.gift_wrap),
        }
      : { items: [], coupon: '', giftWrap: false },
  };
}

function upsertUser({
  email,
  name,
  role = 'customer',
  phone = '',
  gmailVerified = false,
  googleSub = null,
  avatarUrl = null,
  sellerCreatorId = null,
}) {
  const cleanEmail = email.trim().toLowerCase();
  const now = new Date().toISOString();
  const existing = db.prepare('SELECT * FROM users WHERE email = ?').get(cleanEmail);
  if (existing) {
    const nextName = name && name.trim().length > 0 ? name.trim() : existing.name;
    const nextPhone = phone && phone.trim().length > 0 ? phone.trim() : existing.phone;
    const nextVerified = gmailVerified ? 1 : existing.gmail_verified;
    const nextSub = googleSub || existing.google_sub;
    const nextAvatar = avatarUrl || existing.avatar_url;
    const nextCreator = sellerCreatorId || existing.seller_creator_id;
    db.prepare(`
      UPDATE users
      SET name = ?, role = ?, phone = ?, gmail_verified = ?, google_sub = ?,
          avatar_url = ?, seller_creator_id = ?, updated_at = ?
      WHERE id = ?
    `).run(nextName, role, nextPhone, nextVerified, nextSub, nextAvatar, nextCreator, now, existing.id);
    return db.prepare('SELECT * FROM users WHERE id = ?').get(existing.id);
  }

  const id = `usr_${crypto.randomUUID()}`;
  const upi = defaultUpiFromEmail(cleanEmail);
  db.prepare(`
    INSERT INTO users (id, email, name, role, phone, upi, gmail_verified, google_sub, avatar_url, seller_creator_id, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    id,
    cleanEmail,
    (name || cleanEmail.split('@')[0]).trim(),
    role,
    phone || '',
    upi,
    gmailVerified ? 1 : 0,
    googleSub,
    avatarUrl,
    sellerCreatorId || 'c1',
    now,
    now,
  );
  return db.prepare('SELECT * FROM users WHERE id = ?').get(id);
}

function sendJson(res, status, data) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  });
  res.end(JSON.stringify(data));
}

async function readBody(req) {
  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > 1024 * 1024) throw new Error('Payload too large');
    chunks.push(chunk);
  }
  const text = Buffer.concat(chunks).toString('utf8');
  return text ? JSON.parse(text) : {};
}

function requireAuth(req) {
  const auth = req.headers.authorization || '';
  const token = auth.startsWith('Bearer ') ? auth.slice(7).trim() : '';
  const decoded = verifyToken(token);
  if (!decoded) return null;
  return db.prepare('SELECT * FROM users WHERE id = ?').get(decoded.sub) || null;
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
    });
    res.end();
    return;
  }

  const url = new URL(req.url || '/', `http://localhost:${PORT}`);
  const route = url.pathname;

  try {
    if (req.method === 'GET' && route === '/api/health') {
      return sendJson(res, 200, {
        ok: true,
        database: 'sqlite',
        googleOAuthConfigured: Boolean(GOOGLE_CLIENT_ID),
        googleClientId: GOOGLE_CLIENT_ID || null,
        gmailSmtpConfigured: Boolean(GMAIL_USER && GMAIL_APP_PASSWORD),
        gmailSender: GMAIL_USER ? maskEmail(GMAIL_USER) : null,
      });
    }

    // Real Google OAuth ID-Token or Access-Token verification
    if (req.method === 'POST' && route === '/api/auth/google') {
      const body = await readBody(req);
      const { idToken, accessToken, role = 'customer', phone = '', sellerCreatorId, creatorPayload } = body;
      if (!idToken && !accessToken) {
        return sendJson(res, 400, { error: 'Missing Google idToken or accessToken.' });
      }

      let profile;
      if (idToken) {
        const gRes = await fetch(
          `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`,
        );
        if (!gRes.ok) {
          return sendJson(res, 401, { error: 'Google rejected the ID token.' });
        }
        const info = await gRes.json();
        if (GOOGLE_CLIENT_ID && info.aud !== GOOGLE_CLIENT_ID) {
          return sendJson(res, 401, { error: 'Token audience mismatch for configured Google Client ID.' });
        }
        if (info.email_verified !== 'true' && info.email_verified !== true) {
          return sendJson(res, 401, { error: 'Google account email is not verified.' });
        }
        profile = {
          email: info.email,
          name: info.name || info.given_name || info.email.split('@')[0],
          sub: info.sub,
          picture: info.picture || null,
        };
      } else {
        const uRes = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
          headers: { Authorization: `Bearer ${accessToken}` },
        });
        if (!uRes.ok) {
          return sendJson(res, 401, { error: 'Google rejected the OAuth access token.' });
        }
        const info = await uRes.json();
        if (!info.email || info.email_verified === false) {
          return sendJson(res, 401, { error: 'Google account email could not be verified.' });
        }
        profile = {
          email: info.email,
          name: info.name || info.given_name || info.email.split('@')[0],
          sub: info.sub,
          picture: info.picture || null,
        };
      }

      const user = upsertUser({
        email: profile.email,
        name: profile.name,
        role,
        phone,
        gmailVerified: true,
        googleSub: profile.sub,
        avatarUrl: profile.picture,
        sellerCreatorId,
      });

      if (creatorPayload && creatorPayload.id) {
        db.prepare('INSERT OR REPLACE INTO custom_creators (id, owner_user_id, payload_json, created_at) VALUES (?, ?, ?, ?)')
          .run(creatorPayload.id, user.id, JSON.stringify(creatorPayload), new Date().toISOString());
      }

      const token = signToken(user);
      return sendJson(res, 200, { token, ...getHydrationBundle(user) });
    }

    // Request 6-digit OTP to verify ownership of a real Gmail / email address
    if (req.method === 'POST' && route === '/api/auth/otp/request') {
      const body = await readBody(req);
      const email = (body.email || '').trim().toLowerCase();
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
        return sendJson(res, 400, { error: 'Enter a valid Gmail or email address.' });
      }

      const code = String(crypto.randomInt(100000, 999999));
      const id = `otp_${crypto.randomUUID()}`;
      const expiresAt = Date.now() + 10 * 60 * 1000;
      db.prepare('INSERT INTO email_otps (id, email, code_hash, expires_at) VALUES (?, ?, ?, ?)')
        .run(id, email, hashOtp(email, code), expiresAt);

      if (GMAIL_USER && GMAIL_APP_PASSWORD) {
        try {
          await sendGmailSmtp({
            to: email,
            subject: `GIVI Verification Code: ${code}`,
            textBody: `Namaste,\n\nYour GIVI Gmail verification code is: ${code}\n\nThis code expires in 10 minutes. Enter it in the GIVI app to verify and link your account.\n`,
          });
          return sendJson(res, 200, {
            ok: true,
            deliveryMode: 'gmail_smtp',
            message: `6-digit verification code emailed to ${maskEmail(email)} via Gmail SMTP.`,
          });
        } catch (smtpErr) {
          return sendJson(res, 502, {
            error: `Gmail SMTP delivery failed: ${smtpErr.message}`,
          });
        }
      }

      console.log(`[GIVI OTP] Sandbox code for ${email}: ${code}`);
      return sendJson(res, 200, {
        ok: true,
        deliveryMode: 'local_sandbox',
        devOtp: code,
        smtpConfigured: false,
        message: 'Gmail SMTP not configured in backend/.env yet — generated verifiable backend OTP.',
      });
    }

    // Verify 6-digit OTP and sign in / link Gmail
    if (req.method === 'POST' && route === '/api/auth/otp/verify') {
      const body = await readBody(req);
      const email = (body.email || '').trim().toLowerCase();
      const code = (body.code || '').trim();
      if (!email || !/^\d{6}$/.test(code)) {
        return sendJson(res, 400, { error: 'Enter the 6-digit verification code.' });
      }

      const row = db
        .prepare('SELECT * FROM email_otps WHERE email = ? AND verified_at IS NULL ORDER BY expires_at DESC LIMIT 1')
        .get(email);
      if (!row || row.expires_at < Date.now()) {
        return sendJson(res, 400, { error: 'Verification code expired. Please request a new code.' });
      }
      if (row.attempts >= 5) {
        return sendJson(res, 429, { error: 'Too many invalid attempts. Request a new OTP.' });
      }
      if (row.code_hash !== hashOtp(email, code)) {
        db.prepare('UPDATE email_otps SET attempts = attempts + 1 WHERE id = ?').run(row.id);
        return sendJson(res, 401, { error: 'Incorrect verification code.' });
      }

      db.prepare('UPDATE email_otps SET verified_at = ? WHERE id = ?').run(Date.now(), row.id);

      const user = upsertUser({
        email,
        name: body.name,
        role: body.role || 'customer',
        phone: body.phone || '',
        gmailVerified: true,
        sellerCreatorId: body.sellerCreatorId,
      });

      if (body.creatorPayload && body.creatorPayload.id) {
        db.prepare('INSERT OR REPLACE INTO custom_creators (id, owner_user_id, payload_json, created_at) VALUES (?, ?, ?, ?)')
          .run(body.creatorPayload.id, user.id, JSON.stringify(body.creatorPayload), new Date().toISOString());
      }

      const token = signToken(user);
      return sendJson(res, 200, { token, ...getHydrationBundle(user) });
    }

    // Standard email session creation (Persists to SQLite, marks gmailVerified=false until OAuth/OTP)
    if (req.method === 'POST' && route === '/api/auth/session') {
      const body = await readBody(req);
      const email = (body.email || '').trim().toLowerCase();
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
        return sendJson(res, 400, { error: 'Valid email is required.' });
      }
      const user = upsertUser({
        email,
        name: body.name,
        role: body.role || 'customer',
        phone: body.phone || '',
        gmailVerified: false,
        sellerCreatorId: body.sellerCreatorId,
      });
      if (body.creatorPayload && body.creatorPayload.id) {
        db.prepare('INSERT OR REPLACE INTO custom_creators (id, owner_user_id, payload_json, created_at) VALUES (?, ?, ?, ?)')
          .run(body.creatorPayload.id, user.id, JSON.stringify(body.creatorPayload), new Date().toISOString());
      }
      const token = signToken(user);
      return sendJson(res, 200, { token, ...getHydrationBundle(user) });
    }

    // Local convenience endpoint to configure Google OAuth Client ID (public client ID only)
    if (req.method === 'POST' && route === '/api/config/google-client-id') {
      const remote = req.socket.remoteAddress || '';
      if (!remote.includes('127.0.0.1') && !remote.includes('::1')) {
        return sendJson(res, 403, { error: 'Localhost only.' });
      }
      const body = await readBody(req);
      const clientId = (body.clientId || '').trim();
      if (!clientId.endsWith('.apps.googleusercontent.com')) {
        return sendJson(res, 400, { error: 'Expected a Web Client ID ending in .apps.googleusercontent.com' });
      }
      GOOGLE_CLIENT_ID = clientId;
      const existing = fs.existsSync(ENV_PATH) ? fs.readFileSync(ENV_PATH, 'utf8') : '';
      const lines = existing.split(/\r?\n/).filter((l) => !l.startsWith('GOOGLE_CLIENT_ID='));
      lines.push(`GOOGLE_CLIENT_ID=${clientId}`);
      fs.writeFileSync(ENV_PATH, `${lines.filter(Boolean).join('\n')}\n`, 'utf8');
      return sendJson(res, 200, { ok: true, googleClientId: GOOGLE_CLIENT_ID });
    }

    // Protected routes
    const user = requireAuth(req);
    if (!user) {
      return sendJson(res, 401, { error: 'Authentication required.' });
    }

    if (req.method === 'GET' && route === '/api/auth/me') {
      return sendJson(res, 200, getHydrationBundle(user));
    }

    if (req.method === 'PATCH' && route === '/api/profile') {
      const body = await readBody(req);
      const now = new Date().toISOString();
      db.prepare(`
        UPDATE users SET
          name = COALESCE(?, name),
          phone = COALESCE(?, phone),
          upi = COALESCE(?, upi),
          role = COALESCE(?, role),
          seller_creator_id = COALESCE(?, seller_creator_id),
          dark_mode = COALESCE(?, dark_mode),
          language = COALESCE(?, language),
          order_alerts = COALESCE(?, order_alerts),
          drop_alerts = COALESCE(?, drop_alerts),
          two_factor = COALESCE(?, two_factor),
          cod_preferred = COALESCE(?, cod_preferred),
          updated_at = ?
        WHERE id = ?
      `).run(
        body.name ?? null,
        body.phone ?? null,
        body.upi ?? null,
        body.role ?? null,
        body.sellerCreatorId ?? null,
        body.darkMode === undefined ? null : (body.darkMode ? 1 : 0),
        body.language ?? null,
        body.orderAlerts === undefined ? null : (body.orderAlerts ? 1 : 0),
        body.dropAlerts === undefined ? null : (body.dropAlerts ? 1 : 0),
        body.twoFactor === undefined ? null : (body.twoFactor ? 1 : 0),
        body.codPreferred === undefined ? null : (body.codPreferred ? 1 : 0),
        now,
        user.id,
      );
      const fresh = db.prepare('SELECT * FROM users WHERE id = ?').get(user.id);
      return sendJson(res, 200, { user: serializeUser(fresh) });
    }

    if (req.method === 'POST' && route === '/api/addresses') {
      const body = await readBody(req);
      const id = body.id || `addr_${crypto.randomUUID()}`;
      db.prepare(`
        INSERT OR REPLACE INTO addresses (id, user_id, label, recipient_name, phone, address_line, city_pin, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      `).run(
        id,
        user.id,
        body.label || 'Home',
        body.recipientName || user.name,
        body.phone || user.phone,
        body.addressLine || '',
        body.cityPin || '',
        new Date().toISOString(),
      );
      return sendJson(res, 201, { ok: true, id });
    }

    if (req.method === 'POST' && route === '/api/creators') {
      const body = await readBody(req);
      if (!body.id) return sendJson(res, 400, { error: 'Creator id required.' });
      db.prepare('INSERT OR REPLACE INTO custom_creators (id, owner_user_id, payload_json, created_at) VALUES (?, ?, ?, ?)')
        .run(body.id, user.id, JSON.stringify(body), new Date().toISOString());
      return sendJson(res, 201, { ok: true, id: body.id });
    }

    if (req.method === 'POST' && route === '/api/orders') {
      const body = await readBody(req);
      if (!body.id) return sendJson(res, 400, { error: 'Order id required.' });
      db.prepare('INSERT OR REPLACE INTO custom_orders (id, user_id, payload_json, updated_at) VALUES (?, ?, ?, ?)')
        .run(body.id, user.id, JSON.stringify(body), new Date().toISOString());
      return sendJson(res, 201, { ok: true, id: body.id });
    }

    if (req.method === 'PUT' && route === '/api/bag') {
      const body = await readBody(req);
      db.prepare(`
        INSERT OR REPLACE INTO bag_state (user_id, items_json, coupon, gift_wrap, updated_at)
        VALUES (?, ?, ?, ?, ?)
      `).run(
        user.id,
        JSON.stringify(body.items || []),
        body.coupon || '',
        body.giftWrap ? 1 : 0,
        new Date().toISOString(),
      );
      return sendJson(res, 200, { ok: true });
    }

    return sendJson(res, 404, { error: `Unknown endpoint: ${req.method} ${route}` });
  } catch (err) {
    console.error('[GIVI API Error]', err);
    return sendJson(res, 500, { error: err.message || 'Internal server error' });
  }
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`GIVI Backend listening on http://127.0.0.1:${PORT} (SQLite: ${DB_PATH})`);
  console.log(
    `Google OAuth: ${GOOGLE_CLIENT_ID ? 'CONFIGURED' : 'not set'} | Gmail SMTP: ${GMAIL_USER && GMAIL_APP_PASSWORD ? 'CONFIGURED' : 'sandbox mode'}`,
  );
});
