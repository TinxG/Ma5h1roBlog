param(
  [Parameter(Mandatory = $true)]
  [string]$KeyPath,
  [string]$Server = "ubuntu@82.156.186.40",
  [int]$Port = 22,
  [string]$RemoteBlogDir = "/home/ubuntu/blog",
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

    Write-Host "[3/3] Uploading and swapping remote public/..."
    scp -i $KeyPath -P $Port -o BatchMode=yes $tmpTar "${Server}:/tmp/ma5h1ro-public.tar.gz"
    if ($LASTEXITCODE -ne 0) { throw "scp public archive failed" }

    $remoteSwap = "set -e; rm -rf $RemoteBlogDir/public.new; mkdir -p $RemoteBlogDir/public.new; tar -xzf /tmp/ma5h1ro-public.tar.gz -C $RemoteBlogDir/public.new; rm -f /tmp/ma5h1ro-public.tar.gz; rm -rf $RemoteBlogDir/public.bak; if [ -d $RemoteBlogDir/public ]; then mv $RemoteBlogDir/public $RemoteBlogDir/public.bak; fi; mv $RemoteBlogDir/public.new $RemoteBlogDir/public"
    ssh -i $KeyPath -p $Port -o BatchMode=yes $Server $remoteSwap
    if ($LASTEXITCODE -ne 0) { throw "remote swap failed" }

    if ($SyncApi) {
      Write-Host "[+] Syncing api-server.js and restarting like-api..."
      scp -i $KeyPath -P $Port -o BatchMode=yes api-server.js "${Server}:${RemoteBlogDir}/api-server.js"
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
