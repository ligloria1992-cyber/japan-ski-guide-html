$ErrorActionPreference = "Stop"
$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$fails = @()
function Assert($cond, $msg) {
  if ($cond) { Write-Output "[PASS] $msg" }
  else { Write-Output "[FAIL] $msg"; $script:fails += $msg }
}

$allHtml = Get-ChildItem -Path $Root -Recurse -Filter "*.html" | Where-Object { $_.Name -notmatch '^google[a-f0-9]+\.html$' }
Assert ($allHtml.Count -eq 392) "Total static bilingual HTML pages (177 curated photo resorts x2 + core/region/level pages): $($allHtml.Count)"
Assert (($allHtml | Select-String -Pattern "_next/|react-dom|__NEXT_DATA__").Count -eq 0) "Zero React/Next.js references"

# 1. Zero Japanese kana across ALL main ZH & EN pages
$keyPages = @(
  "index.html","en\index.html","resorts\index.html","en\resorts\index.html",
  "levels\beginner\index.html","en\levels\beginner\index.html",
  "levels\intermediate\index.html","en\levels\intermediate\index.html",
  "levels\advanced\index.html","en\levels\advanced\index.html",
  "snow\index.html","en\snow\index.html","passes\index.html","en\passes\index.html",
  "resorts\furano\index.html","en\resorts\furano\index.html",
  "resorts\happo-one\index.html","en\resorts\happo-one\index.html"
)
foreach ($rel in $keyPages) {
  $c = Get-Content -Raw -Encoding UTF8 "$Root\$rel"
  # Strip <title> / href / data-search attributes that might hold URLs, check visible text
  $visible = [regex]::Replace($c, '<script[^>]*>.*?</script>', '', 'Singleline')
  $visible = [regex]::Replace($visible, '<[^>]+>', ' ')
  $kana = [regex]::Matches($visible, '[\u3040-\u309F\u30A0-\u30FF]{2,}')
  Assert ($kana.Count -eq 0) "Zero Japanese kana in visible text of $rel (found: $($kana.Count))"
  if ($kana.Count -gt 0) {
    Write-Output "   KANA SAMPLES ($rel): $((($kana | Select-Object -First 8 | ForEach-Object {$_.Value}) -join ', '))"
  }
}

# 2. Photos present on Beginner, Intermediate, AND Advanced pages (both ZH & EN)
foreach ($lvl in @("levels\beginner\index.html","en\levels\beginner\index.html","levels\intermediate\index.html","en\levels\intermediate\index.html","levels\advanced\index.html","en\levels\advanced\index.html")) {
  $c = Get-Content -Raw -Encoding UTF8 "$Root\$lvl"
  $imgs = ([regex]::Matches($c, 'class="level-card__media"')).Count
  Assert ($imgs -ge 5) "$lvl displays real resort photos on cards ($imgs photo cards)"
}

# 3. /snow/ & /en/snow/ have 120+ live Open-Meteo snow cards + region filter + sort by depth/7-day snowfall
foreach ($sp in @("snow\index.html","en\snow\index.html")) {
  $c = Get-Content -Raw -Encoding UTF8 "$Root\$sp"
  $cards = ([regex]::Matches($c, 'data-snow-lat=')).Count
  Assert ($cards -ge 120 -and $c -match 'id="snow-sort"' -and $c -match 'id="snow-region"' -and $c -match 'data-snow-week') "$sp has $cards live Open-Meteo snowfall cards + region filter + depth/7-day sort"
}

# 4. V2 UX, Finder, Live Cam & Skier Snow Report Board checks
$homeZh = Get-Content -Raw -Encoding UTF8 "$Root\index.html"
$homeEn = Get-Content -Raw -Encoding UTF8 "$Root\en\index.html"
$resZh = Get-Content -Raw -Encoding UTF8 "$Root\resorts\index.html"
$resEn = Get-Content -Raw -Encoding UTF8 "$Root\en\resorts\index.html"
$snowZh = Get-Content -Raw -Encoding UTF8 "$Root\snow\index.html"
$snowEn = Get-Content -Raw -Encoding UTF8 "$Root\en\snow\index.html"
$furZh = Get-Content -Raw -Encoding UTF8 "$Root\resorts\furano\index.html"
$js = Get-Content -Raw -Encoding UTF8 "$Root\assets\app.js"

