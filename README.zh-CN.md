# Flux API 接入示例仓库

[English](./README.md) | 简体中文

本仓库提供 **[Flux](https://tryflux.net)** 多模型统一 AI API 网关的可运行示例代码与常见 Agent / IDE 客户端配置模板，兼容 **OpenAI**、**Anthropic**、**Gemini** 原生协议。支持按量透明计费与自助开具电子普通发票，满足个人及研发团队报销对账需求。

- **控制台与模型广场**：https://tryflux.net
- **完整接入文档**：https://docs.tryflux.net
- **技术支持邮箱**：support@tryflux.net

> **安全提示**：切勿将真实 API Key 硬编码或提交到公开仓库。所有示例均通过环境变量 `FLUX_API_KEY` 读取密钥。

## 接入端点（主备双线）

| 协议类型 | 主端点（推荐） | 备用端点 | 适用工具 |
| :--- | :--- | :--- | :--- |
| **OpenAI 兼容** | `https://api.tryflux.net/v1` | `https://api.fluxrt.com/v1` | Codex CLI、Cursor、Cline、Cherry Studio、OpenAI SDK |
| **Anthropic 原生** | `https://api.tryflux.net` | `https://api.fluxrt.com` | Claude Code、Claude Desktop、Anthropic SDK |
| **Gemini 原生（`v1beta`）** | `https://api.tryflux.net/v1beta` | `https://api.fluxrt.com/v1beta` | Google GenAI SDK、Gemini 生图 |

两条线路共用同一套 API Key 与余额。如需测试或临时切换备用线路，将环境变量 `FLUX_BASE_URL` 改为 `https://api.fluxrt.com` 即可。

## 快速开始

首先在 [Flux 控制台](https://tryflux.net) 创建 API Key，并在终端设置环境变量：

```bash
export FLUX_API_KEY="YOUR_FLUX_API_KEY"
# 可选：切换为备用端点
# export FLUX_BASE_URL="https://api.fluxrt.com"
```

### Node.js 20+（零第三方依赖）

```bash
# OpenAI 对话（加 --stream 启用 SSE 流式输出）
node examples/node/openai-chat.mjs
node examples/node/openai-chat.mjs --stream

# Anthropic Messages 协议
node examples/node/anthropic-messages.mjs

# Gemini 原生生图（默认保存为 output.png）
node examples/node/gemini-image.mjs "极简白色桌面上的透明玻璃立方体，柔和棚拍光"
```

### Python 3（仅用标准库）

```bash
python3 examples/python/quickstart.py openai
python3 examples/python/quickstart.py anthropic
python3 examples/python/quickstart.py gemini
```

### cURL 命令速查

参见 [`examples/curl/cheatsheet.sh`](./examples/curl/cheatsheet.sh)。

## 一键配置脚本（推荐）

为避免将不同分组的 API Key 填混，**Codex** 与 **Claude Code** 提供各自独立的脚本，默认接入国内优化主线路（`https://api.tryflux.net`），写入前做内存快照、失败自动回滚：

- **Windows**（先完全退出客户端，下载后双击运行并隐藏粘贴 API Key）：
  - Codex：[`scripts/flux-codex-setup.cmd`](./scripts/flux-codex-setup.cmd)（[国内直连下载](https://docs.tryflux.net/scripts/flux-codex-setup.cmd)）
  - Claude Code：[`scripts/flux-claude-setup.cmd`](./scripts/flux-claude-setup.cmd)（[国内直连下载](https://docs.tryflux.net/scripts/flux-claude-setup.cmd)）
  - *提示*：脚本源码公开透明；首次双击如遇 Windows SmartScreen 提示未知发布者，可先用记事本查验内容，再点「更多信息 → 仍要运行」。
- **macOS / Linux**：
  ```bash
  # Codex
  (setup=$(mktemp) && trap 'rm -f "$setup"' EXIT && curl -fsSL https://docs.tryflux.net/scripts/flux-codex-setup.sh -o "$setup" && bash "$setup")

  # Claude Code
  (setup=$(mktemp) && trap 'rm -f "$setup"' EXIT && curl -fsSL https://docs.tryflux.net/scripts/flux-claude-setup.sh -o "$setup" && bash "$setup")
  ```
  Claude Code 脚本会无损合并 `settings.json`，并自动移除旧的 `env.ANTHROPIC_API_KEY`，防止同时发送两份凭据导致鉴权冲突。

## 常见 Agent / 客户端配置模板

- **Claude Code**：参考 [`configs/claude-code.env.example`](./configs/claude-code.env.example) 设置 `ANTHROPIC_BASE_URL`（填域名即可，不要带 `/v1`）与 `ANTHROPIC_AUTH_TOKEN`。
- **Codex CLI**：参考 [`configs/codex-config.toml.example`](./configs/codex-config.toml.example) 合并到 `~/.codex/config.toml`。
- **Cursor / Cline / Cherry Studio**：参考 [`configs/openai-compatible.json`](./configs/openai-compatible.json) 填写 OpenAI 兼容端点 `https://api.tryflux.net/v1`。

> 调用时请确认模型名称在当前 API Key 所绑定的分组支持范围内。最新模型 ID 与费率请以 [模型广场](https://tryflux.net/models) 为准。

## 团队协作与用量管控

面向小型研发团队，提供开箱即用的多人共享与成本控制能力：

- **统一余额、独立密钥**：所有者统一充值并共享分组权益，成员各自创建独立团队 API Key，互相隔离且看不到所有者余额。
- **日 / 周 / 月消费限额**：支持配置默认成员限额或针对单人单独调整，超限自动拦截，避免单个 Agent 会话异常消耗。
- **成员用量趋势与对比**：所有者可在控制台按「成员」维度查看调用明细，并通过**成员消费趋势**与**成员消费对比**图表直观核算团队成本。
- **即时权限回收**：禁用单把团队密钥、移除成员或暂停团队均立即生效（默认支持 10 名成员，可联系扩容）。
- **快速入口**：[团队管理页](https://tryflux.net/team) · [团队功能完整文档](https://docs.tryflux.net/docs/flux/team)

## 自助开票与团队报销

适合有企业研发费用报销、团队采购对账需求的开发者与团队：

- **支持票种**：电子普通发票（支持个人或企业抬头与税号）。
- **开票门槛**：历史已支付订单累计满 **¥200** 即可合并申请。
- **开票流程**：登录 [Flux 控制台](https://tryflux.net) → 进入「自助开票」→ 勾选已支付订单 → 填写抬头、税号与收票邮箱并提交 → 开具后直接下载电子发票 PDF。
- **企业定制 / 对公咨询**：如需团队采购或大额接入支持，请联系 [support@tryflux.net](mailto:support@tryflux.net)。

## 常见问题

- **为什么请求报 `401` 或 `403`？** 请检查 API Key 是否完整复制、认证头是否正确（OpenAI 使用 `Authorization: Bearer ...`，Anthropic 使用 `x-api-key` 或 `Authorization: Bearer`，Gemini 使用 `x-goog-api-key`）。
- **支持企业和个人开票吗？** 支持。满足条件的已支付订单可在控制台提交自助开票申请，方便报销与财务对账。
- **完整文档在哪里？** 参见 https://docs.tryflux.net 。

## 许可协议

[MIT](./LICENSE)
