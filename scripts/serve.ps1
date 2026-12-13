$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$Port = 3000
$Listener = [System.Net.HttpListener]::new()
$Listener.Prefixes.Add("http://localhost:$Port/")
$Listener.Start()
Write-Output "Serving $Root at http://localhost:$Port/ (Press Ctrl+C to stop)"
$Mime = @{ ".html"="text/html; charset=utf-8"; ".css"="text/css; charset=utf-8"; ".js"="application/javascript; charset=utf-8"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".png"="image/png"; ".json"="application/json; charset=utf-8"; ".svg"="image/svg+xml" }
try {
  while ($Listener.IsListening) {
    $ctx = $Listener.GetContext()
    $path = [System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if (-not $path -or $path.EndsWith('/')) { $path = "$path" + "index.html" }
    $file = Join-Path $Root ($path.Replace('/', '\'))
    if (Test-Path $file -PathType Container) { $file = Join-Path $file "index.html" }
    if (Test-Path $file -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
      $ctx.Response.ContentType = if ($Mime.ContainsKey($ext)) { $Mime[$ext] } else { "application/octet-stream" }
      $bytes = [System.IO.File]::ReadAllBytes($file)
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $ctx.Response.StatusCode = 404
      $bytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
    $ctx.Response.Close()
  }
} finally {
  $Listener.Stop()
}
