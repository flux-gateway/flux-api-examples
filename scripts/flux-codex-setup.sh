#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://api.tryflux.net/v1"
CODEX_DIR="${HOME}/.codex"

if [[ -n "${CODEX_HOME:-}" ]]; then
  if [[ "${CODEX_HOME}" != /* ]]; then
    echo "错误：CODEX_HOME 必须为绝对路径，当前值：${CODEX_HOME}" >&2
    exit 1
  fi
  CODEX_DIR="${CODEX_HOME%/}"
  echo "检测到自定义 CODEX_HOME：${CODEX_DIR}"
fi

echo "=== Flux Codex 一键配置（macOS / Linux）==="
echo "配置目录：${CODEX_DIR}"
echo "接口地址：${BASE_URL}"
echo "提示：请先完全退出 Codex 桌面端及已打开的 Codex CLI 会话。"

for var in OPENAI_BASE_URL OPENAI_API_KEY CODEX_API_KEY; do
  if [[ -n "$(printenv "${var}" 2>/dev/null || true)" ]]; then
    echo "警告：检测到环境变量 ${var}，可能会覆盖客户端配置（本脚本未修改该变量）。" >&2
  fi
done

echo
if [[ -t 0 ]]; then
  read -r -s -p "请粘贴 Flux 的 Codex API Key 并回车（输入已隐藏）：" API_KEY
  echo
elif ( : </dev/tty ) 2>/dev/null; then
  read -r -s -p "请粘贴 Flux 的 Codex API Key 并回车（输入已隐藏）：" API_KEY </dev/tty
  echo
elif [[ -p /dev/stdin || -f /dev/stdin ]]; then
  IFS= read -r API_KEY || true
else
  echo "错误：无法读取交互输入，请在终端中运行本脚本。" >&2
  exit 1
fi

# Strip surrounding CR/LF/spaces
API_KEY="${API_KEY//$'\r'/}"
API_KEY="${API_KEY#"${API_KEY%%[![:space:]]*}"}"
API_KEY="${API_KEY%"${API_KEY##*[![:space:]]}"}"

if [[ -z "${API_KEY}" ]]; then
  echo "错误：API Key 不能为空。" >&2
  exit 1
fi
if ! LC_ALL=C printf '%s' "${API_KEY}" | grep -Eq '^[!-~]+$'; then
  echo "错误：API Key 包含空格或非 ASCII 异常字符，请重新复制纯密钥。" >&2
  exit 1
fi
if [[ "${API_KEY}" == *'"'* || "${API_KEY}" == *'\'* ]]; then
  echo "错误：API Key 包含非法引号或反斜杠字符。" >&2
  exit 1
fi

mkdir -p "${CODEX_DIR}"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/flux-setup.XXXXXX")"
FILES=("flux-models.json" "config.toml" "auth.json")
APPLIED=0

cleanup() {
  local rc=$?
  if [[ "${rc}" -ne 0 && "${APPLIED}" -eq 1 ]]; then
    for f in "${FILES[@]}"; do
      if [[ -f "${TMP_DIR}/orig_${f}" ]]; then
        cp -p "${TMP_DIR}/orig_${f}" "${CODEX_DIR}/${f}" 2>/dev/null || true
      elif [[ -e "${CODEX_DIR}/${f}" ]]; then
        rm -f "${CODEX_DIR}/${f}" 2>/dev/null || true
      fi
    done
    echo "写入失败，已自动回滚原有文件。" >&2
  fi
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

for f in "${FILES[@]}"; do
  if [[ -f "${CODEX_DIR}/${f}" ]]; then
    cp -p "${CODEX_DIR}/${f}" "${TMP_DIR}/orig_${f}"
  fi
done

cat >"${TMP_DIR}/flux-models.json" <<'EOF'
{
  "models": [
    {
      "slug": "gpt-6.3-astra",
      "display_name": "GPT-6.3 Astra",
      "description": "Complex coding and architecture tasks",
      "priority": 0,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"],
      "context_window": 272000
    },
    {
      "slug": "gpt-6.2-astra",
      "display_name": "GPT-6.2 Astra",
      "description": "Complex coding tasks",
      "priority": 1,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"],
      "context_window": 272000
    },
    {
      "slug": "gpt-6.2-sol",
      "display_name": "GPT-6.2 Sol",
      "description": "Everyday coding and review",
      "priority": 2,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"],
      "context_window": 500000
    },
    {
      "slug": "gpt-6.1-terra",
      "display_name": "GPT-6.1 Terra",
      "description": "General coding",
      "priority": 3,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    },
    {
      "slug": "gpt-6.1-sol",
      "display_name": "GPT-6.1 Sol",
      "description": "Everyday coding",
      "priority": 4,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    },
    {
      "slug": "gpt-6-astra",
      "display_name": "GPT-6 Astra",
      "description": "Complex coding tasks",
      "priority": 5,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    },
    {
      "slug": "gpt-6-sol",
      "display_name": "GPT-6 Sol",
      "description": "Everyday coding",
      "priority": 6,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    },
    {
      "slug": "gpt-5.6-terra",
      "display_name": "GPT-5.6 Terra",
      "description": "General coding",
      "priority": 7,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    },
    {
      "slug": "gpt-5.6-sol",
      "display_name": "GPT-5.6 Sol",
      "description": "Everyday coding",
      "priority": 8,
      "default_reasoning_level": "medium",
      "supported_reasoning_levels": [
        { "effort": "low", "description": "low" },
        { "effort": "medium", "description": "medium" },
        { "effort": "high", "description": "high" },
        { "effort": "xhigh", "description": "xhigh" }
      ],
      "shell_type": "shell_command",
      "visibility": "list",
      "supported_in_api": true,
      "base_instructions": "You are Codex, a coding assistant. Help the user complete and verify their work.",
      "supports_reasoning_summaries": false,
      "support_verbosity": false,
      "truncation_policy": { "mode": "tokens", "limit": 10000 },
      "supports_parallel_tool_calls": false,
      "experimental_supported_tools": [],
      "input_modalities": ["text", "image"]
    }
  ]
}
EOF

CATALOG_PATH="${CODEX_DIR}/flux-models.json"
cat >"${TMP_DIR}/config.toml" <<EOF
model_provider = "flux"
openai_base_url = "${BASE_URL}"
model = "gpt-6.3-astra"
review_model = "gpt-6.2-sol"
model_reasoning_effort = "xhigh"
model_catalog_json = "${CATALOG_PATH}"
disable_response_storage = true
network_access = "enabled"
cli_auth_credentials_store = "file"

[model_providers.flux]
name = "OpenAI"
base_url = "${BASE_URL}"
wire_api = "responses"
requires_openai_auth = true
EOF

printf '{"OPENAI_API_KEY":"%s"}\n' "${API_KEY}" >"${TMP_DIR}/auth.json"

APPLIED=1
for f in "${FILES[@]}"; do
  cp "${TMP_DIR}/${f}" "${CODEX_DIR}/${f}"
  if ! cmp -s "${TMP_DIR}/${f}" "${CODEX_DIR}/${f}"; then
    echo "错误：文件回读校验失败：${CODEX_DIR}/${f}" >&2
    exit 1
  fi
done
chmod 600 "${CODEX_DIR}/auth.json"

echo
echo "配置完成，已写入并完成回读校验。"
echo "已更新：${CODEX_DIR} 下的 flux-models.json、config.toml、auth.json"
echo "默认模型：gpt-6.3-astra（已保留远程压缩配置）"
echo "接口地址：${BASE_URL}（已使用国内优化主线路）"
echo "安全提醒：auth.json 中包含你的 API Key 明文（权限 600），请勿分享给他人。"
echo "请重新打开 Codex 桌面端或重启 Codex CLI 会话后开始使用。"