# 4a. Top Nav includes Beginner & Intermediate right after Japan Ski Resorts
$navZh = ([regex]::Match($homeZh, '<nav class="site-nav"[^>]*>.*?</nav>', 'Singleline')).Value
$navEn = ([regex]::Match($homeEn, '<nav class="site-nav"[^>]*>.*?</nav>', 'Singleline')).Value
Assert ($navZh -match '/resorts/' -and $navZh -match '/levels/beginner/' -and $navZh -match '/levels/intermediate/' -and $navZh -match '/snow/' -and $navZh -match '/passes/' -and $navZh -match '/regions/') "Top nav on ZH includes Resorts, Beginner, Intermediate, Snow, Passes, Regions"
Assert ($navEn -match '/en/resorts/' -and $navEn -match '/en/levels/beginner/' -and $navEn -match '/en/levels/intermediate/' -and $navEn -match '/en/snow/' -and $navEn -match '/en/passes/' -and $navEn -match '/en/regions/') "Top nav on EN includes Resorts, Beginner, Intermediate, Snow, Passes, Regions"

# 4b. Homepage 3-field Hero Finder
Assert ($homeZh -match 'class="hero-finder"' -and $homeZh -match 'name="region"' -and $homeZh -match 'name="level"' -and $homeZh -match 'name="q"') "Homepage ZH has 3-field Hero Finder (region + level + keyword)"
Assert ($homeEn -match 'class="hero-finder"' -and $homeEn -match 'name="region"' -and $homeEn -match 'name="level"' -and $homeEn -match 'name="q"') "Homepage EN has 3-field Hero Finder (region + level + keyword)"

# 4c. /resorts/ V4 UX: instant filter (no Apply button), specific run names on cards, no photo credit on cards, single Details CTA
Assert ($resZh -match 'id="filter-form"' -and $resZh -notmatch 'id="filter-apply"' -and $resZh -match 'id="filter-reset"' -and $resZh -match 'id="filter-empty"' -and $resZh -match 'value="cam"') "/resorts/ uses instant filtering (no Apply button), Reset, empty state, and Live Cam filter"
Assert ($resEn -match 'id="filter-form"' -and $resEn -notmatch 'id="filter-apply"' -and $resEn -match 'id="filter-reset"' -and $resEn -match 'id="filter-empty"' -and $resEn -match 'value="cam"') "/en/resorts/ uses instant filtering (no Apply button), Reset, empty state, and Live Cam filter"
Assert ($resZh -notmatch 'class="resort-card__credit"' -and $resEn -notmatch 'class="resort-card__credit"') "Cards on /resorts/ and /en/resorts/ omit photo-credit bars"
Assert ($resZh -match 'class="resort-card__runs"' -and $resZh -match 'class="resort-card__cta"' -and $resZh -notmatch 'class="resort-card__links"') "/resorts/ cards display specific beginner/intermediate run names and single Details CTA"
Assert ($resEn -match 'class="resort-card__runs"' -and $resEn -match 'class="resort-card__cta"' -and $resEn -notmatch 'class="resort-card__links"') "/en/resorts/ cards display specific beginner/intermediate run names and single Details CTA"
$camCards = ([regex]::Matches($resZh, 'data-cam="1"')).Count
Assert ($camCards -ge 10) "/resorts/ has $camCards resorts with verified official Live Cam badges"

# 4e. V4 Resort Detail & /levels/ copy quality + section order
$nisZh = Get-Content -Raw -Encoding UTF8 "$Root\resorts\niseko-grand-hirafu\index.html"
$begZh = Get-Content -Raw -Encoding UTF8 "$Root\levels\beginner\index.html"
$intZh = Get-Content -Raw -Encoding UTF8 "$Root\levels\intermediate\index.html"
foreach ($pair in @(@("furano",$furZh), @("niseko-grand-hirafu",$nisZh))) {
  $pName = $pair[0]; $pHtml = $pair[1]
  $iSlopes = $pHtml.IndexOf('id="slopes"')
  $iSnow = $pHtml.IndexOf('id="snow-check"')
  $iLodge = $pHtml.IndexOf('id="lodging"')
  $iRep = $pHtml.IndexOf('data-report-board')
  Assert ($iSlopes -gt 0 -and $iSlopes -lt $iSnow) "$pName detail page puts Suitable Slopes (#slopes) BEFORE #snow-check"
  Assert ($iRep -gt $iLodge -and $pHtml -match '(?s)<details class="details-box">.*?data-report-board') "$pName detail page puts collapsed local Snow Report Board AFTER #lodging"
}
foreach ($pair in @(@("levels/beginner",$begZh), @("levels/intermediate",$intZh), @("resorts/furano",$furZh), @("resorts/niseko-grand-hirafu",$nisZh))) {
  $pName = $pair[0]; $pHtml = $pair[1]
  $badCopy = ($pHtml -match '須如實寫出|不要當成|不要當中級建議|官方 maps 頁|本輪未抽出|不編造|、、|將、')
  Assert (-not $badCopy) "$pName has zero editorial instructions, source-check phrasing, or broken run-name gaps"
}

