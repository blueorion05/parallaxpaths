const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const allowed = /^(accretion|reflections)-(384|512|768)\.png$/;
http.createServer((req, res) => {
 const name = req.url.slice(1);
 if (!allowed.test(name)) return res.writeHead(404).end();
 res.writeHead(200, {'Content-Type':'image/png'});
 fs.createReadStream(path.join(__dirname,name)).pipe(res);
}).listen(8768,'127.0.0.1',()=>process.stdout.write('Final texture candidates on 127.0.0.1:8768\n'));
