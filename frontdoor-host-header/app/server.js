// 受け取った Host と X-Forwarded-Host を返す。末尾が login なら Host から、xlogin なら X-Forwarded-Host から絶対 URL を作ってリダイレクトする（よくあるアプリの書き方）
const http = require('http');
http.createServer((req, res) => {
  const host = req.headers['host'];
  const xfh = req.headers['x-forwarded-host'] || '';
  const last = req.url.split('?')[0].split('/').pop();
  if (last === 'xlogin') {
    res.writeHead(302, { Location: `https://${xfh || host}/home` }); return res.end();
  }
  if (last === 'login') {
    res.writeHead(302, { Location: `https://${host}/home` }); return res.end();
  }
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ host, 'x-forwarded-host': xfh, path: req.url }));
}).listen(process.env.PORT || 8080);
