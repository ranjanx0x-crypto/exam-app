// Run by the owner: saves the Play upload key and its password as GitHub
// Actions secrets (release.yml reads them). Asks for the password once, hidden.
// The password is checked against the key, encrypted for GitHub and never
// printed or written to disk. GitHub login comes from git's saved sign-in.
const { execFileSync, spawnSync } = require('child_process');
const fs = require('fs'), os = require('os'), path = require('path');
const npmRoot = path.join(process.env.APPDATA || '', 'npm/node_modules/firebase-tools/node_modules');
const sodium = require(path.join(npmRoot, 'libsodium-wrappers'));
const STORE = path.join(os.homedir(), 'chakirisathi-upload.jks');
const KEYTOOL = 'C:\\Program Files\\Java\\jdk-23\\bin\\keytool.exe';
const API = 'https://api.github.com/repos/ranjanx0x-crypto/exam-app/actions/secrets';

const opens = (store, pw) => spawnSync(KEYTOOL,
  ['-list', '-keystore', store, '-alias', 'upload', '-storepass:env', 'CS_PW'],
  { env: { ...process.env, CS_PW: pw }, stdio: 'ignore' }).status === 0;
const seal = (text, key) => sodium.to_base64(
  sodium.crypto_box_seal(sodium.from_string(text), sodium.from_base64(key, sodium.base64_variants.ORIGINAL)),
  sodium.base64_variants.ORIGINAL);

function askHidden(question) {
  if (!process.stdin.isTTY) throw new Error('Run this in a terminal window.');
  return new Promise((resolve) => {
    process.stdout.write(question);
    process.stdin.setRawMode(true); process.stdin.setEncoding('utf8'); process.stdin.resume();
    let s = '';
    const on = (chunk) => {
      for (const c of chunk) {
        if (c === '\r' || c === '\n') {
          process.stdin.setRawMode(false); process.stdin.pause(); process.stdin.off('data', on);
          process.stdout.write('\n'); return resolve(s);
        }
        if (c === '\u0003') { process.stdin.setRawMode(false); process.exit(1); }
        if (c === '\b' || c === '\u007f') s = s.slice(0, -1); else if (c >= ' ') s += c;
      }
    };
    process.stdin.on('data', on);
  });
}

async function main() {
  await sodium.ready;
  if (!fs.existsSync(STORE)) throw new Error('Key file not found: ' + STORE);
  let pw = '';
  for (let i = 0; ; i++) {
    pw = await askHidden('Type your NEW key password (nothing is shown) and press Enter: ');
    if (opens(STORE, pw)) break;
    if (i === 4) throw new Error('The password did not open the key. Nothing was saved.');
    console.log('That password does not open the key. Try again.');
  }
  console.log('Password is correct. Saving on GitHub...');
  const cred = execFileSync('git', ['credential', 'fill'], { input: 'protocol=https\nhost=github.com\n\n', encoding: 'utf8' });
  const headers = { Authorization: 'Bearer ' + /^password=(.*)$/m.exec(cred)[1].trim(), Accept: 'application/vnd.github+json', 'User-Agent': 'upload-key-tool' };
  const r = await fetch(API + '/public-key', { headers });
  if (!r.ok) throw new Error('GitHub answered ' + r.status);
  const pub = await r.json();
  const secrets = { UPLOAD_KEYSTORE_BASE64: fs.readFileSync(STORE).toString('base64'), UPLOAD_STORE_PASSWORD: pw, UPLOAD_KEY_PASSWORD: pw };
  for (const [name, value] of Object.entries(secrets)) {
    const p = await fetch(API + '/' + name, { method: 'PUT', headers, body: JSON.stringify({ encrypted_value: seal(value, pub.key), key_id: pub.key_id }) });
    if (!p.ok) throw new Error(name + ': GitHub answered ' + p.status);
    console.log('Saved ' + name);
  }
  console.log('ALL DONE. You can go back to the chat.');
}
module.exports = { seal, opens, sodium };
if (require.main === module) main().catch((e) => { console.log('STOPPED: ' + e.message); process.exitCode = 1; });
