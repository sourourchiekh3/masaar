// src/lib/translate.service.js
const fetch = (...args) => import('node-fetch').then(({default: fetch}) => fetch(...args));

async function translateText({ text, from = 'en', to = 'ar' }) {
  if (!text || !text.trim()) return text;

  const apiKey = process.env.TRANSLATE_API_KEY; // mets ta clé dans .env
  const url = 'https://ton-fournisseur-de-traduction.com/translate'; // à adapter

  const res = await fetch(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${apiKey}`, // ou autre header selon le provider
    },
    body: JSON.stringify({
      q: text,
      source: from,
      target: to,
    }),
  });

  if (!res.ok) {
    const body = await res.text();
    throw new Error(`Translate failed: ${res.status} ${body}`);
  }

  const json = await res.json();
  // adapte selon la réponse réelle de l’API
  return json.translatedText || text;
}

module.exports = { translateText };
