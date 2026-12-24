// サインイン画面に会社のブランドの文字が出るまで、一定間隔で開き直して見張る（キャッシュと Cookie は毎回消す）。
// 例: node login-watch.mjs "<URL>" "<探す文字>" <outDir> [間隔秒=30] [最大分=60] [--once]
//   出力: 毎回の結果を 1 行（経過秒・見つかったか）、最初の画面 first.png、見つかった画面 hit.png
//   --absent : 探す文字が「消える」まで見張る（元に戻したときの確認）
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const args = process.argv.slice(2).filter(a => !a.startsWith('--'));
const flags = process.argv.slice(2).filter(a => a.startsWith('--'));
const [url, marker, outDir] = args;
const every = Number(args[3] || 30), maxMin = Number(args[4] || 60);
const once = flags.includes('--once'), absent = flags.includes('--absent');
if (!url || !marker || !outDir) { console.error('usage: node login-watch.mjs <url> <marker> <outDir> [sec] [min] [--once] [--absent]'); process.exit(1); }
mkdirSync(outDir, { recursive: true });
const port = 9300 + Math.floor(Math.random() * 500);
const prof = join(tmpdir(), 'claude-cdp-' + Date.now());
const chrome = spawn('C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--lang=ja-JP', `--remote-debugging-port=${port}`, `--user-data-dir=${prof}`, 'about:blank'], { stdio: 'ignore' });
const sleep = ms => new Promise(r => setTimeout(r, ms));
let list;
for (let i = 0; i < 50; i++) { try { list = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json(); if (list.length) break; } catch {} await sleep(200); }
const ws = new WebSocket(list.find(t => t.type === 'page').webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r, { once: true }));
let id = 0; const pend = new Map();
ws.addEventListener('message', e => { const m = JSON.parse(e.data); if (m.id && pend.has(m.id)) { pend.get(m.id)(m); pend.delete(m.id); } });
const cdp = (method, params = {}) => new Promise(r => { const i = ++id; pend.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const evalJs = async expr => (await cdp('Runtime.evaluate', { expression: expr, returnByValue: true })).result?.result?.value;
await cdp('Page.enable'); await cdp('Network.enable'); await cdp('Network.setCacheDisabled', { cacheDisabled: true });
await cdp('Emulation.setDeviceMetricsOverride', { width: 1280, height: 720, deviceScaleFactor: 1, mobile: false });
const shot = async name => { const r = await cdp('Page.captureScreenshot', { format: 'png' }); writeFileSync(join(outDir, name), Buffer.from(r.result.data, 'base64')); };
const t0 = Date.now(); let n = 0;
while (true) {
  await cdp('Network.clearBrowserCookies'); await cdp('Network.clearBrowserCache');
  await cdp('Page.navigate', { url });
  let txt = '';
  for (let i = 0; i < 30; i++) { await sleep(500); txt = (await evalJs('document.body ? document.body.innerText : ""')) || ''; if (txt.includes(marker) || (i > 12 && /サインイン|Sign in/.test(txt))) break; }
  await sleep(1500); txt = (await evalJs('document.body ? document.body.innerText : ""')) || '';
  const hit = txt.includes(marker);
  const sec = Math.round((Date.now() - t0) / 1000);
  console.log(`${new Date().toLocaleTimeString('ja-JP')} +${sec}s  ${hit ? 'あり' : 'なし'}`);
  if (n === 0) await shot('first.png');
  n++;
  if (once || hit !== absent) { await shot(absent ? 'gone.png' : 'hit.png'); break; }
  if (sec > maxMin * 60) { console.log('時間切れ'); break; }
  await sleep(every * 1000);
}
ws.close(); chrome.kill(); await sleep(500); try { rmSync(prof, { recursive: true, force: true }); } catch {}
