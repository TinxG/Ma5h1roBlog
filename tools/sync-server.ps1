param(
  [Parameter(Mandatory = $true)]
  [string]$KeyPath,
  [string]$Server = "ubuntu@82.156.186.40",
  [int]$Port = 22,
  [string]$RemoteWebRoot = "/var/www/ma5h1ro-blog",
  [string]$RemoteApiDir = "/home/ubuntu/blog",
  [switch]$SyncApi
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot
try {
  if (-not (Test-Path $KeyPath)) {
    throw "SSH key file not found: $KeyPath"
  }

  Write-Host "[1/3] Building static site..."
  npm run clean
  if ($LASTEXITCODE -ne 0) { throw "hexo clean failed" }
  npm run build
  if ($LASTEXITCODE -ne 0) { throw "hexo build failed" }

  $tmpTar = Join-Path ([System.IO.Path]::GetTempPath()) ("ma5h1ro-public-" + [Guid]::NewGuid().ToString("N") + ".tar.gz")
  try {
    Write-Host "[2/3] Packing public/..."
    tar -czf $tmpTar -C public .
    if ($LASTEXITCODE -ne 0) { throw "tar pack failed" }

    Write-Host "[3/3] Uploading and syncing $RemoteWebRoot..."
    scp -i $KeyPath -P $Port -o BatchMode=yes $tmpTar "${Server}:/tmp/ma5h1ro-public.tar.gz"
    if ($LASTEXITCODE -ne 0) { throw "scp public archive failed" }

    $remoteScript = @"
set -e
rm -rf /tmp/ma5h1ro-public.new
mkdir -p /tmp/ma5h1ro-public.new
tar -xzf /tmp/ma5h1ro-public.tar.gz -C /tmp/ma5h1ro-public.new
rm -f /tmp/ma5h1ro-public.tar.gz
find /tmp/ma5h1ro-public.new -type d -exec chmod 755 {} +
find /tmp/ma5h1ro-public.new -type f -exec chmod 644 {} +
mkdir -p "$RemoteWebRoot"
if command -v rsync >/dev/null 2>&1; then
  rsync -a --delete /tmp/ma5h1ro-public.new/ "$RemoteWebRoot/"
else
  find "$RemoteWebRoot" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  cp -a /tmp/ma5h1ro-public.new/. "$RemoteWebRoot/"
fi
rm -rf /tmp/ma5h1ro-public.new
"@
    $remoteScript | ssh -i $KeyPath -p $Port -o BatchMode=yes $Server "tr -d '\r' | bash -s"
    if ($LASTEXITCODE -ne 0) { throw "remote web root sync failed" }

    if ($SyncApi) {
      Write-Host "[+] Syncing api-server.js and restarting like-api..."
      scp -i $KeyPath -P $Port -o BatchMode=yes api-server.js "${Server}:${RemoteApiDir}/api-server.js"
      if ($LASTEXITCODE -ne 0) { throw "scp api-server.js failed" }
      ssh -i $KeyPath -p $Port -o BatchMode=yes $Server "~/.npm-global/bin/pm2 restart like-api"
      if ($LASTEXITCODE -ne 0) { throw "pm2 restart failed" }
    }

    Write-Host "Done! Server synced cleanly (likes.json untouched)."
  } finally {
    Remove-Item -Force -ErrorAction SilentlyContinue $tmpTar
  }
} finally {
  Pop-Location
}
