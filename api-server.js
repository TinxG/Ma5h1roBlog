// Simple Like API Server
const http = require('http');
const fs = require('fs');
const path = require('path');

const LIKES_FILE = path.join(__dirname, 'likes.json');
const PORT = 3000;

// Read likes from file
function getLikes() {
  try {
    const data = fs.readFileSync(LIKES_FILE, 'utf8');
    return JSON.parse(data).total_likes || 0;
  } catch (e) {
    return 0;
  }
}

// Save likes to file
function saveLikes(count) {
  fs.writeFileSync(LIKES_FILE, JSON.stringify({ total_likes: count }));
}

const server = http.createServer((req, res) => {
  // CORS headers removed - handled by Nginx
  
  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }
  
  // GET /api/likes - Get current likes
  if (req.url === '/api/likes' && req.method === 'GET') {
    const likes = getLikes();
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ total_likes: likes }));
    return;
  }
  
  // POST /api/likes - Increment likes
  if (req.url === '/api/likes' && req.method === 'POST') {
    const likes = getLikes() + 1;
    saveLikes(likes);
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ total_likes: likes }));
    return;
  }
  
  // 404
  res.writeHead(404);
  res.end('Not Found');
});

server.listen(PORT, () => {
  console.log(`Like API server running on port ${PORT}`);
});
