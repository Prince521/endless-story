param(
  [string]$Origin = 'https://prince521.github.io'
)

# 允许线上网页（GitHub Pages）访问本机 Ollama
$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.WindowTitle = 'Allow web page to use local Ollama'

function Find-OllamaExe {
  $candidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'),
    (Join-Path $env:ProgramFiles 'Ollama\ollama.exe')
  )
  foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
  $cmd = Get-Command ollama -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  return $null
}
function Find-OllamaApp {
  $candidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama app.exe'),
    (Join-Path $env:ProgramFiles 'Ollama\ollama app.exe')
  )
  foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
  return $null
}
function Test-Origin {
  param([string]$o)
  try {
    $r = Invoke-WebRequest -Uri 'http://127.0.0.1:11434/api/tags' -Headers @{ Origin = $o } -UseBasicParsing -TimeoutSec 5
    return ($r.StatusCode -eq 200)
  } catch { return $false }
}
function Wait-Server {
  for ($i = 0; $i -lt 30; $i++) {
    try {
      $r = Invoke-WebRequest -Uri 'http://127.0.0.1:11434/api/tags' -UseBasicParsing -TimeoutSec 3
      if ($r.StatusCode -eq 200) { return $true }
    } catch { }
    Start-Sleep -Seconds 2
  }
  return $false
}

Write-Host ''
Write-Host '  ============================================' -ForegroundColor DarkYellow
Write-Host '   允许网页使用本地 Ollama' -ForegroundColor Yellow
Write-Host '  ============================================' -ForegroundColor DarkYellow
Write-Host ''
Write-Host "  放行站点： $Origin"

$exe = Find-OllamaExe
$app = Find-OllamaApp
if (-not $exe) {
  Write-Host ''
  Write-Host '  [!] 没找到 Ollama，请先安装：https://ollama.com/download' -ForegroundColor Red
  Write-Host ''
  Read-Host '  按回车关闭'
  exit 1
}

# 1) 写用户环境变量（以后开机也生效）
[Environment]::SetEnvironmentVariable('OLLAMA_ORIGINS', $Origin, 'User')
Write-Host '  [1/3] 已写入环境变量 OLLAMA_ORIGINS' -ForegroundColor Green

# 2) 彻底重启：托盘程序 + 服务都要杀掉
Get-Process -Name 'ollama', 'ollama app' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
$env:OLLAMA_ORIGINS = $Origin

$started = $false
if ($app) {
  Start-Process -FilePath $app | Out-Null
  if (Wait-Server) {
    if (Test-Origin $Origin) { $started = $true }
  }
  if (-not $started) {
    Get-Process -Name 'ollama', 'ollama app' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
  }
}
if (-not $started) {
  # 兜底：直接起服务（继承当前进程的环境变量）
  Start-Process -FilePath $exe -ArgumentList 'serve' -WindowStyle Hidden | Out-Null
  [void](Wait-Server)
  $started = Test-Origin $Origin
}
Write-Host '  [2/3] 已重启 Ollama' -ForegroundColor Green

# 3) 验证
if ($started) {
  Write-Host '  [3/3] 验证通过：网页已可以调用本机模型 ✔' -ForegroundColor Green
  Write-Host ''
  Write-Host '  打开网页：https://prince521.github.io/endless-story/' -ForegroundColor Cyan
  Write-Host '  右上角 ⚙ → 通道选「本地 Ollama」→ 保存设置' -ForegroundColor Gray
  Write-Host '  浏览器若弹出「允许访问本地网络」，点允许。' -ForegroundColor Gray
} else {
  Write-Host '  [3/3] 验证失败' -ForegroundColor Red
  Write-Host '        可手动在命令行运行： ollama serve' -ForegroundColor Gray
  Write-Host '        并确认系统变量里有 OLLAMA_ORIGINS' -ForegroundColor Gray
}
Write-Host ''
Read-Host '  按回车关闭'
