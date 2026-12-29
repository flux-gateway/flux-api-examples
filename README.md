# Flux API Examples

English | [简体中文](./README.zh-CN.md)

Runnable quickstart examples and client configuration templates for **[Flux](https://tryflux.net)** — a unified multi-model AI API gateway supporting native **OpenAI**, **Anthropic**, and **Gemini** protocols. Supports self-service electronic invoicing for developer and team expense reimbursement.

- **Console & Model Catalog**: https://tryflux.net
- **Documentation**: https://docs.tryflux.net
- **Support**: support@tryflux.net

> **Security notice**: Never hardcode or commit your real API key. Always load it via the `FLUX_API_KEY` environment variable.

## Endpoints

| Protocol | Primary Base URL | Backup Base URL |
| :--- | :--- | :--- |
| **OpenAI Compatible** | `https://api.tryflux.net/v1` | `https://api.fluxrt.com/v1` |
| **Anthropic Messages** | `https://api.tryflux.net` | `https://api.fluxrt.com` |
| **Gemini Native (`v1beta`)** | `https://api.tryflux.net/v1beta` | `https://api.fluxrt.com/v1beta` |

Both endpoints share the same API keys and balance. Switch `FLUX_BASE_URL` to `https://api.fluxrt.com` whenever you want to use the backup route.

## Repository Structure

```text
flux-api-examples/
├── README.md
├── README.zh-CN.md
├── configs/
│   ├── claude-code.env.example     # Claude Code environment template
│   ├── codex-config.toml.example   # Codex CLI provider template
│   └── openai-compatible.json      # Cursor / Cline / Cherry Studio reference
└── examples/
    ├── curl/
    │   └── cheatsheet.sh           # Ready-to-copy curl commands
    ├── node/
    │   ├── openai-chat.mjs         # Node.js 20+ OpenAI chat & SSE streaming
    │   ├── anthropic-messages.mjs  # Node.js 20+ Anthropic Messages API
    │   └── gemini-image.mjs        # Node.js 20+ Gemini image generation
    └── python/
        └── quickstart.py           # Python 3 stdlib multi-protocol quickstart
```

## Quick Start

Export your API key (create one in the [Flux Console](https://tryflux.net)):

```bash
export FLUX_API_KEY="YOUR_FLUX_API_KEY"
# Optional: override base URL to test the backup route
# export FLUX_BASE_URL="https://api.fluxrt.com"
```

### Node.js 20+ (Zero Dependencies)

```bash
# OpenAI Chat Completions (add --stream for SSE streaming)
node examples/node/openai-chat.mjs
node examples/node/openai-chat.mjs --stream

# Anthropic Messages API
node examples/node/anthropic-messages.mjs

# Gemini Native Image Generation (saves output.png)
node examples/node/gemini-image.mjs "A minimal glass cube on a light studio desk"
```

### Python 3 (Standard Library)

```bash
python3 examples/python/quickstart.py openai
python3 examples/python/quickstart.py anthropic
python3 examples/python/quickstart.py gemini
```

### cURL

```bash
bash examples/curl/cheatsheet.sh
```

## Client & Coding Agent Templates

- **Claude Code**: Copy [`configs/claude-code.env.example`](./configs/claude-code.env.example), fill in your API key, and source it in your shell before running `claude`.
- **Codex CLI**: Merge [`configs/codex-config.toml.example`](./configs/codex-config.toml.example) into `~/.codex/config.toml` and export `FLUX_API_KEY`.
- **Cursor / Cline / Cherry Studio**: Refer to [`configs/openai-compatible.json`](./configs/openai-compatible.json) for Base URL and key fields.

> Make sure the model you request belongs to the model group bound to your API key. Check the latest model IDs in the [Flux Model Marketplace](https://tryflux.net/models).

## Billing, Invoicing & Team Reimbursement

- **Transparent pay-as-you-go metering** with clear per-request usage logs in the console.
- **Self-service electronic invoices (`电子普通发票`)**: Eligible paid orders totaling **¥200+** can be combined in the [Flux Console](https://tryflux.net) using your personal or company title and tax ID.
- **Downloadable PDF invoices & billing records** to streamline developer reimbursement and team reconciliation.
- **Corporate & team inquiries**: Contact [support@tryflux.net](mailto:support@tryflux.net) for business procurement or dedicated requirements.

## Full Documentation & Support

- Setup guides & FAQ: https://docs.tryflux.net
- Self-service electronic invoicing (for eligible paid orders): available in the [Flux Console](https://tryflux.net)
- Email: support@tryflux.net

## License

[MIT](./LICENSE)