# 4f. V6 Curated 177 Photo Resorts Coverage (301 photoless local hills pruned)
$cardRunBoxes = ([regex]::Matches($resZh, 'class="resort-card__runs"')).Count
Assert ($cardRunBoxes -eq 177) "/resorts/ displays beginner & intermediate slope rows on ALL 177 photo cards (found: $cardRunBoxes)"
Assert ($resZh -notmatch '更多日本地方雪場名單' -and $resEn -notmatch 'More Local Japan Ski Areas') "/resorts/ and /en/resorts/ removed the 301 photoless local hills block"
Assert ($resZh -notmatch '初級滑道佔 40%|中級滑道佔 40%|共 14 條中級滑道|共 8 條中級滑道|中級滑道佔 50%') "/resorts/ cards no longer fall back to ratio-only or count-only text for named resorts"

$allDetailDirs = Get-ChildItem -Path "$Root\resorts" -Directory
$withSlopes = 0
foreach ($d in $allDetailDirs) {
  $fp = Join-Path $d.FullName "index.html"
  if (Test-Path $fp) {
    $hc = Get-Content -Raw -Encoding UTF8 $fp
    if ($hc -match 'id="slopes"' -and $hc.IndexOf('id="slopes"') -lt $hc.IndexOf('id="snow-check"')) { $withSlopes++ }
  }
}
Assert ($allDetailDirs.Count -eq 177 -and $withSlopes -eq 177) "Exactly 177 curated photo resort detail pages exist and ALL 177 have #slopes at the top ($withSlopes / $($allDetailDirs.Count))"

# Check all 13 specifically named resorts have real named beginner & intermediate runs
$namedCheck = @(
  @("zao-onsen","Uwanodai Slope","Juhyogen Course"),
  @("naeba","Takenokodaira Trail","Women&#39;s Riesen Slalom Trail"),
  @("sapporo-kokusai","Forest Trail","Woody Trail"),
  @("niseko-hanazono-resort","Juicy Fruit","Crystal Garden"),
  @("hakuba-sanosaka","First Ride Zone","Lake Down Course"),
  @("hakuba-goryu","Toomi Slope","Grand Prix Course"),
  @("tomamu","Silver Bell","Highway Coaster"),
  @("kiroro","Family Course","Asari Dynamic"),
  @("hakuba-iwatake","South Slope","View C"),
  @("tsugaike","Hannoki Slope","Shirakaba Slope"),
  @("amihari-onsen","Futago Forest Course","Futago Course"),
  @("iwate-kogen-snow-park","W2 Course","W1 Course"),
  @("shizukuishi","Family Slopes","Downhill Trail")
)
foreach ($nc in $namedCheck) {
  $slug = $nc[0]; $r1 = $nc[1]; $r2 = $nc[2]
  $p = "$Root\resorts\$slug\index.html"
  $hc = if (Test-Path $p) { Get-Content -Raw -Encoding UTF8 $p } else { "" }
  Assert ($hc -match ([regex]::Escape($r1)) -and $hc -match ([regex]::Escape($r2))) "Resort $slug displays verified official runs ($r1 / $r2)"
}

# Check Hakuba Goryu intermediate card does NOT repeat beginner Toomi/Iimori sentence
$goryuHtml = Get-Content -Raw -Encoding UTF8 "$Root\resorts\hakuba-goryu\index.html"
$goryuIntCard = ([regex]::Match($goryuHtml, '<span class="eyebrow">中級雪道</span>.*?</article>', 'Singleline')).Value
Assert ($goryuIntCard -notmatch '遠見（Toomi）' -and $goryuIntCard -match 'Grand Prix Course') "Hakuba Goryu intermediate section shows intermediate runs and does NOT repeat beginner Toomi/Iimori sentence"

