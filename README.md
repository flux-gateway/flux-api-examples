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
├── scripts/
│   ├── flux-codex-setup.cmd        # Windows one-click setup for Codex
│   ├── flux-codex-setup.sh         # macOS / Linux one-click setup for Codex
│   ├── flux-claude-setup.cmd       # Windows one-click setup for Claude Code
│   └── flux-claude-setup.sh        # macOS / Linux one-click setup for Claude Code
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

## One-Click Setup Scripts (Recommended)

Separate scripts are provided for **Codex** and **Claude Code** so each tool receives its matching API key. All scripts default to the CN-optimized primary endpoint (`https://api.tryflux.net`) and roll back in memory if a write error occurs.

- **Windows** (double-click after closing the client):
  - Codex: [`scripts/flux-codex-setup.cmd`](./scripts/flux-codex-setup.cmd) ([Direct download](https://docs.tryflux.net/scripts/flux-codex-setup.cmd))
  - Claude Code: [`scripts/flux-claude-setup.cmd`](./scripts/flux-claude-setup.cmd) ([Direct download](https://docs.tryflux.net/scripts/flux-claude-setup.cmd))
  - *SmartScreen note*: The scripts are plain-text and open source. If Windows SmartScreen warns on first launch, you can inspect the file in Notepad first, then choose **More info -> Run anyway**.
- **macOS / Linux**:
  ```bash
  # Codex
  (setup=$(mktemp) && trap 'rm -f "$setup"' EXIT && curl -fsSL https://docs.tryflux.net/scripts/flux-codex-setup.sh -o "$setup" && bash "$setup")

  # Claude Code
  (setup=$(mktemp) && trap 'rm -f "$setup"' EXIT && curl -fsSL https://docs.tryflux.net/scripts/flux-claude-setup.sh -o "$setup" && bash "$setup")
  ```
  The Claude Code scripts merge non-destructively into `settings.json` and automatically remove any stale `env.ANTHROPIC_API_KEY` to avoid dual-credential conflicts.

## Client & Coding Agent Templates

- **Claude Code**: Copy [`configs/claude-code.env.example`](./configs/claude-code.env.example), fill in your API key, and source it in your shell before running `claude`.
- **Codex CLI**: Merge [`configs/codex-config.toml.example`](./configs/codex-config.toml.example) into `~/.codex/config.toml` and export `FLUX_API_KEY`.
- **Cursor / Cline / Cherry Studio**: Refer to [`configs/openai-compatible.json`](./configs/openai-compatible.json) for Base URL and key fields.

> Make sure the model you request belongs to the model group bound to your API key. Check the latest model IDs in the [Flux Model Marketplace](https://tryflux.net/models).

## Team Collaboration & Spend Controls

Built for small engineering teams needing shared billing and per-member cost governance:

- **Shared Balance, Isolated Keys**: The team owner funds one balance and shares group entitlements, while each member creates their own team API keys without viewing other members' usage or the owner's balance.
- **Daily / Weekly / Monthly Limits**: Configure default or per-member spending caps that enforce immediately to prevent runaway agent sessions.
- **Usage Trends & Member Comparisons**: Owners see a per-member breakdown in usage logs alongside **member spending trend** and **member spending comparison** charts for straightforward cost reconciliation.
- **Instant Access Revocation**: Disabling a key, removing a member, or pausing a team takes effect immediately with zero cache delay (10 member seats by default; contact support for more).
- **Quick Links**: [Team Console](https://tryflux.net/team) · [Team Documentation](https://docs.tryflux.net/en/docs/flux/team)

## Billing, Invoicing & Team Reimbursement

- **Transparent pay-as-you-go metering** with clear per-request usage logs in the console.
- **Self-service electronic general invoices**: Eligible paid orders totaling **¥200+** can be combined in the [Flux Console](https://tryflux.net) using your personal or company title and tax ID.
- **Downloadable PDF invoices & billing records** to streamline developer reimbursement and team reconciliation.
- **Corporate & team inquiries**: Contact [support@tryflux.net](mailto:support@tryflux.net) for business procurement or dedicated requirements.

## Full Documentation & Support

- Setup guides & FAQ: https://docs.tryflux.net
- Self-service electronic invoicing (for eligible paid orders): available in the [Flux Console](https://tryflux.net)
- Email: support@tryflux.net

## License

[MIT](./LICENSE)
