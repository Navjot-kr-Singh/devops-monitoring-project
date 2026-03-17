const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    console.log(`[APP] ${req.method} ${req.originalUrl} ${res.statusCode} - ${duration}ms`);
  });
  next();
});

app.get('/', (req, res) => {
  res.send('Welcome to the Cloud-Based Log Monitoring & Deployment System!');
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy', timestamp: new Date().toISOString() });
});

// Simulate an endpoint that occasionally fails to generate interesting error logs
app.get('/api/data', (req, res) => {
  const isError = Math.random() < 0.2; // 20% chance to fail
  if (isError) {
    console.error(`[APP_ERROR] Failed to fetch data at ${new Date().toISOString()}`);
    return res.status(500).json({ error: 'Internal Server Error' });
  }
  res.status(200).json({ data: 'Some sample data here.' });
});

app.listen(port, () => {
  console.log(`[APP_START] Server running on port ${port}`);
});
