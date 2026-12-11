#!/usr/bin/env node
// Sinh cặp khóa Ed25519 để ký gói nội dung (DEC-PS-009, DEC-PS-011).
//   node tools/content/keygen.mjs <keyId> <thư-mục-ngoài-repo>
// Khóa bí mật (.pem) KHÔNG được commit; lưu nơi có MFA/hạn quyền.
// Khóa công khai (base64) đưa vào AppConfig.trustedPublicKeys[keyId].
import { generateKeyPairSync } from 'node:crypto';
import { writeFileSync, existsSync } from 'node:fs';
import { join, resolve } from 'node:path';

const [keyId, outDir] = process.argv.slice(2);
if (!keyId || !outDir) {
  console.error('Cách dùng: node tools/content/keygen.mjs <keyId> <thư-mục-ngoài-repo>');
  process.exit(2);
}
if (resolve(outDir).startsWith(resolve('.'))) {
  console.error('Từ chối: thư mục khóa nằm trong repo. Hãy chọn thư mục bên ngoài.');
  process.exit(2);
}
const privPath = join(outDir, `${keyId}.private.pem`);
if (existsSync(privPath)) {
  console.error(`Đã tồn tại ${privPath} – không ghi đè.`);
  process.exit(1);
}
const { publicKey, privateKey } = generateKeyPairSync('ed25519');
writeFileSync(privPath, privateKey.export({ type: 'pkcs8', format: 'pem' }), { mode: 0o600 });
const rawPub = publicKey.export({ type: 'spki', format: 'der' }).subarray(-32);
console.log(`Khóa bí mật: ${privPath}`);
console.log(`Thêm vào lib/core/config.dart -> trustedPublicKeys:\n  '${keyId}': '${rawPub.toString('base64')}',`);
