$ErrorActionPreference = "Continue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$DataDir = Join-Path $Root "data"
$OutPath = Join-Path $DataDir "enriched-links.json"

$directory = Get-Content -Raw -Encoding UTF8 "$DataDir\directory.json" | ConvertFrom-Json
$autoManifest = Get-Content -Raw -Encoding UTF8 "$DataDir\docs\commons-auto-manifest.json" | ConvertFrom-Json
$handManifest = Get-Content -Raw -Encoding UTF8 "$DataDir\docs\manifest.json" | ConvertFrom-Json
$existingEnriched = if (Test-Path $OutPath) { Get-Content -Raw -Encoding UTF8 $OutPath | ConvertFrom-Json } else { $null }

$enriched = @{}
if ($existingEnriched -and $existingEnriched.items) {
  foreach ($prop in $existingEnriched.items.PSObject.Properties) {
    $ht = @{}
    foreach ($sub in $prop.Value.PSObject.Properties) { $ht[$sub.Name] = $sub.Value }
    $enriched[$prop.Name] = $ht
  }
}

$photoKeys = [System.Collections.Generic.HashSet[string]]::new()
foreach ($it in $autoManifest.items) { if ($it.snowjapan_key) { [void]$photoKeys.Add($it.snowjapan_key) } }
foreach ($it in $handManifest.items) { if ($it.slug) { [void]$photoKeys.Add($it.slug) } }
foreach ($s in @("inawashiro","akakura-onsen","karuizawa-prince","tsugaike","nozawa-onsen","zao-onsen","furano","niseko-grand-hirafu","happo-one","gala-yuzawa","rusutsu","appi-kogen","niseko-tokyu-grand-hirafu-ski-area","gala-yuzawa-mountain-field","hakuba-happo-one","tsugaike-mountain-resort")) {
  [void]$photoKeys.Add($s)
}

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
    $req.Method = "HEAD"; $req.Timeout = 4500; $req.UserAgent = $headers["User-Agent"]; $req.AllowAutoRedirect = $true
    $resp = $req.GetResponse(); $code = [int]$resp.StatusCode; $resp.Close()
    return ($code -ge 200 -and $code -lt 400)
  } catch {
    try {
      $req2 = [System.Net.HttpWebRequest]::Create($url)
      $req2.Method = "GET"; $req2.Timeout = 4500; $req2.UserAgent = $headers["User-Agent"]; $req2.AllowAutoRedirect = $true
      $resp2 = $req2.GetResponse(); $code2 = [int]$resp2.StatusCode; $resp2.Close()
      return ($code2 -ge 200 -and $code2 -lt 400)
    } catch { return $false }
  }
}

$targets = @()
foreach ($d in $directory) {
  $k = if ($d.snowjapan_key) { $d.snowjapan_key } else { Leaf-Slug $d.snowjapan_url }
  $site = if ($d.official_website -and $d.official_website.Trim() -ne "" -and ($d.official_website_note -notmatch "wikidata")) { $d.official_website.Trim() }
    elseif ($d.wikidata_website -and $d.wikidata_website.Trim() -ne "") { $d.wikidata_website.Trim() }
    else { "" }
  if (-not $site) { continue }
  # Scan all photo resorts OR any resort already in enriched that lacks livecam_url
  if ($photoKeys.Contains($k) -or $enriched.ContainsKey($k)) {
    $targets += [PSCustomObject]@{ key=$k; site=$site; hasTicket=[bool]($d.official_ticket_url); hasStatus=[bool]($d.official_status_url) }
  }
}

Write-Output "ENRICH_177_TARGETS=$($targets.Count)"
$cnt = 0; $newCam = 0; $newAccess = 0; $newLodge = 0; $newTicket = 0; $newStatus = 0

