#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://api.tryflux.net"
CLAUDE_DIR="${HOME}/.claude"

if [[ -n "${CLAUDE_CONFIG_DIR:-}" ]]; then
  if [[ "${CLAUDE_CONFIG_DIR}" != /* ]]; then
    echo "错误：CLAUDE_CONFIG_DIR 必须为绝对路径，当前值：${CLAUDE_CONFIG_DIR}" >&2
    exit 1
  fi
  CLAUDE_DIR="${CLAUDE_CONFIG_DIR%/}"
  echo "检测到自定义 CLAUDE_CONFIG_DIR：${CLAUDE_DIR}"
fi

SETTINGS_PATH="${CLAUDE_DIR}/settings.json"

echo "=== Flux Claude Code 一键配置（macOS / Linux）==="
echo "配置文件：${SETTINGS_PATH}"
echo "接口地址：${BASE_URL}（Anthropic 原生协议，不带 /v1）"
echo "说明：会保留 settings.json 中已有的其他设置和环境变量，仅更新 Flux 所需字段。"

for var in ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_API_KEY; do
  if [[ -n "$(printenv "${var}" 2>/dev/null || true)" ]]; then
    if [[ "${var}" == "ANTHROPIC_API_KEY" ]]; then
      echo "警告：检测到环境变量 ANTHROPIC_API_KEY，会导致 Claude Code 额外携带 x-api-key 请求头并与 Flux 冲突，建议 unset 或从 shell 配置中移除（本脚本未修改该变量）。" >&2
    else
      echo "警告：检测到环境变量 ${var}，可能会覆盖 settings.json（本脚本未修改该变量）。" >&2
    fi
  fi
done

echo
if [[ -t 0 ]]; then
  read -r -s -p "请粘贴 Flux 的 Claude API Key 并回车（输入已隐藏）：" API_KEY
  echo
elif ( : </dev/tty ) 2>/dev/null; then
  read -r -s -p "请粘贴 Flux 的 Claude API Key 并回车（输入已隐藏）：" API_KEY </dev/tty
  echo
elif [[ -p /dev/stdin || -f /dev/stdin ]]; then
  IFS= read -r API_KEY || true
else
  echo "错误：无法读取交互输入，请在终端中运行本脚本。" >&2
  exit 1
fi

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

RUNTIME=""
if command -v node >/dev/null 2>&1; then
  RUNTIME="node"
else
  PY_BIN="$(command -v python3 || true)"
  if [[ -n "${PY_BIN}" ]]; then
    if [[ "$(uname -s 2>/dev/null || echo '')" != "Darwin" || "${PY_BIN}" != "/usr/bin/python3" ]] || xcode-select -p >/dev/null 2>&1; then
      if "${PY_BIN}" --version >/dev/null 2>&1; then
        RUNTIME="python3"
      fi
    fi
  fi
fi

if [[ -f "${SETTINGS_PATH}" && -z "${RUNTIME}" ]]; then
  echo "错误：检测到已有 ${SETTINGS_PATH}，但系统未安装 node 或 python3，无法安全合并 JSON。" >&2
  echo "请安装 Node.js 或 Python 3 后重试，或手动将以下 env 字段合并进 settings.json：" >&2
  cat >&2 <<EOF
{
  "env": {
    "ANTHROPIC_BASE_URL": "${BASE_URL}",
    "ANTHROPIC_AUTH_TOKEN": "<YOUR_FLUX_API_KEY>",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "CLAUDE_CODE_ATTRIBUTION_HEADER": "0"
  }
}
EOF
  exit 1
fi

mkdir -p "${CLAUDE_DIR}"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/flux-setup.XXXXXX")"
HAD_FILE=0
APPLIED=0

cleanup() {
  local rc=$?
  if [[ "${rc}" -ne 0 && "${APPLIED}" -eq 1 ]]; then
    if [[ "${HAD_FILE}" -eq 1 && -f "${TMP_DIR}/orig_settings.json" ]]; then
      cp -p "${TMP_DIR}/orig_settings.json" "${SETTINGS_PATH}" 2>/dev/null || true
    elif [[ "${HAD_FILE}" -eq 0 && -e "${SETTINGS_PATH}" ]]; then
      rm -f "${SETTINGS_PATH}" 2>/dev/null || true
    fi
    echo "写入失败，已自动回滚原有文件。" >&2
  fi
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

if [[ -f "${SETTINGS_PATH}" ]]; then
  HAD_FILE=1
  cp -p "${SETTINGS_PATH}" "${TMP_DIR}/orig_settings.json"
fi

to_runtime_path() {
  local p="$1"
  case "$(uname -s 2>/dev/null || echo '')" in
    MINGW*|MSYS*|CYGWIN*)
      if command -v cygpath >/dev/null 2>&1; then
        cygpath -w "$p"
        return
      fi
      ;;
  esac
  printf '%s' "$p"
}

OUT_FILE="${TMP_DIR}/settings.json"

if [[ -n "${RUNTIME}" ]]; then
  SRC_ARG=""
  if [[ "${HAD_FILE}" -eq 1 ]]; then
    SRC_ARG="$(to_runtime_path "${TMP_DIR}/orig_settings.json")"
  fi
  DST_ARG="$(to_runtime_path "${OUT_FILE}")"

  export FLUX_MERGE_SRC="${SRC_ARG}"
  export FLUX_MERGE_DST="${DST_ARG}"
  export FLUX_BASE_URL="${BASE_URL}"
  export FLUX_API_KEY_VALUE="${API_KEY}"

  if [[ "${RUNTIME}" == "node" ]]; then
    node -e '
const fs = require("fs");
const src = process.env.FLUX_MERGE_SRC;
const dst = process.env.FLUX_MERGE_DST;
let data = {};
if (src) {
  const raw = fs.readFileSync(src, "utf8").replace(/^\uFEFF/, "");
  if (raw.trim() !== "") {
    data = JSON.parse(raw);
    if (data === null || typeof data !== "object" || Array.isArray(data)) {
      throw new Error("现有 settings.json 根节点不是 JSON 对象");
    }
  }
}
if (data.env === undefined || data.env === null) {
  data.env = {};
} else if (typeof data.env !== "object" || Array.isArray(data.env)) {
  throw new Error("现有 settings.json 的 env 字段不是 JSON 对象");
}
if (Object.prototype.hasOwnProperty.call(data, "apiKeyHelper") && String(data.apiKeyHelper || "").trim() !== "") {
  console.error("警告：检测到 settings.json 中存在 apiKeyHelper 配置，可能会与 ANTHROPIC_AUTH_TOKEN 冲突；如遇认证异常请手动移除 apiKeyHelper。");
}
if (Object.prototype.hasOwnProperty.call(data.env, "ANTHROPIC_API_KEY")) {
  delete data.env.ANTHROPIC_API_KEY;
  console.error("检测到 settings.json 中存在旧认证字段 ANTHROPIC_API_KEY，已自动移除以避免与 ANTHROPIC_AUTH_TOKEN 冲突并防止旧密钥随请求发送。");
}
data.env.ANTHROPIC_BASE_URL = process.env.FLUX_BASE_URL;
data.env.ANTHROPIC_AUTH_TOKEN = process.env.FLUX_API_KEY_VALUE;
data.env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
data.env.CLAUDE_CODE_ATTRIBUTION_HEADER = "0";
if (Object.prototype.hasOwnProperty.call(data.env, "ANTHROPIC_API_KEY")) {
  throw new Error("回读校验失败：ANTHROPIC_API_KEY 未移除");
}
fs.writeFileSync(dst, JSON.stringify(data, null, 2) + "\n", "utf8");
'
  else
    python3 -c '
import json, os, sys
src = os.environ.get("FLUX_MERGE_SRC", "")
dst = os.environ["FLUX_MERGE_DST"]
data = {}
if src:
    with open(src, "r", encoding="utf-8-sig") as f:
        raw = f.read()
    if raw.strip():
        data = json.loads(raw)
        if not isinstance(data, dict):
            raise ValueError("现有 settings.json 根节点不是 JSON 对象")
if data.get("env") is None:
    data["env"] = {}
elif not isinstance(data["env"], dict):
    raise ValueError("现有 settings.json 的 env 字段不是 JSON 对象")
if data.get("apiKeyHelper") and str(data.get("apiKeyHelper")).strip():
    print("警告：检测到 settings.json 中存在 apiKeyHelper 配置，可能会与 ANTHROPIC_AUTH_TOKEN 冲突；如遇认证异常请手动移除 apiKeyHelper。", file=sys.stderr)
if "ANTHROPIC_API_KEY" in data["env"]:
    del data["env"]["ANTHROPIC_API_KEY"]
    print("检测到 settings.json 中存在旧认证字段 ANTHROPIC_API_KEY，已自动移除以避免与 ANTHROPIC_AUTH_TOKEN 冲突并防止旧密钥随请求发送。", file=sys.stderr)
data["env"]["ANTHROPIC_BASE_URL"] = os.environ["FLUX_BASE_URL"]
data["env"]["ANTHROPIC_AUTH_TOKEN"] = os.environ["FLUX_API_KEY_VALUE"]
data["env"]["CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC"] = "1"
data["env"]["CLAUDE_CODE_ATTRIBUTION_HEADER"] = "0"
if "ANTHROPIC_API_KEY" in data["env"]:
    raise ValueError("回读校验失败：ANTHROPIC_API_KEY 未移除")
with open(dst, "w", encoding="utf-8", newline="\n") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write("\n")
'
  fi

  unset FLUX_MERGE_SRC FLUX_MERGE_DST FLUX_BASE_URL FLUX_API_KEY_VALUE
else
  cat >"${OUT_FILE}" <<EOF
{
  "env": {
    "ANTHROPIC_BASE_URL": "${BASE_URL}",
    "ANTHROPIC_AUTH_TOKEN": "${API_KEY}",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "CLAUDE_CODE_ATTRIBUTION_HEADER": "0"
  }
}
EOF
fi

APPLIED=1
cp "${OUT_FILE}" "${SETTINGS_PATH}"
if ! cmp -s "${OUT_FILE}" "${SETTINGS_PATH}"; then
  echo "错误：文件回读校验失败：${SETTINGS_PATH}" >&2
  exit 1
fi
chmod 600 "${SETTINGS_PATH}"

echo
echo "配置完成，已写入并完成回读校验。"
echo "已更新：${SETTINGS_PATH}"
echo "接口地址：${BASE_URL}（已使用国内优化主线路）"
echo "安全提醒：settings.json 中包含你的 API Key 明文（权限 600），请勿分享给他人。"
echo "请重新打开终端或重启 VS Code / Claude Code 后开始使用。"
