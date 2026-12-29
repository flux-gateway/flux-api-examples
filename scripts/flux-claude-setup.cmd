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

$baseUrl = 'https://api.tryflux.net'
$utf8NoBom = [Text.UTF8Encoding]::new($false)

$claudeDir = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.claude'
if ($env:CLAUDE_CONFIG_DIR) {
    if ($env:CLAUDE_CONFIG_DIR -notmatch '^(?:[A-Za-z]:[\\/]|\\\\)') {
        throw 'CLAUDE_CONFIG_DIR 必须为绝对路径，请检查环境变量后重试。'
    }
    $claudeDir = [IO.Path]::GetFullPath($env:CLAUDE_CONFIG_DIR)
    Write-Host "检测到自定义 CLAUDE_CONFIG_DIR：$claudeDir" -ForegroundColor Yellow
}

$settingsPath = Join-Path $claudeDir 'settings.json'

Write-Host '=== Flux Claude Code 一键配置（Windows）===' -ForegroundColor Cyan
Write-Host "配置文件：$settingsPath"
Write-Host "接口地址：$baseUrl（Anthropic 原生协议，不带 /v1）"
Write-Host '说明：会保留 settings.json 中已有的其他设置和环境变量，仅更新 Flux 所需字段。'

foreach ($envName in @('ANTHROPIC_BASE_URL', 'ANTHROPIC_AUTH_TOKEN', 'ANTHROPIC_API_KEY')) {
    if ([Environment]::GetEnvironmentVariable($envName)) {
        if ($envName -eq 'ANTHROPIC_API_KEY') {
            Write-Warning '检测到系统环境变量 ANTHROPIC_API_KEY，会导致 Claude Code 额外携带 x-api-key 请求头并与 Flux 冲突，建议在系统环境变量中移除或取消设置（本脚本未修改系统环境变量）。'
        } else {
            Write-Warning "检测到环境变量 $envName，可能会覆盖 settings.json（本脚本未修改该变量）。"
        }
    }
}

Write-Host ''
$secureKey = Read-Host '请粘贴 Flux 的 Claude API Key 并回车（输入已隐藏）' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
try {
    $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim()
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if ([string]::IsNullOrEmpty($apiKey) -or $apiKey -notmatch '^[!-~]+$' -or $apiKey.Contains('"') -or $apiKey.Contains('\')) {
    throw 'API Key 为空或包含异常字符，请重新复制纯密钥后重试。'
}

$hadFile = [IO.File]::Exists($settingsPath)
$origBytes = $null
if ($hadFile) {
    $origBytes = [IO.File]::ReadAllBytes($settingsPath)
    $rawText = [IO.File]::ReadAllText($settingsPath, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    if ([string]::IsNullOrWhiteSpace($rawText)) {
        $configObj = [PSCustomObject]@{}
    } else {
        try {
            $parsed = $rawText | ConvertFrom-Json
        } catch {
            throw "现有 settings.json 格式损坏，无法安全合并，已中止写入：$settingsPath"
        }
        if ($null -eq $parsed -or $parsed -is [Array] -or $parsed -is [string] -or $parsed -is [ValueType]) {
            throw "现有 settings.json 根节点不是 JSON 对象，已中止写入：$settingsPath"
        }
        $configObj = $parsed
    }
} else {
    $configObj = [PSCustomObject]@{}
}

if (-not ($configObj.PSObject.Properties.Name -contains 'env') -or $null -eq $configObj.env) {
    $configObj | Add-Member -MemberType NoteProperty -Name 'env' -Value ([PSCustomObject]@{}) -Force
} elseif ($configObj.env -is [Array] -or $configObj.env -is [string] -or $configObj.env -is [ValueType]) {
    throw "现有 settings.json 的 env 字段不是 JSON 对象，已中止写入：$settingsPath"
}

if (($configObj.PSObject.Properties.Name -contains 'apiKeyHelper') -and -not [string]::IsNullOrWhiteSpace([string]$configObj.apiKeyHelper)) {
    Write-Warning '检测到 settings.json 中存在 apiKeyHelper 配置，可能会与 ANTHROPIC_AUTH_TOKEN 冲突；如遇认证异常请手动移除 apiKeyHelper。'
}

if ($configObj.env.PSObject.Properties.Name -contains 'ANTHROPIC_API_KEY') {
    $null = $configObj.env.PSObject.Properties.Remove('ANTHROPIC_API_KEY')
    Write-Host '检测到 settings.json 中存在旧认证字段 ANTHROPIC_API_KEY，已自动移除以避免与 ANTHROPIC_AUTH_TOKEN 冲突并防止旧密钥随请求发送。' -ForegroundColor Yellow
}

$fluxEnv = [ordered]@{
    ANTHROPIC_BASE_URL                    = $baseUrl
    ANTHROPIC_AUTH_TOKEN                  = $apiKey
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = '1'
    CLAUDE_CODE_ATTRIBUTION_HEADER        = '0'
}

foreach ($entry in $fluxEnv.GetEnumerator()) {
    $configObj.env | Add-Member -MemberType NoteProperty -Name $entry.Key -Value $entry.Value -Force
}

$outJson = ($configObj | ConvertTo-Json -Depth 20) + "`r`n"

$null = [IO.Directory]::CreateDirectory($claudeDir)

try {
    [IO.File]::WriteAllText($settingsPath, $outJson, $utf8NoBom)
    $checkRaw = [IO.File]::ReadAllText($settingsPath, $utf8NoBom)
    $checkObj = $checkRaw | ConvertFrom-Json
    foreach ($entry in $fluxEnv.GetEnumerator()) {
        if ($checkObj.env.($entry.Key) -cne $entry.Value) {
            throw "回读校验失败：$($entry.Key) 不一致"
        }
    }
    if ($checkObj.env.PSObject.Properties.Name -contains 'ANTHROPIC_API_KEY') {
        throw '回读校验失败：ANTHROPIC_API_KEY 未移除'
    }
} catch {
    $errMsg = $_.Exception.Message
    try {
        if ($hadFile -and $null -ne $origBytes) {
            [IO.File]::WriteAllBytes($settingsPath, $origBytes)
        } elseif ((-not $hadFile) -and [IO.File]::Exists($settingsPath)) {
            [IO.File]::Delete($settingsPath)
        }
    } catch {
        Write-Warning "回滚文件失败：$settingsPath"
    }
    throw "写入失败，已自动回滚原有文件。原因：$errMsg"
}

Write-Host ''
Write-Host '配置完成，已写入并完成回读校验。' -ForegroundColor Green
Write-Host "已更新：$settingsPath"
Write-Host "接口地址：$baseUrl（已使用国内优化主线路）"
Write-Host '安全提醒：settings.json 中包含你的 API Key 明文，请勿分享给他人。'
Write-Host '请重新打开终端或重启 VS Code / Claude Code 后开始使用。'
