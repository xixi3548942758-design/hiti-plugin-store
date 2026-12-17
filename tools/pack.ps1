# 打包一个插件并打印 index.json 条目（zip + sha256 + size）
# 用法：pwsh tools/pack.ps1 -Id hello_store -Version 1.0.0
param(
  [Parameter(Mandatory = $true)][string]$Id,
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Repo = 'xixi3548942758-design/hiti-plugin-store'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root "plugins/$Id"
if (-not (Test-Path $src)) { throw "找不到插件源目录: $src" }

$manifestPath = Join-Path $src 'plugin.json'
if (-not (Test-Path $manifestPath)) { throw "缺少 plugin.json: $manifestPath" }
$manifest = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($manifest.version -ne $Version) {
  Write-Warning "plugin.json 的 version=$($manifest.version) 与参数 -Version=$Version 不一致（清单以参数为准，记得改 plugin.json）"
}

$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$zip = Join-Path $dist "$Id.zip"
if (Test-Path $zip) { Remove-Item -Force $zip }

# 把插件目录的内容打进 zip 根（zip 里直接是 plugin.json，不套一层目录）
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($src, $zip, [System.IO.Compression.CompressionLevel]::Optimal, $false)

$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLower()
$size = (Get-Item -LiteralPath $zip).Length
$tag = "$Id-v$Version"
$entry = [ordered]@{
  id          = $Id
  title       = if ($manifest.title) { $manifest.title } else { $Id }
  version     = $Version
  description = if ($manifest.description) { $manifest.description } else { '' }
  author      = if ($manifest.author) { $manifest.author } else { '' }
  download    = "https://github.com/$Repo/releases/download/$tag/$Id.zip"
  sha256      = $hash
  size        = $size
  tags        = @()
}

Write-Host "zip: $zip"
Write-Host "tag: $tag"
Write-Host '--- index.json 条目 ---'
$entry | ConvertTo-Json -Depth 5