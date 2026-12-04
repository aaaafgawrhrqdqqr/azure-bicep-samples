// /err は 500、それ以外は 200 を返すだけのアプリ（アラートの検証用）
const http = require('http');
http.createServer((req, res) => {
  if (req.url.startsWith('/err')) { res.writeHead(500); res.end('error for alert test\n'); return; }
  res.writeHead(200, { 'Content-Type': 'text/plain' }); res.end('ok\n');
}).listen(process.env.PORT || 8080);
