param(
  [int]$Port = 8765,
  [string]$Root = $PSScriptRoot
)

$listener = New-Object System.Net.HttpListener
$prefix = "http://127.0.0.1:$Port/"
$listener.Prefixes.Add($prefix)
$listener.Start()

Write-Host "CyberMath Tube running at $prefix" -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop." -ForegroundColor DarkGray
Start-Process $prefix

try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $reqPath = $ctx.Request.Url.AbsolutePath.TrimStart('/')
    if ([string]::IsNullOrWhiteSpace($reqPath)) { $reqPath = "index.html" }

    $safePath = [System.IO.Path]::GetFullPath((Join-Path $Root $reqPath))
    $rootFull = [System.IO.Path]::GetFullPath($Root)

    if (-not $safePath.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path $safePath -PathType Leaf)) {
      $ctx.Response.StatusCode = 404
      $bytes = [System.Text.Encoding]::UTF8.GetBytes("Not found")
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
      $ctx.Response.Close()
      continue
    }

    $ext = [System.IO.Path]::GetExtension($safePath).ToLowerInvariant()
    switch ($ext) {
      ".html" { $ctx.Response.ContentType = "text/html; charset=utf-8" }
      ".js"   { $ctx.Response.ContentType = "application/javascript; charset=utf-8" }
      ".css"  { $ctx.Response.ContentType = "text/css; charset=utf-8" }
      ".svg"  { $ctx.Response.ContentType = "image/svg+xml" }
      ".json" { $ctx.Response.ContentType = "application/json; charset=utf-8" }
      default { $ctx.Response.ContentType = "application/octet-stream" }
    }

    $bytes = [System.IO.File]::ReadAllBytes($safePath)
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $ctx.Response.Close()
  }
} finally {
  $listener.Stop()
  $listener.Close()
}
