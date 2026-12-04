# 把「快乐学习岛」装成本机应用：桌面 + 开始菜单快捷方式，独立 App 窗口，离线可用
# 用法：powershell -ExecutionPolicy Bypass -File 安装到本机.ps1
$ErrorActionPreference = 'Stop'

$AppDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Index  = Join-Path $AppDir 'index.html'
$Ico    = Join-Path $AppDir 'icon.ico'
$Edge   = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
if (-not (Test-Path $Edge)) { $Edge = 'C:\Program Files\Microsoft\Edge\Application\msedge.exe' }
if (-not (Test-Path $Edge)) { throw 'Edge not found' }
if (-not (Test-Path $Index)) { throw ('index.html not found: ' + $Index) }

$url  = ([uri]$Index).AbsoluteUri
$appArgs = '--app=' + $url + ' --window-size=1280,880 --user-data-dir=' + (Join-Path $AppDir 'userdata')

function NewShortcut([string]$path) {
  $dir = Split-Path -Parent $path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  $ws = New-Object -ComObject WScript.Shell
  $sc = $ws.CreateShortcut($path)
  $sc.TargetPath = $Edge
  $sc.Arguments = $appArgs
  $sc.WorkingDirectory = $AppDir
  $sc.Description = '快乐学习岛 · 数学 识字 英语 闯关'
  if (Test-Path $Ico) { $sc.IconLocation = $Ico + ',0' }
  $sc.Save()
  return $path
}

$desktop = [Environment]::GetFolderPath('Desktop')
$made = @()
$made += NewShortcut (Join-Path $desktop '快乐学习岛.lnk')
$made += NewShortcut (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\快乐学习岛.lnk')

Write-Host 'installed:'
$made | ForEach-Object { Write-Host ('  ' + $_) }
Write-Host ''
Write-Host ('app dir: ' + $AppDir)
