// Node.js 20+ zero-dependency example for Gemini native image generation (/v1beta).
// Usage:
//   export FLUX_API_KEY="YOUR_FLUX_API_KEY"
//   node examples/node/gemini-image.mjs "A minimal ceramic coffee cup on warm oak wood"

import { writeFile } from 'node:fs/promises';

const baseUrl = (process.env.FLUX_BASE_URL || 'https://api.tryflux.net').replace(/\/+$/, '');
const apiKey = process.env.FLUX_API_KEY;
const model = process.env.FLUX_GEMINI_IMAGE_MODEL || 'gemini-nano-banana-3';
const prompt = process.argv.slice(2).join(' ').trim() || 'A minimal glass cube on a light studio desk';
const outFile = process.env.FLUX_IMAGE_OUT || 'output.png';

if (!apiKey) {
  console.error('Missing FLUX_API_KEY environment variable.');
  process.exit(1);
}

const response = await fetch(`${baseUrl}/v1beta/models/${encodeURIComponent(model)}:generateContent`, {
  method: 'POST',
  signal: AbortSignal.timeout(120_000),
  headers: {
    'x-goog-api-key': apiKey,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    contents: [
      {
        parts: [{ text: prompt }],
      },
    ],
    generationConfig: {
      responseModalities: ['IMAGE'],
    },
  }),
});

if (!response.ok) {
  console.error(`HTTP ${response.status}:`, await response.text());
  process.exit(1);
}

const data = await response.json();
const parts = data.candidates?.[0]?.content?.parts || [];
const imagePart = parts.find((part) => part.inlineData?.data);

if (!imagePart) {
  console.error('No inline image returned:', JSON.stringify(data, null, 2));
  process.exit(1);
}

const buffer = Buffer.from(imagePart.inlineData.data, 'base64');
await writeFile(outFile, buffer);
console.log(`Saved ${buffer.length} bytes (${imagePart.inlineData.mimeType || 'image/png'}) to ${outFile}`);
