/**
 * Calls Python ML service via HTTP (Flask on port 5000).
 * Requires: pip install -r ml/requirements.txt && python ml/predict_server.py
 */
const fs = require('fs');
const http = require('http');
const path = require('path');

const ML_URL = process.env.ML_SERVICE_URL || 'http://127.0.0.1:5000';

function callMLService(imagePath) {
  return new Promise((resolve, reject) => {
    const boundary = '----GrainVision' + Date.now();
    const imageBuffer = fs.readFileSync(imagePath);
    const filename = path.basename(imagePath);

    const bodyStart =
      `--${boundary}\r\n` +
      `Content-Disposition: form-data; name="image"; filename="${filename}"\r\n` +
      `Content-Type: image/jpeg\r\n\r\n`;
    const bodyEnd = `\r\n--${boundary}--\r\n`;

    const body = Buffer.concat([
      Buffer.from(bodyStart),
      imageBuffer,
      Buffer.from(bodyEnd),
    ]);

    const url = new URL(`${ML_URL}/predict`);
    const options = {
      hostname: url.hostname,
      port: url.port || 5000,
      path: url.pathname,
      method: 'POST',
      headers: {
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': body.length,
      },
    };

    const req = http.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => (data += chunk));
      res.on('end', () => {
        if (res.statusCode >= 400) {
          return reject(new Error(`ML service: ${res.statusCode}`));
        }
        try {
          resolve(JSON.parse(data));
        } catch (e) {
          reject(e);
        }
      });
    });

    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

module.exports = { callMLService };
