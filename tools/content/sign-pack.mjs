#!/usr/bin/env node
// Ký gói nội dung đã duyệt thành phong bì để đưa lên kho phân phối.
//   node tools/content/sign-pack.mjs <pack.json> <keyId> <private.pem> <out.json>
// Luôn chạy kiểm tra --release trước khi ký: không ký gói còn dữ liệu mẫu / thiếu người duyệt.
import { createPrivateKey, createPublicKey, sign, verify } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { validatePack } from './validate.mjs';

const [packPath, keyId, keyPath, outPath] = process.argv.slice(2);
if (!outPath) {
  console.error('Cách dùng: node tools/content/sign-pack.mjs <pack.json> <keyId> <private.pem> <out.json>');
  process.exit(2);
}
const payload = readFileSync(packPath);
const { errors } = validatePack(JSON.parse(payload.toString('utf8')), { release: !process.env.DW_ALLOW_UNRELEASED });
if (errors.length) {
  console.error(`✗ Gói chưa đạt cổng xuất bản:\n  - ${errors.join('\n  - ')}`);
  process.exit(1);
}
const privateKey = createPrivateKey(readFileSync(keyPath));
const signature = sign(null, payload, privateKey);
if (!verify(null, payload, createPublicKey(privateKey), signature)) throw new Error('Tự kiểm chữ ký thất bại');

writeFileSync(
  outPath,
  JSON.stringify({ keyId, payload: payload.toString('base64'), signature: signature.toString('base64') }) + '\n',
);
console.log(`✓ Đã ký ${packPath} -> ${outPath} (keyId ${keyId})`);