foreach ($t in $targets) {
  $cnt++
  $k = $t.key
  $rec = if ($enriched.ContainsKey($k)) { $enriched[$k] } else { @{} }
  $needCam = -not $rec.ContainsKey("livecam_url")
  $needAccess = -not $rec.ContainsKey("access_url")
  $needLodge = -not $rec.ContainsKey("lodging_url")
  $needTicket = (-not $t.hasTicket) -and (-not $rec.ContainsKey("ticket_url"))
  $needStatus = (-not $t.hasStatus) -and (-not $rec.ContainsKey("status_url"))
  if (-not ($needCam -or $needAccess -or $needLodge -or $needTicket -or $needStatus)) { continue }

  try {
    $baseUri = [System.Uri]::new($t.site)
    $resp = Invoke-WebRequest -Uri $t.site -Headers $headers -TimeoutSec 6 -MaximumRedirection 3 -UseBasicParsing
    $html = [string]$resp.Content
    if (-not $html -or $html.Length -lt 200) { continue }

    $matches = [regex]::Matches($html, '<a\s+[^>]*href\s*=\s*["'']([^"'']+)["''][^>]*>(.*?)</a>', 'IgnoreCase,Singleline')
    $cCam = $null; $cAcc = $null; $cLod = $null; $cTic = $null; $cSta = $null
    $baseHost = ($baseUri.Host -replace "^www\.", "")

    foreach ($m in $matches) {
      $href = $m.Groups[1].Value
      $txt = ([regex]::Replace($m.Groups[2].Value, "<[^>]+>", "")).Trim()
      $abs = Resolve-Url $baseUri $href
      if (-not $abs) { continue }
      $combo = "$href $txt"

      if ($needCam -and -not $cCam -and ($combo -match "(?i)(livecam|live-cam|live_cam|webcam|livecamera|ライブカメラ|ライブ映像|定点カメラ|live.*cam)")) {
        $cCam = $abs
      }

      # Same domain for access/lodging/ticket/status
      try { $absHost = ([System.Uri]::new($abs)).Host } catch { continue }
      if ($absHost -notlike "*$baseHost") { continue }

      if ($needAccess -and -not $cAcc -and ($combo -match "(?i)(/access|アクセス|交通案内|交通アクセス|行き方)")) { $cAcc = $abs }
      if ($needLodge -and -not $cLod -and ($combo -match "(?i)(/stay|/hotel|/lodg|/accommodat|宿泊|ホテル)")) { $cLod = $abs }
      if ($needTicket -and -not $cTic -and ($combo -match "(?i)(/ticket|/price|/lift|/fee|料金|リフト券|チケット)")) { $cTic = $abs }
      if ($needStatus -and -not $cSta -and ($combo -match "(?i)(/condition|/status|/gelande|運行状況|滑走|積雪|営業状況|ゲレンデ状況)")) { $cSta = $abs }
    }

    $changed = $false
    if ($cCam -and (Test-Url200 $cCam)) { $rec["livecam_url"] = $cCam; $newCam++; $changed = $true }
    if ($cAcc -and (Test-Url200 $cAcc)) { $rec["access_url"] = $cAcc; $newAccess++; $changed = $true }
    if ($cLod -and (Test-Url200 $cLod)) { $rec["lodging_url"] = $cLod; $newLodge++; $changed = $true }
    if ($cTic -and (Test-Url200 $cTic)) { $rec["ticket_url"] = $cTic; $newTicket++; $changed = $true }
    if ($cSta -and (Test-Url200 $cSta)) { $rec["status_url"] = $cSta; $newStatus++; $changed = $true }
    if ($changed) {
      $rec["retrieved_at_hkt"] = "2026-12-08 (Hong Kong Time, UTC+8)"
      $enriched[$k] = $rec
    }
  } catch {}

  if ($cnt % 30 -eq 0) {
    Write-Output "PROGRESS $cnt/$($targets.Count) | +cam=$newCam +access=$newAccess +lodging=$newLodge +ticket=$newTicket +status=$newStatus"
  }
}

$totCam = ($enriched.Values | Where-Object { $_.ContainsKey("livecam_url") }).Count
$totAcc = ($enriched.Values | Where-Object { $_.ContainsKey("access_url") }).Count
$totLod = ($enriched.Values | Where-Object { $_.ContainsKey("lodging_url") }).Count
$totTic = ($enriched.Values | Where-Object { $_.ContainsKey("ticket_url") }).Count
$totSta = ($enriched.Values | Where-Object { $_.ContainsKey("status_url") }).Count

$outObj = [PSCustomObject]@{
  retrieved_at_hkt = "2026-12-08 (Hong Kong Time, UTC+8)"
  stats = @{ scanned = $targets.Count; livecam = $totCam; access = $totAcc; lodging = $totLod; ticket = $totTic; status = $totSta }
  items = $enriched
}
[System.IO.File]::WriteAllText($OutPath, ($outObj | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))
Write-Output "ENRICH_177_DONE: total_livecam=$totCam total_access=$totAcc total_lodging=$totLod total_ticket=$totTic total_status=$totSta"