# Check /levels/beginner/ and /levels/intermediate/ expanded beyond 20 resorts
$begCount = ([regex]::Matches($begZh, 'class="level-card level-card--with-photo"')).Count
$intCount = ([regex]::Matches($intZh, 'class="level-card level-card--with-photo"')).Count
Assert ($begCount -ge 40 -and $intCount -ge 40) "/levels/beginner/ ($begCount resorts) and /levels/intermediate/ ($intCount resorts) expanded with all official named-run resorts"

# 4d. Snow Report Board + V3 /snow/ UX checks
Assert ($snowZh -match 'data-report-board' -and $snowZh -match 'Live Cam') "/snow/ has Skier Snow Report Board and Live Cam"
Assert ($snowEn -match 'data-report-board' -and $snowEn -match 'Live Cam') "/en/snow/ has Skier Snow Report Board and Live Cam"
Assert ($snowZh -match 'class="nowrap">Live Cam' -and $snowEn -match 'class="nowrap">Live Cam') "/snow/ and /en/snow/ wrap Live Cam in .nowrap"
$idxGridZh = $snowZh.IndexOf('id="snow-grid"')
$idxBoardZh = $snowZh.IndexOf('data-report-board')
Assert ($idxGridZh -gt 0 -and $idxBoardZh -gt $idxGridZh) "#snow-grid appears BEFORE data-report-board in /snow/index.html"
Assert ($snowZh -match '(?s)<details class="details-box">.*?data-report-board' -and $snowEn -match '(?s)<details class="details-box">.*?data-report-board') "data-report-board is collapsed inside <details class=`"details-box`"> on /snow/ and /en/snow/"
Assert ($snowZh -match '只會儲存在你自己這部瀏覽器' -and $snowEn -match 'saved only in your own browser') "Local-only browser storage disclaimer present on /snow/ and /en/snow/"
Assert ($snowZh -notmatch '北海道 · 北海道' -and $snowEn -notmatch 'Hokkaido · Hokkaido') "Zero occurrences of duplicated Hokkaido · Hokkaido in /snow/ and /en/snow/"
Assert ($snowZh -match 'id="snow-level"' -and $snowEn -match 'id="snow-level"') "#snow-level filter exists on /snow/ and /en/snow/"
Assert ($snowZh -match '載入中' -and $snowZh -notmatch '>—<' -and $snowEn -match 'Loading\.\.\.' -and $snowEn -notmatch '>—<') "Snow cards show 載入中 / Loading... placeholder instead of >—<"
Assert ($snowZh -match '#maps' -and $snowZh -match '#access' -and $snowZh -match '#lodging' -and $snowEn -match '#maps' -and $snowEn -match '#access' -and $snowEn -match '#lodging') "Snow cards include direct #maps, #access, #lodging links"
Assert ($furZh -match 'class="breadcrumb"' -and $furZh -match 'data-report-board') "Resort detail page has breadcrumb and per-resort Skier Snow Report Board"
Assert ($js -match 'SnowReportStore' -and $js -match 'filter-apply|filter-form' -and $js -match 'forecast_days=7') "app.js has SnowReportStore, filter-form handler, and 7-day Open-Meteo loader"

# 5. Zero banned words
foreach ($b in @("已核實","待確認","478 雪場","478 Resorts")) {
  $cnt = ($allHtml | Select-String -Pattern ([regex]::Escape($b)) -CaseSensitive:$false).Count
  Assert ($cnt -eq 0) "Zero occurrences of '$b' across all 392 pages ($cnt)"
}

# 6. JSON-LD Structure Check (Informational ItemList + Organization + WebSite; FAQPage ONLY on / and /en/; ZERO Product/Offer)
foreach ($jp in @("index.html","en\index.html")) {
  $hc = Get-Content -Raw -Encoding UTF8 "$Root\$jp"
  $m = [regex]::Match($hc, '<script type="application/ld\+json">(.*?)</script>', 'Singleline')
  $okJson = $false; $hasNoProduct = $false; $hasOrgAndFaq = $false
  if ($m.Success) {
    try {
      $obj = $m.Groups[1].Value | ConvertFrom-Json
      $types = @($obj.'@graph' | ForEach-Object { $_.'@type' })
      $okJson = $true
      $hasNoProduct = ($types -notcontains 'Product')
      $hasOrgAndFaq = ($types -contains 'Organization' -and $types -contains 'WebSite' -and $types -contains 'ItemList' -and $types -contains 'FAQPage')
    } catch {}
  }
  Assert ($okJson -and $hasNoProduct -and $hasOrgAndFaq) "Valid informational JSON-LD (incl. FAQPage, no Product/Offer) on $jp"
}
foreach ($jp in @("passes\index.html","en\passes\index.html")) {
  $hc = Get-Content -Raw -Encoding UTF8 "$Root\$jp"
  $m = [regex]::Match($hc, '<script type="application/ld\+json">(.*?)</script>', 'Singleline')
  $okJson = $false; $hasNoProduct = $false; $hasOrgNoFaq = $false
  if ($m.Success) {
    try {
      $obj = $m.Groups[1].Value | ConvertFrom-Json
      $types = @($obj.'@graph' | ForEach-Object { $_.'@type' })
      $okJson = $true
      $hasNoProduct = ($types -notcontains 'Product')
      $hasOrgNoFaq = ($types -contains 'Organization' -and $types -contains 'WebSite' -and $types -contains 'ItemList' -and ($types -notcontains 'FAQPage'))
    } catch {}
  }
  Assert ($okJson -and $hasNoProduct -and $hasOrgNoFaq) "Valid informational JSON-LD (no FAQPage/Product/Offer) on $jp"
}

# 7. SEO & GEO Audit Checks (354 detail pages, meta desc, SkiResort + BreadcrumbList, og:image, hreflang x-default, CSS, sitemap, llms.txt)
$detailFiles = @(Get-ChildItem -Path "$Root\resorts" -Directory | ForEach-Object { Join-Path $_.FullName "index.html" }) + @(Get-ChildItem -Path "$Root\en\resorts" -Directory | ForEach-Object { Join-Path $_.FullName "index.html" })
$seoOkCount = 0
foreach ($df in $detailFiles) {
  if (-not (Test-Path $df)) { continue }
  $hc = Get-Content -Raw -Encoding UTF8 $df
  $dm = [regex]::Match($hc, '<meta name="description" content="([^"]*)"')
  $descLen = if ($dm.Success) { $dm.Groups[1].Value.Length } else { 0 }
  $hasSchema = ($hc -match '"@type":"SkiResort"') -and ($hc -match '"@type":"BreadcrumbList"')
  $hasOg = ($hc -match '<meta property="og:image" content="https://')
  $hasXDef = ($hc -match '<link rel="alternate" hreflang="x-default"')
  if ($descLen -ge 40 -and $hasSchema -and $hasOg -and $hasXDef) { $seoOkCount++ }
}
Assert ($detailFiles.Count -eq 354 -and $seoOkCount -eq 354) "All 354 resort detail pages have meta description >= 40 chars, SkiResort + BreadcrumbList JSON-LD, og:image, and hreflang x-default ($seoOkCount / $($detailFiles.Count))"

$begAll = Get-Content -Raw -Encoding UTF8 "$Root\levels\beginner\index.html"
$intAll = Get-Content -Raw -Encoding UTF8 "$Root\levels\intermediate\index.html"
Assert (($begAll -notmatch '滑走不可') -and ($intAll -notmatch '滑走不可')) "Zero '滑走不可' noise in levels/beginner and levels/intermediate"

$cssContent = Get-Content -Raw -Encoding UTF8 "$Root\assets\styles.css"
Assert (($cssContent -notmatch '@import') -and ($cssContent -notmatch 'background-attachment:\s*fixed')) "styles.css has NO render-blocking @import and NO background-attachment: fixed"

$sitemapContent = Get-Content -Raw -Encoding UTF8 "$Root\sitemap.xml"
$sitemapLocs = ([regex]::Matches($sitemapContent, '<loc>')).Count
Assert ($sitemapLocs -eq 392 -and ($sitemapContent -notmatch 'llms\.txt') -and ($sitemapContent -notmatch 'llms-full\.txt')) "sitemap.xml contains exactly 392 HTML URLs and zero llms.txt entries ($sitemapLocs)"

$llmsContent = Get-Content -Raw -Encoding UTF8 "$Root\llms.txt"
$actualSnowCount = ([regex]::Matches($snowZh, 'data-snow-lat=')).Count
Assert ($llmsContent -match ([regex]::Escape("$actualSnowCount"))) "llms.txt uses dynamic snow resort count ($actualSnowCount)"

if ($fails.Count -gt 0) { Write-Output "UX_I18N_AUDIT_FAILED: $($fails.Count)"; exit 1 }
Write-Output "UX_I18N_AUDIT_ALL_PASSED!"
