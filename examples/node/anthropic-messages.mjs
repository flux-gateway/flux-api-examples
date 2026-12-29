// Node.js 20+ zero-dependency example for Flux Anthropic Messages API.
// Usage:
//   export FLUX_API_KEY="YOUR_FLUX_API_KEY"
//   node examples/node/anthropic-messages.mjs

const baseUrl = (process.env.FLUX_BASE_URL || 'https://api.tryflux.net').replace(/\/+$/, '');
const apiKey = process.env.FLUX_API_KEY;
const model = process.env.FLUX_ANTHROPIC_MODEL || 'claude-opus-5-5';

if (!apiKey) {
  console.error('Missing FLUX_API_KEY environment variable.');
  process.exit(1);
}

const response = await fetch(`${baseUrl}/v1/messages`, {
  method: 'POST',
  signal: AbortSignal.timeout(60_000),
  headers: {
    'x-api-key': apiKey,
    'anthropic-version': '2023-06-01',
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    model,
    max_tokens: 512,
    messages: [
      { role: 'user', content: 'Introduce Flux API gateway in one short sentence.' },
    ],
  }),
});

if (!response.ok) {
  console.error(`HTTP ${response.status}:`, await response.text());
  process.exit(1);
}

const data = await response.json();
const text = (data.content || [])
  .filter((block) => block.type === 'text')
  .map((block) => block.text)
  .join('');

console.log(text || JSON.stringify(data, null, 2));
