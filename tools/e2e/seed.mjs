// Seeds the LOCAL Firebase emulator (never the real project) with one admin
// login for end-to-end testing of the test build (build/web_emu).
//
//   firebase emulators:start --only auth,firestore   (needs Java 11+)
//   node tools/e2e/seed.mjs
//
// The accounts below exist only inside the emulator.

const PROJECT = 'demo-e2e';
const AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const DB = `http://127.0.0.1:8080/v1/projects/${PROJECT}/databases/(default)/documents`;

export const ADMIN = { email: 'admin@e2e.test', password: 'e2e-admin-pass' };
// Staff logins are made in the app (employee form → create account) with
// the test password 'e2e-staff-pass', e.g. sara@e2e.test.

async function signUp({ email, password }) {
  const r = await fetch(`${AUTH}/accounts:signUp?key=demo-key`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  const j = await r.json();
  if (j.localId) return j.localId;
  if (j.error?.message === 'EMAIL_EXISTS') {
    const s = await fetch(`${AUTH}/accounts:signInWithPassword?key=demo-key`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email, password, returnSecureToken: true }),
    });
    return (await s.json()).localId;
  }
  throw new Error(JSON.stringify(j));
}

function value(v) {
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return { integerValue: String(v) };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  return { stringValue: String(v) };
}

async function put(path, data) {
  const fields = Object.fromEntries(Object.entries(data).map(([k, v]) => [k, value(v)]));
  const r = await fetch(`${DB}/${path}`, {
    method: 'PATCH',
    headers: { 'content-type': 'application/json', authorization: 'Bearer owner' },
    body: JSON.stringify({ fields }),
  });
  if (!r.ok) throw new Error(`${path}: ${r.status} ${await r.text()}`);
}

const uid = await signUp(ADMIN);
await put(`users/${uid}`, {
  email: ADMIN.email,
  displayName: 'E2E Admin',
  role: 'admin',
  isActive: true,
  createdAt: new Date(),
});
console.log(`admin ready: ${ADMIN.email} (${uid})`);
