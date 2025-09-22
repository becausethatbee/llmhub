const express = require('express');
require('dotenv').config();

const app = express();
app.use(express.json());

const OPENROUTER_API_KEY = process.env.OPENROUTER_API_KEY;

app.use((req, res, next) => {
    res.header("Access-Control-Allow-Origin", "*");
    res.header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
    res.header("Access-Control-Allow-Headers", "Origin, X-Requested-With, Content-Type, Accept, Authorization");
    
    if (req.method === 'OPTIONS') {
        return res.status(200).end();
    }
    
    next();
});

app.get('/api/status', (req, res) => {
    res.json({ 
        status: 'online', 
        timestamp: new Date().toISOString(),
        message: 'LLM HUB Backend is running'
    });
});

app.post('/api/models/check', async (req, res) => {
    const { models } = req.body;
    
    if (!models || !Array.isArray(models)) {
        return res.status(400).json({ error: "Models array is required" });
    }

    if (!OPENROUTER_API_KEY) {
        return res.status(500).json({ error: "API key not configured" });
    }

    try {
        const results = models.map(model => ({ model, available: true }));
        res.json(results);
    } catch (error) {
        res.status(500).json({ error: 'Failed to check model availability' });
    }
});

app.post('/api/chat', async (req, res) => {
    const { models, messages } = req.body;
    
    if (!models || !Array.isArray(models) || models.length === 0) {
        return res.status(400).json({ error: "No models specified" });
    }
    
    if (!messages || !Array.isArray(messages) || messages.length === 0) {
        return res.status(400).json({ error: "No messages specified" });
    }
    
    if (!OPENROUTER_API_KEY) {
        return res.status(500).json({ error: "API key missing" });
    }

    try {
        const fetchPromises = models.map(model => {
            return fetch("https://openrouter.ai/api/v1/chat/completions", {
                method: "POST",
                headers: {
                    "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
                    "HTTP-Referer": "http://84.21.191.54",
                    "X-Title": "LLM HUB",
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    model: model,
                    messages: messages
                })
            }).then(async response => {
                const responseText = await response.text();
                
                if (!response.ok) {
                    return { model, error: `API error: ${response.status}` };
                }
                
                try {
                    const data = JSON.parse(responseText);
                    return { model, data };
                } catch (e) {
                    return { model, error: "JSON parse error" };
                }
            }).catch(error => {
                return { model, error: error.message };
            });
        });

        const results = await Promise.all(fetchPromises);
        res.json(results);
        
    } catch (error) {
        res.status(500).json({ error: "Server error" });
    }
});

const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';

app.listen(PORT, HOST, () => {
    console.log(`Backend server running on ${HOST}:${PORT}`);
    console.log(`API key: ${OPENROUTER_API_KEY ? 'configured' : 'missing'}`);
});
