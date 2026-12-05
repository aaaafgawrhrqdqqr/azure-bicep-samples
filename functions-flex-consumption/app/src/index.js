const { app } = require('@azure/functions');
const os = require('os');
const boot = Math.random().toString(36).slice(2, 8);
const bootAt = Date.now();
const inst = (process.env.WEBSITE_INSTANCE_ID || process.env.CONTAINER_NAME || os.hostname());
app.http('hello', {
  methods: ['GET'],
  authLevel: 'anonymous',
  handler: async (req) => {
    const ms = Math.min(parseInt(req.query.get('ms') || '0', 10) || 0, 5000);
    if (ms > 0) await new Promise((r) => setTimeout(r, ms));
    return { jsonBody: { boot, inst, pid: process.pid, uptimeSec: Math.round((Date.now() - bootAt) / 1000), os: process.platform } };
  }
});
