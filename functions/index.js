const functions = require('firebase-functions');
const admin = require('firebase-admin');
const axios = require('axios');

admin.initializeApp();

// OpenAI Proxy Function (NEW)
// Deploy with: firebase deploy --only functions:proxyOpenAI
exports.proxyOpenAI = functions
  .runWith({
    timeoutSeconds: 120,
    memory: '256MB'
  })
  .https.onRequest(async (req, res) => {
  console.log(`[${new Date().toISOString()}] OpenAI Request received:`, {
    method: req.method,
    origin: req.headers.origin,
  });
  
  // CORS headers - comprehensive setup
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, Accept, X-Requested-With');
  res.set('Access-Control-Max-Age', '86400');
  res.set('Access-Control-Allow-Credentials', 'false');

  // Handle preflight
  if (req.method === 'OPTIONS') {
    console.log('Handling preflight request');
    return res.status(204).send('');
  }

  if (req.method !== 'POST') {
    console.log('Method not allowed:', req.method);
    return res.status(405).json({ error: 'Method Not Allowed' });
  }

  try {
    console.log('Proxy request received:', {
      hasBody: !!req.body,
      hasApiKey: !!req.body?.apiKey,
      model: req.body?.model
    });

    // Get API key from request body
    const openaiKey = req.body.apiKey;
    
    if (!openaiKey) {
      console.error('API key not provided in request body');
      return res.status(400).json({ error: 'API key missing in request body' });
    }

    // Remove apiKey from body before forwarding
    const { apiKey, ...forwardBody } = req.body;

    console.log('Forwarding to OpenAI API...');

    // Forward request body to OpenAI
    const apiUrl = 'https://api.openai.com/v1/chat/completions';
    const response = await axios.post(apiUrl, forwardBody, {
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${openaiKey}`,
      },
      timeout: 90000,  // 90 seconds (OpenAI is faster)
      maxContentLength: Infinity,
      maxBodyLength: Infinity,
    });

    console.log('OpenAI API response:', response.status);

    // Return the API response
    return res.status(200).json(response.data);
  } catch (err) {
    console.error('Proxy error:', err?.response?.data ?? err.message ?? err);
    const status = err?.response?.status || 500;
    const data = err?.response?.data || { error: err?.message || 'Unknown error' };
    
    // Ensure CORS headers on error responses too
    res.set('Access-Control-Allow-Origin', '*');
    return res.status(status).json(data);
  }
});

// DeepSeek Proxy Function (KEEP OLD ONE)
// Deploy with: firebase deploy --only functions:proxyDeepseek
// Proxy function with 120s timeout
exports.proxyDeepseek = functions
  .runWith({
    timeoutSeconds: 120,
    memory: '256MB'
  })
  .https.onRequest(async (req, res) => {
  console.log(`[${new Date().toISOString()}] Request received:`, {
    method: req.method,
    origin: req.headers.origin,
    userAgent: req.headers['user-agent']?.substring(0, 50)
  });
  
  // CORS headers - comprehensive setup
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, Accept, X-Requested-With');
  res.set('Access-Control-Max-Age', '86400');
  res.set('Access-Control-Allow-Credentials', 'false');

  // Handle preflight
  if (req.method === 'OPTIONS') {
    console.log('Handling preflight request');
    return res.status(204).send('');
  }

  if (req.method !== 'POST') {
    console.log('Method not allowed:', req.method);
    return res.status(405).json({ error: 'Method Not Allowed' });
  }

  try {
    console.log('Proxy request received:', {
      hasBody: !!req.body,

      hasApiKey: !!req.body?.apiKey,
      model: req.body?.model
    });

    // Get API key from request body
    const deepseekKey = req.body.apiKey;
    
    if (!deepseekKey) {
      console.error('API key not provided in request body');
      return res.status(400).json({ error: 'API key missing in request body' });
    }

    // Remove apiKey from body before forwarding
    const { apiKey, ...forwardBody } = req.body;

    console.log('Forwarding to DeepSeek API...');

    // Forward request body to Deepseek
    const apiUrl = 'https://api.deepseek.com/chat/completions';
    const response = await axios.post(apiUrl, forwardBody, {
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${deepseekKey}`,
      },
      timeout: 120000,  // 120 seconds - longer timeout
      maxContentLength: Infinity,
      maxBodyLength: Infinity,
    });

    console.log('DeepSeek API response:', response.status);

    // Return the API response
    return res.status(200).json(response.data);
  } catch (err) {
    console.error('Proxy error:', err?.response?.data ?? err.message ?? err);
    const status = err?.response?.status || 500;
    const data = err?.response?.data || { error: err?.message || 'Unknown error' };
    
    // Ensure CORS headers on error responses too
    res.set('Access-Control-Allow-Origin', '*');
    return res.status(status).json(data);
  }
});
