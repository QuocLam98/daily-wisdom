#!/usr/bin/env node
// Kiểm tra gói nội dung trước khi ký/xuất bản.
//   node tools/content/validate.mjs <pack.json>            # kiểm tra cấu trúc
//   node tools/content/validate.mjs <pack.json> --release  # thêm cổng xuất bản (Verified Content First)
import { readFileSync } from 'node:fs';

export function validatePack(pack, { release = false } = {}) {
  const errors = [];
  const err = (m) => errors.push(m);

  if (pack.schemaVersion !== 1) err(`schemaVersion phải là 1 (nhận ${pack.schemaVersion})`);
  if (typeof pack.contentVersion !== 'string' || !pack.contentVersion) err('Thiếu contentVersion');
  if (!Number.isInteger(pack.sequence)) err('sequence phải là số nguyên tăng dần');
  if (!Array.isArray(pack.topics) || pack.topics.length === 0) err('Thiếu topics');
  if (!Array.isArray(pack.quotes)) err('Thiếu quotes');

  const topicIds = new Set((pack.topics ?? []).map((t) => t.id));
  const ids = new Set();
  const revoked = new Set(pack.revoked ?? []);
  for (const q of pack.quotes ?? []) {
    const at = q.id ?? '(không id)';
    if (!q.id) err('Quote thiếu id');
    else if (ids.has(q.id)) err(`Trùng id ${q.id}`);
    ids.add(q.id);
    for (const f of ['text', 'widgetExcerpt', 'author', 'topic', 'source', 'reviewStatus']) {
      if (typeof q[f] !== 'string' || !q[f].trim()) err(`${at}: thiếu ${f}`);
    }
    if (!Number.isInteger(q.order)) err(`${at}: thiếu order`);
    if (q.topic && !topicIds.has(q.topic)) err(`${at}: topic "${q.topic}" không tồn tại`);

    if (release && !revoked.has(q.id)) {
      if (q.reviewStatus !== 'approved') err(`${at}: reviewStatus phải là "approved" (nhận "${q.reviewStatus}")`);
      if (!Array.isArray(q.reviewers) || new Set(q.reviewers).size < 2) err(`${at}: cần ≥ 2 người kiểm chứng (DEC-PS-010)`);
      if (!q.reviewDate) err(`${at}: thiếu reviewDate`);
      if (!q.usageRights || q.usageRights === 'TBD') err(`${at}: thiếu quyền sử dụng (CD-18)`);
      if (!q.sourceLocator || q.sourceLocator.includes('?')) err(`${at}: thiếu tập/trang/ấn bản (CD-08)`);
      if (/MẪU|SAMPLE/i.test(`${q.id} ${q.text}`)) err(`${at}: còn dữ liệu mẫu`);
    }
  }
  const activeCount = [...ids].filter((id) => !revoked.has(id)).length;
  if (activeCount === 0) err('Không có lời dạy hiệu lực');

  for (const s of pack.specialDays ?? []) {
    if (!/^\d{2}-\d{2}$/.test(s.monthDay)) err(`specialDay ${s.monthDay}: định dạng MM-dd`);
    if (!ids.has(s.quoteId)) err(`specialDay ${s.monthDay}: quoteId ${s.quoteId} không tồn tại`);
  }
  for (const [from, to] of Object.entries(pack.replacements ?? {})) {
    if (!revoked.has(from)) err(`replacement ${from}: id gốc chưa nằm trong revoked`);
    if (!ids.has(to) || revoked.has(to)) err(`replacement ${from} -> ${to}: id thay thế không hợp lệ`);
  }
  return { errors, activeCount };
}

if (import.meta.url === `file://${process.argv[1]}` || process.argv[1]?.endsWith('validate.mjs')) {
  const [file, flag] = process.argv.slice(2);
  if (!file) {
    console.error('Cách dùng: node tools/content/validate.mjs <pack.json> [--release]');
    process.exit(2);
  }
  const pack = JSON.parse(readFileSync(file, 'utf8'));
  const { errors, activeCount } = validatePack(pack, { release: flag === '--release' });
  if (errors.length) {
    console.error(`✗ ${errors.length} lỗi:\n  - ${errors.join('\n  - ')}`);
    process.exit(1);
  }
  console.log(`✓ Hợp lệ: ${activeCount} lời dạy hiệu lực, content ${pack.contentVersion}, sequence ${pack.sequence}`);
}
