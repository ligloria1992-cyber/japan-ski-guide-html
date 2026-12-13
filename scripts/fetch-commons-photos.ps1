$ErrorActionPreference = "Continue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$DataDir = Join-Path $Root "data"
$ImgDir = Join-Path $Root "images\resorts"
$OutManifest = Join-Path $DataDir "docs\commons-auto-manifest.json"

$headers = @{ "User-Agent" = "YukimichiJapanSkiGuide/1.0 (https://localhost:3000; static educational ski atlas)" }

$directory = Get-Content -Raw -Encoding UTF8 "$DataDir\directory.json" | ConvertFrom-Json
$existingManifest = Get-Content -Raw -Encoding UTF8 "$DataDir\docs\manifest.json" | ConvertFrom-Json
$legacyResorts = Get-Content -Raw -Encoding UTF8 "$DataDir\resorts-legacy.json" | ConvertFrom-Json

# Existing 37 slugs that already have hand-verified photos (never overwrite)
$existingSlugs = [System.Collections.Generic.HashSet[string]]::new()
foreach ($s in @("inawashiro","akakura-onsen","karuizawa-prince","tsugaike","nozawa-onsen","zao-onsen","furano","niseko-grand-hirafu","happo-one","gala-yuzawa","rusutsu","appi-kogen")) {
  [void]$existingSlugs.Add($s)
}
foreach ($it in $existingManifest.items) { [void]$existingSlugs.Add($it.slug) }

# Also map legacy slugs to snowjapan_keys so we use the exact resort page slug
function Leaf-Slug($url) { if (-not $url) { return "" }; return (([string]$url).TrimEnd('/') -split '/')[-1] }
function Norm-Name($v) {
  if (-not $v) { return "" }
  $s = ([string]$v).ToLowerInvariant().Normalize([System.Text.NormalizationForm]::FormKC)
  $s = [regex]::Replace($s, "ski|resorts?|areas?|mountainfield|mountainresort", "")
  $s = [regex]::Replace($s, "スキー場|スキー|スノーリゾート|マウンテンリゾート", "")
  return [regex]::Replace($s, "[^\p{L}\p{N}]", "")
}

$legacyByJa = @{}; $legacyByEn = @{}; $legacyByNorm = @{}
foreach ($leg in $legacyResorts) {
  if ($leg.ja) { $legacyByJa[$leg.ja] = $leg.slug }
  if ($leg.en) { $legacyByEn[$leg.en.ToLowerInvariant()] = $leg.slug }
  $n = Norm-Name $leg.ja; if ($n) { $legacyByNorm[$n] = $leg.slug }
}

function Get-AllowedLicense($licShort) {
  if (-not $licShort) { return $null }
  $l = [string]$licShort
  if ($l -match "CC BY-SA 4\.0") { return @{ label="CC BY-SA 4.0"; url="https://creativecommons.org/licenses/by-sa/4.0/"; sa=$true } }
  if ($l -match "CC BY-SA 3\.0") { return @{ label="CC BY-SA 3.0"; url="https://creativecommons.org/licenses/by-sa/3.0/"; sa=$true } }
  if ($l -match "CC BY-SA 2\.0") { return @{ label="CC BY-SA 2.0"; url="https://creativecommons.org/licenses/by-sa/2.0/"; sa=$true } }
  if ($l -match "CC BY 4\.0") { return @{ label="CC BY 4.0"; url="https://creativecommons.org/licenses/by/4.0/"; sa=$false } }
  if ($l -match "CC BY 3\.0") { return @{ label="CC BY 3.0"; url="https://creativecommons.org/licenses/by/3.0/"; sa=$false } }
  if ($l -match "CC BY 2\.0") { return @{ label="CC BY 2.0"; url="https://creativecommons.org/licenses/by/2.0/"; sa=$false } }
  if ($l -match "CC0|Public domain|PD-") { return @{ label="Public Domain / CC0"; url="https://commons.wikimedia.org/wiki/Commons:Licensing"; sa=$false } }
  return $null
}

function Strip-Html($s) {
  if (-not $s) { return "" }
  return ([regex]::Replace([string]$s, "<[^>]+>", "")).Trim()
}

function Try-GetCommonsImageFromTitle($fileTitle) {
  if (-not $fileTitle) { return $null }
  if ($fileTitle -notmatch "^File:") { $fileTitle = "File:$fileTitle" }
  if ($fileTitle -notmatch "\.(jpg|jpeg)$") { return $null }
  if ($fileTitle -match "(?i)map|logo|icon|symbol|flag|svg|plan|sign|emblem|banner|bus|station|hotel_room|food|ramen|menu") { return $null }
  $enc = [uri]::EscapeDataString($fileTitle)
  $api = "https://commons.wikimedia.org/w/api.php?action=query&titles=$enc&prop=imageinfo&iiprop=url|extmetadata|size|mime&iiurlwidth=1200&format=json"
  try {
    $res = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 8
    foreach ($p in $res.query.pages.PSObject.Properties) {
      $ii = $p.Value.imageinfo[0]
      if (-not $ii) { continue }
      if ($ii.mime -ne "image/jpeg") { continue }
      if ($ii.width -lt 640) { continue }
      $meta = $ii.extmetadata
      $licShort = $meta.LicenseShortName.value
      $lic = Get-AllowedLicense $licShort
      if (-not $lic) { continue }
      $author = Strip-Html $meta.Artist.value
      if (-not $author) { $author = "Wikimedia Commons contributor" }
      if ($author.Length -gt 80) { $author = $author.Substring(0, 80) }
      $desc = Strip-Html $meta.ImageDescription.value
      if ($desc.Length -gt 160) { $desc = $desc.Substring(0, 160) }
      $dlUrl = if ($ii.thumburl) { $ii.thumburl } else { $ii.url }
      return [PSCustomObject]@{
        title = $p.Value.title
        commons_page = $ii.descriptionurl
        dl_url = $dlUrl
        author = $author
        license = $lic.label
        license_url = $lic.url
        share_alike = $lic.sa
        desc = $desc
      }
    }
  } catch {}
  return $null
}

