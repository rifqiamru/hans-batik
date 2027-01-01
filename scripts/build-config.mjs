// Membuat www/js/config.js dari environment variable (Netlify / .env lokal).
// Menolak build jika key yang diberikan adalah service_role.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { buildSync } from 'esbuild';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');

// Baca .env lokal (opsional) tanpa dependensi tambahan.
const envFile = join(root, '.env');
if (existsSync(envFile)) {
  for (const line of readFileSync(envFile, 'utf8').split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m && process.env[m[1]] === undefined) process.env[m[1]] = m[2].replace(/^['"]|['"]$/g, '');
  }
}

// Backend Neon bersifat opt-in; Supabase tetap menjadi default saat rollback.
const neonUrl = (process.env.NEON_URL || '').trim();
if (neonUrl) {
  const u = new URL(neonUrl);
  if (u.protocol !== 'https:' || !u.hostname.endsWith('.neon.tech') || u.username || u.password || u.search || u.hash || u.pathname === '/') {
    throw new Error('NEON_URL harus URL HTTPS publik Neon dengan nama database, tanpa kredensial.');
  }
}
buildSync({
  stdin: { contents: "export { createClient } from '@neon/neon-js/supabase'; export { createAuthClient } from '@neon/neon-js/auth'; export { defaultDeriveNeonUrls } from '@neon/neon-js';", resolveDir: root },
  bundle: true, platform: 'browser', format: 'iife', globalName: 'HBNeon', minify: true,
  outfile: join(root, 'www/vendor/neon.js'),
});
let url = (process.env.SUPABASE_URL || '').trim();
const key = (process.env.SUPABASE_ANON_KEY || process.env.SUPABASE_PUBLISHABLE_KEY || '').trim();

function jwtRole(token) {
  try {
    const payload = JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString('utf8'));
    return payload.role;
  } catch { return null; }
}

if (key && (key.startsWith('sb_secret_') || jwtRole(key) === 'service_role')) {
  console.error('\n✖ SUPABASE_ANON_KEY berisi SERVICE ROLE / SECRET key. Ini berbahaya dan DITOLAK.');
  console.error('  Gunakan "anon" / "publishable" key dari Supabase → Project Settings → API.\n');
  process.exit(1);
}
// Ambil hanya bagian "https://xxxx.supabase.co" — buang path seperti /rest/v1/
// yang sering ikut tersalin dari dashboard Supabase.
if (url) {
  let parsed;
  try { parsed = new URL(url); } catch {
    console.error('\n✖ SUPABASE_URL tidak valid. Contoh yang benar: https://abcdefghijkl.supabase.co\n');
    process.exit(1);
  }
  if (parsed.pathname !== '/' || parsed.search) {
    console.warn(`⚠ SUPABASE_URL berisi path "${parsed.pathname}${parsed.search}" — dipotong menjadi ${parsed.origin}`);
  }
  url = parsed.origin;
  if (!/^https:\/\/[a-z0-9-]+\.supabase\.(co|in)$|^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(url)) {
    console.warn(`⚠ SUPABASE_URL (${parsed.host}) tidak tampak seperti URL Supabase. Periksa kembali nilainya.`);
  }
}
if (!neonUrl && (!url || !key)) {
  console.warn('⚠ SUPABASE_URL / SUPABASE_ANON_KEY belum diatur. Aplikasi akan menampilkan layar "Konfigurasi belum lengkap".');
}

const out = `// Dibuat otomatis oleh scripts/build-config.mjs — jangan diedit manual.
window.HB_CONFIG = ${JSON.stringify({ SUPABASE_URL: url.replace(/\/$/, ''), SUPABASE_ANON_KEY: key, NEON_URL: neonUrl }, null, 2)};
`;
writeFileSync(join(root, 'www', 'js', 'config.js'), out);
console.log('✔ www/js/config.js dibuat' + (url ? ` untuk ${new URL(url).host}` : ' (kosong)'));
