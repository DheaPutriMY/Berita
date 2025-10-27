// server.js
const express = require('express');
const fetch = require('node-fetch');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// Ganti ini dengan API key NewsAPI kamu
const NEWSAPI_KEY = '9774388e85514b53826d01099520aa01';

app.get('/top-headlines', async (req, res) => {
  try {
    // ambil query params dari request (misal country, pageSize, q)
    const params = new URLSearchParams(req.query);
    params.append('apiKey', NEWSAPI_KEY);

    const url = `https://newsapi.org/v2/top-headlines?${params.toString()}`;
    const response = await fetch(url);
    const data = await response.json();
    res.json(data);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'proxy error' });
  }
});

app.get('/everything', async (req, res) => {
  try {
    const params = new URLSearchParams(req.query);
    params.append('apiKey', NEWSAPI_KEY);
    const url = `https://newsapi.org/v2/everything?${params.toString()}`;
    const response = await fetch(url);
    const data = await response.json();
    res.json(data);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'proxy error' });
  }
});

const PORT = process.env.PORT || 8080;
app.listen(PORT, () => console.log(`Proxy server running on http://localhost:${PORT}`));
