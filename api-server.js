// Simple Like API Server
const http = require('http');
const fs = require('fs');
const path = require('path');

const LIKES_FILE = path.join(__dirname, 'likes.json');
const TEMP_FILE = path.join(__dirname, 'likes.json.tmp');
const HOST = process.env.HOST || '127.0.0.1';
const PORT = Number(process.env.PORT) || 3000;

function readLikes() {
  try {
    const raw = fs.readFileSync(LIKES_FILE, 'utf8');
    const parsed = JSON.parse(raw);
    const count = Number(parsed && parsed.total_likes);
    return Number.isSafeInteger(count) && count >= 0 ? count : 0;
  } catch (err) {
    if (err && err.code !== 'ENOENT') {
      console.error('[Like API] failed to read likes:', err.message);
    }
    return 0;
  }
}

function saveLikes(count) {
  fs.writeFileSync(TEMP_FILE, JSON.stringify({ total_likes: count }), 'utf8');
  fs.renameSync(TEMP_FILE, LIKES_FILE);
}

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store'
  });
  res.end(JSON.stringify(payload));
}

const server = http.createServer((req, res) => {
  // CORS headers are handled by Nginx
  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  let pathname;
  try {
    pathname = new URL(req.url, 'http://localhost').pathname;
  } catch {
    sendJson(res, 400, { error: 'Bad Request' });
    return;
  }

  if (pathname === '/api/likes' && req.method === 'GET') {
    sendJson(res, 200, { total_likes: readLikes() });
    return;
  }

  if (pathname === '/api/likes' && req.method === 'POST') {
    try {
      const likes = readLikes() + 1;
      saveLikes(likes);
      sendJson(res, 200, { total_likes: likes });
    } catch (err) {
      console.error('[Like API] failed to save likes:', err.message);
      sendJson(res, 500, { error: 'Internal Server Error' });
    }
    return;
  }

  sendJson(res, 404, { error: 'Not Found' });
});

server.listen(PORT, HOST, () => {
  console.log(`Like API server running on http://${HOST}:${PORT}`);
});
