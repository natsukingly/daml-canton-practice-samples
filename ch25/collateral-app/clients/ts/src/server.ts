// 保有者の資産一覧を返すサーバ。ブラウザは台帳に直接つながず、このサーバが JSON Ledger API を呼ぶ
import { createServer } from 'node:http';
import { listAssets, templateId } from './ledger.js';

const OWNER = process.env.OWNER!;          // 第17章で割り当てた保有者の party ID

// 台帳の文字列（銘柄、担保の番号、party の名前）を HTML に入れる前に、記号を文字参照に置き換える
const escapeHtml = (s: string) => s.replace(/[&<>"']/g, c =>
  ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]!);
const PORT = Number(process.env.PORT ?? 8080);

const server = createServer(async (req, res) => {
  try {
    const rows = await listAssets(OWNER);
    if (req.url === '/api/assets') {
      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(JSON.stringify(rows.map(r => ({ contractId: r.contractId.slice(0, 16) + '…', ...r.asset,
        custodian: r.asset.custodian.split('::')[0], owner: r.asset.owner.split('::')[0] })), null, 2));
      return;
    }
    const tr = rows.map(r => `<tr><td>${escapeHtml(r.asset.instrumentId)}</td><td>${escapeHtml(r.asset.amount)}</td><td>${
      r.asset.lock ? '担保中（' + escapeHtml(r.asset.lock.pledgeId) + '）' : '-'}</td></tr>`).join('\n');
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(`<!DOCTYPE html><html lang="ja"><meta charset="utf-8"><title>保有資産</title>
<h1>保有資産（${escapeHtml(OWNER.split('::')[0])}）</h1>
<table><tr><th>銘柄</th><th>数量</th><th>担保</th></tr>
${tr}
</table></html>`);
  } catch (e) {
    res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end(String(e));
  }
});
server.listen(PORT, '127.0.0.1', () => console.log(`listening on http://127.0.0.1:${PORT} (templateId ${templateId})`));
