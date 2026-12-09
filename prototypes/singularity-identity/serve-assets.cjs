const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '../../assets/singularity-identity-review');
http.createServer((req, res) => {
 const name = req.url.slice(1);
 if (!['accretion.png', 'reflections.png'].includes(name)) { res.writeHead(404).end(); return; }
 res.writeHead(200, { 'Content-Type': 'image/png' });
 fs.createReadStream(path.join(root, name)).pipe(res);
}).listen(8767, '127.0.0.1', () => process.stdout.write('Identity assets served on 127.0.0.1:8767\n'));
