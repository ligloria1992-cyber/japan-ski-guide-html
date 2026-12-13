$ErrorActionPreference = "Continue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$DataDir = Join-Path $Root "data"
$OutPath = Join-Path $DataDir "enriched-links.json"

$directory = Get-Content -Raw -Encoding UTF8 "$DataDir\directory.json" | ConvertFrom-Json
$headers = @{ "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" }

function Leaf-Slug($url) { if (-not $url) { return "" }; return (([string]$url).TrimEnd('/') -split '/')[-1] }

function Resolve-Url($baseUri, $href) {
  if (-not $href) { return $null }
  $h = $href.Trim()
  if ($h -match "^(#|mailto:|tel:|javascript:)") { return $null }
  try {
    $u = [System.Uri]::new($baseUri, $h)
    if ($u.Scheme -notin @("http","https")) { return $null }
    return $u.AbsoluteUri
  } catch { return $null }
}

function Test-Url200($url) {
  if (-not $url) { return $false }
  try {
    $req = [System.Net.HttpWebRequest]::Create($url)
    $req.Method = "HEAD"
    $req.Timeout = 5000
    $req.UserAgent = $headers["User-Agent"]
    $req.AllowAutoRedirect = $true
    $resp = $req.GetResponse()
    $code = [int]$resp.StatusCode
    $resp.Close()
    return ($code -ge 200 -and $code -lt 400)
  } catch {
    try {
      $req2 = [System.Net.HttpWebRequest]::Create($url)
      $req2.Method = "GET"
      $req2.Timeout = 5000
      $req2.UserAgent = $headers["User-Agent"]
      $req2.AllowAutoRedirect = $true
      $resp2 = $req2.GetResponse()
      $code2 = [int]$resp2.StatusCode
      $resp2.Close()
      return ($code2 -ge 200 -and $code2 -lt 400)
    } catch { return $false }
  }
}

$targets = @($directory | Where-Object { ($_.official_website -and $_.official_website.Trim() -ne "" -and ($_.official_website_note -notmatch "wikidata")) })
Write-Output "ENRICH_TARGETS=$($targets.Count)"

$enriched = @{}
$cnt = 0; $foundAccess = 0; $foundLodging = 0; $foundTicket = 0; $foundStatus = 0

foreach ($d in $targets) {
  $cnt++
  $k = if ($d.snowjapan_key) { $d.snowjapan_key } else { Leaf-Slug $d.snowjapan_url }
  $site = $d.official_website.Trim()
  try {
    $baseUri = [System.Uri]::new($site)
    $resp = Invoke-WebRequest -Uri $site -Headers $headers -TimeoutSec 7 -MaximumRedirection 3 -UseBasicParsing
    $html = [string]$resp.Content
    if (-not $html -or $html.Length -lt 200) { continue }

    # Extract all <a href="...">text</a>
    $matches = [regex]::Matches($html, '<a\s+[^>]*href\s*=\s*["'']([^"'']+)["''][^>]*>(.*?)</a>', 'IgnoreCase,Singleline')
    $candTicket = $null; $candAccess = $null; $candLodging = $null; $candStatus = $null

    foreach ($m in $matches) {
      $href = $m.Groups[1].Value
      $txt = ([regex]::Replace($m.Groups[2].Value, "<[^>]+>", "")).Trim()
      $abs = Resolve-Url $baseUri $href
      if (-not $abs) { continue }
      # Keep same domain or subdomain
      try {
        $absUri = [System.Uri]::new($abs)
        $baseHost = ($baseUri.Host -replace "^www\.", "")
        if ($absUri.Host -notlike "*$baseHost") { continue }
      } catch { continue }

      $combo = "$href $txt"
      if (-not $candAccess -and ($combo -match "(?i)(/access|アクセス|交通案内|交通アクセス|行き方|getting-here)")) {
        $candAccess = $abs
      }
      if (-not $candLodging -and ($combo -match "(?i)(/stay|/hotel|/lodg|/accommodat|宿泊|ホテル|宿案内)")) {
        $candLodging = $abs
      }
      if (-not $candTicket -and (-not $d.official_ticket_url -or $d.official_ticket_url.Trim() -eq "") -and ($combo -match "(?i)(/ticket|/price|/lift|/fee|料金|リフト券|チケット)")) {
        $candTicket = $abs
      }
      if (-not $candStatus -and (-not $d.official_status_url -or $d.official_status_url.Trim() -eq "") -and ($combo -match "(?i)(/condition|/status|/gelande|/live|運行状況|滑走|積雪|営業状況|ゲレンデ状況)")) {
        $candStatus = $abs
      }
    }

    $rec = @{}
    if ($candAccess -and (Test-Url200 $candAccess)) { $rec["access_url"] = $candAccess; $foundAccess++ }
    if ($candLodging -and (Test-Url200 $candLodging)) { $rec["lodging_url"] = $candLodging; $foundLodging++ }
    if ($candTicket -and (Test-Url200 $candTicket)) { $rec["ticket_url"] = $candTicket; $foundTicket++ }
    if ($candStatus -and (Test-Url200 $candStatus)) { $rec["status_url"] = $candStatus; $foundStatus++ }

    if ($rec.Count -gt 0) {
      $rec["retrieved_at_hkt"] = "2026-12-07 (Hong Kong Time, UTC+8)"
      $enriched[$k] = $rec
    }
  } catch {}
  if ($cnt % 25 -eq 0) {
    Write-Output "PROGRESS $cnt/$($targets.Count) | access=$foundAccess lodging=$foundLodging ticket=$foundTicket status=$foundStatus"
  }
}

$outObj = [PSCustomObject]@{
  retrieved_at_hkt = "2026-12-07 (Hong Kong Time, UTC+8)"
  stats = @{ scanned = $targets.Count; access = $foundAccess; lodging = $foundLodging; ticket = $foundTicket; status = $foundStatus }
  items = $enriched
}
[System.IO.File]::WriteAllText($OutPath, ($outObj | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))
Write-Output "ENRICH_DONE: scanned=$($targets.Count) access=$foundAccess lodging=$foundLodging ticket=$foundTicket status=$foundStatus"
