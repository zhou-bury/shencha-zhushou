param(
  [int]$Port = 8000,
  [switch]$NoOpen
)

# Static file server based on .NET HttpListener. No external tools required.
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")

try {
  $listener.Start()
} catch {
  Write-Host ""
  Write-Host "ERROR: cannot start server on port $Port (maybe already in use)."
  Write-Host "Edit 启动.bat and change -Port to another number, e.g. 8001."
  exit 1
}

Write-Host ""
Write-Host "Gas safety audit helper is running:"
Write-Host "    http://localhost:$Port/"
Write-Host ""
Write-Host "Keep this window open while using the app. Close this window to stop."
Write-Host ""

if (-not $NoOpen) {
  Start-Process "http://localhost:$Port/"
}

$mimes = @{
  '.html' = 'text/html; charset=utf-8'
  '.js'   = 'application/javascript; charset=utf-8'
  '.mjs'  = 'application/javascript; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.txt'  = 'text/plain; charset=utf-8'
  '.map'  = 'application/json; charset=utf-8'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.jpeg' = 'image/jpeg'
  '.gif'  = 'image/gif'
  '.svg'  = 'image/svg+xml'
  '.ico'  = 'image/x-icon'
  '.woff' = 'font/woff'
  '.woff2'= 'font/woff2'
}

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $urlPath = [System.Uri]::UnescapeDataString($ctx.Request.Url.LocalPath)
    if ($urlPath -eq '/') { $urlPath = '/index.html' }
    $filePath = Join-Path $root ($urlPath.TrimStart('/').Replace('/', '\'))

    if ((Test-Path $filePath -PathType Leaf) -and ($filePath.StartsWith($root))) {
      $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
      $mime = 'application/octet-stream'
      if ($mimes.ContainsKey($ext)) { $mime = $mimes[$ext] }
      $bytes = [System.IO.File]::ReadAllBytes($filePath)
      $ctx.Response.ContentType = $mime
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $ctx.Response.StatusCode = 404
    }
    $ctx.Response.OutputStream.Close()
  } catch {
    # ignore per-request errors, keep serving
  }
}
