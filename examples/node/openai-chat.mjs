// Node.js 20+ zero-dependency example for Flux OpenAI-compatible Chat Completions.
// Usage:
//   export FLUX_API_KEY="YOUR_FLUX_API_KEY"
//   node examples/node/openai-chat.mjs
//   node examples/node/openai-chat.mjs --stream

const baseUrl = (process.env.FLUX_BASE_URL || 'https://api.tryflux.net').replace(/\/+$/, '');
const apiKey = process.env.FLUX_API_KEY;
const model = process.env.FLUX_OPENAI_MODEL || 'gpt-6.3-astra';
const stream = process.argv.includes('--stream');

if (!apiKey) {
  console.error('Missing FLUX_API_KEY environment variable.');
  process.exit(1);
}

const response = await fetch(`${baseUrl}/v1/chat/completions`, {
  method: 'POST',
  signal: AbortSignal.timeout(60_000),
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    model,
    stream,
    messages: [
      { role: 'system', content: 'You are a concise technical assistant.' },
      { role: 'user', content: 'Say hello and list 2 best practices for API key security.' },
    ],
  }),
});

if (!response.ok) {
  console.error(`HTTP ${response.status}:`, await response.text());
  process.exit(1);
}

if (!stream) {
  const data = await response.json();
  console.log(data.choices?.[0]?.message?.content ?? JSON.stringify(data, null, 2));
} else {
  const decoder = new TextDecoder();
  let buffer = '';
  for await (const chunk of response.body) {
    buffer += decoder.decode(chunk, { stream: true });
    const lines = buffer.split('\n');
    buffer = lines.pop() || '';
    for (const line of lines) {
      if (!line.startsWith('data: ')) continue;
      const payload = line.slice(6).trim();
      if (payload === '[DONE]') {
        process.stdout.write('\n');
        process.exit(0);
      }
      const event = JSON.parse(payload);
      const delta = event.choices?.[0]?.delta?.content;
      if (delta) process.stdout.write(delta);
    }
  }
  process.stdout.write('\n');
}