function Find-ImageForResort($d) {
  # 1. Try Commons category first (highest precision)
  if ($d.commons_category -and $d.commons_category.Trim() -ne "") {
    $cat = $d.commons_category.Trim()
    if ($cat -notmatch "^Category:") { $cat = "Category:$cat" }
    $encCat = [uri]::EscapeDataString($cat)
    $api = "https://commons.wikimedia.org/w/api.php?action=query&list=categorymembers&cmtitle=$encCat&cmtype=file&cmlimit=12&format=json"
    try {
      $res = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 8
      foreach ($cm in $res.query.categorymembers) {
        $info = Try-GetCommonsImageFromTitle $cm.title
        if ($info) { return $info }
      }
    } catch {}
  }

  # 2. Try Wikidata P18 image
  if ($d.wikidata_qid -and $d.wikidata_qid -match "^Q\d+$") {
    $api = "https://www.wikidata.org/w/api.php?action=wbgetclaims&entity=$($d.wikidata_qid)&property=P18&format=json"
    try {
      $res = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 8
      $p18 = $res.claims.P18
      if ($p18 -and $p18.Count -gt 0) {
        $fname = $p18[0].mainsnak.datavalue.value
        $info = Try-GetCommonsImageFromTitle $fname
        if ($info) { return $info }
      }
    } catch {}
  }

  return $null
}

$results = @()
$candidates = @($directory | Where-Object { ($_.commons_category -and $_.commons_category.Trim() -ne "") -or ($_.wikidata_qid -and $_.wikidata_qid -match "^Q\d+$") })
Write-Output "PHOTO_CANDIDATES=$($candidates.Count)"

$idx = 0
foreach ($d in $candidates) {
  $idx++
  $k = if ($d.snowjapan_key) { $d.snowjapan_key } else { Leaf-Slug $d.snowjapan_url }
  $slug = $k
  if ($d.name_ja -and $legacyByJa.ContainsKey($d.name_ja)) { $slug = $legacyByJa[$d.name_ja] }
  elseif ($d.name_en -and $legacyByEn.ContainsKey($d.name_en.ToLowerInvariant())) { $slug = $legacyByEn[$d.name_en.ToLowerInvariant()] }
  if ($existingSlugs.Contains($slug) -or $existingSlugs.Contains($k)) { continue }

  $outFile = "resorts/commons-$slug.jpg"
  $fullOut = Join-Path $Root "images\$outFile"
  $info = Find-ImageForResort $d
  if ($info) {
    try {
      if (-not (Test-Path $fullOut) -or (Get-Item $fullOut).Length -lt 5000) {
        Invoke-WebRequest -Uri $info.dl_url -Headers $headers -OutFile $fullOut -TimeoutSec 12
      }
      if ((Test-Path $fullOut) -and (Get-Item $fullOut).Length -ge 5000) {
        $zhName = if ($d.name_zh_hant -and $d.name_zh_hant.Trim() -ne "") { $d.name_zh_hant } else { $d.name_ja }
        $results += [PSCustomObject]@{
          slug = $slug
          snowjapan_key = $k
          filename = $outFile
          commons_title = $info.title
          commons_page = $info.commons_page
          author = $info.author
          license = $info.license
          license_url = $info.license_url
          share_alike = $info.share_alike
          caption_zh = "$zhName（$($d.prefecture)）實景照片。"
          caption_en = $(if ($info.desc) { $info.desc } else { "$($d.name_en) ski area view." })
          retrieved_at_hkt = "2026-12-07 (Hong Kong Time, UTC+8)"
        }
        Write-Output "[OK $idx/$($candidates.Count)] $slug <= $($info.title) ($($info.license))"
      }
    } catch {
      if (Test-Path $fullOut) { Remove-Item -Force $fullOut -ErrorAction SilentlyContinue }
    }
  }
}

$payload = [PSCustomObject]@{
  retrieved_at_hkt = "2026-12-07 (Hong Kong Time, UTC+8)"
  count = $results.Count
  items = $results
}
[System.IO.File]::WriteAllText($OutManifest, ($payload | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))
Write-Output "FETCH_PHOTOS_DONE: NEW_PHOTOS=$($results.Count)"
