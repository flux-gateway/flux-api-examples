@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion
set "FLUX_SELF=%~f0"
powershell.exe -NoLogo -NoProfile -Command "try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false); $s = [IO.File]::ReadAllText($env:FLUX_SELF, [Text.Encoding]::UTF8); & ([scriptblock]::Create(($s -split '#PS_START\r?\n', 2)[1])) } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
set "rc=%errorlevel%"
echo.
pause
exit /b %rc%
#PS_START
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$baseUrl = 'https://api.tryflux.net/v1'
$utf8NoBom = [Text.UTF8Encoding]::new($false)

$codexDir = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.codex'
if ($env:CODEX_HOME) {
    if ($env:CODEX_HOME -notmatch '^(?:[A-Za-z]:[\\/]|\\\\)') {
        throw 'CODEX_HOME 必须为绝对路径，请检查环境变量后重试。'
    }
    $codexDir = [IO.Path]::GetFullPath($env:CODEX_HOME)
    Write-Host "检测到自定义 CODEX_HOME：$codexDir" -ForegroundColor Yellow
}

Write-Host '=== Flux Codex 一键配置（Windows）===' -ForegroundColor Cyan
Write-Host "配置目录：$codexDir"
Write-Host "接口地址：$baseUrl"
Write-Host '提示：请先完全退出 Codex 桌面端及已打开的 Codex CLI 会话。'
Write-Host '本脚本仅修改当前 Windows 用户的本地配置，不修改 WSL 或远程主机。'

foreach ($envName in @('OPENAI_BASE_URL', 'OPENAI_API_KEY', 'CODEX_API_KEY')) {
    if ([Environment]::GetEnvironmentVariable($envName)) {
        Write-Warning "检测到环境变量 $envName，可能会覆盖客户端配置（本脚本未修改该变量）。"
    }
}

Write-Host ''
$secureKey = Read-Host '请粘贴 Flux 的 Codex API Key 并回车（输入已隐藏）' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
try {
    $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim()
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if ([string]::IsNullOrEmpty($apiKey) -or $apiKey -notmatch '^[!-~]+$' -or $apiKey.Contains('"') -or $apiKey.Contains('\')) {
    throw 'API Key 为空或包含异常字符，请重新复制纯密钥后重试。'
}

$catalog = @'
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
'@

$catalogFile = Join-Path $codexDir 'flux-models.json'
$catalogTomlPath = $catalogFile.Replace('\', '/')
$configToml = @"
model_provider = "flux"
openai_base_url = "$baseUrl"
model = "gpt-6.3-astra"
review_model = "gpt-6.2-sol"
model_reasoning_effort = "xhigh"
model_catalog_json = "$catalogTomlPath"
disable_response_storage = true
network_access = "enabled"
windows_wsl_setup_acknowledged = true
cli_auth_credentials_store = "file"

[model_providers.flux]
name = "OpenAI"
base_url = "$baseUrl"
wire_api = "responses"
requires_openai_auth = true
"@
$authJson = ConvertTo-Json -InputObject @{ OPENAI_API_KEY = $apiKey } -Compress

$targets = @(
    @{ Name = 'flux-models.json'; Content = $catalog },
    @{ Name = 'config.toml';      Content = $configToml },
    @{ Name = 'auth.json';        Content = $authJson }
)

$null = [IO.Directory]::CreateDirectory($codexDir)

# Snapshot existing files in memory so any partial write rolls back cleanly.
$snapshot = @{}
foreach ($t in $targets) {
    $path = Join-Path $codexDir $t.Name
    if ([IO.File]::Exists($path)) {
        $snapshot[$t.Name] = [IO.File]::ReadAllBytes($path)
    } else {
        $snapshot[$t.Name] = $null
    }
}

try {
    foreach ($t in $targets) {
        $path = Join-Path $codexDir $t.Name
        [IO.File]::WriteAllText($path, $t.Content, $utf8NoBom)
        $readBack = [IO.File]::ReadAllText($path, $utf8NoBom)
        if ($readBack -cne $t.Content) {
            throw "文件回读校验失败：$path"
        }
    }
} catch {
    $errMsg = $_.Exception.Message
    foreach ($t in $targets) {
        $path = Join-Path $codexDir $t.Name
        try {
            $oldBytes = $snapshot[$t.Name]
            if ($null -ne $oldBytes) {
                [IO.File]::WriteAllBytes($path, $oldBytes)
            } elseif ([IO.File]::Exists($path)) {
                [IO.File]::Delete($path)
            }
        } catch {
            Write-Warning "回滚文件失败：$path"
        }
    }
    throw "写入失败，已自动回滚原有文件。原因：$errMsg"
}

Write-Host ''
Write-Host '配置完成，已写入并完成回读校验。' -ForegroundColor Green
Write-Host "已更新：$codexDir 下的 flux-models.json、config.toml、auth.json"
Write-Host '默认模型：gpt-6.3-astra（已保留远程压缩配置）'
Write-Host "接口地址：$baseUrl（已使用国内优化主线路）"
Write-Host '安全提醒：auth.json 中包含你的 API Key 明文，请勿分享给他人。'
Write-Host '请重新打开 Codex 桌面端或重启 Codex CLI 会话后开始使用。'
