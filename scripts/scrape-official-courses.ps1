$ErrorActionPreference = "Continue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$DataDir = "$Root\data"
$CourseFile = "$DataDir\official-course-names.json"

$dir = Get-Content -Raw -Encoding UTF8 "$DataDir\directory.json" | ConvertFrom-Json
$existingJson = Get-Content -Raw -Encoding UTF8 $CourseFile | ConvertFrom-Json
$courseMap = @{}
foreach ($p in $existingJson.resorts.PSObject.Properties) { $courseMap[$p.Name] = $p.Value }

function Clean-CourseText([string]$raw) {
  if (-not $raw) { return "" }
  $t = [System.Net.WebUtility]::HtmlDecode($raw)
  $t = [regex]::Replace($t, '<[^>]+>', ' ')
  $t = [regex]::Replace($t, '\s+', ' ').Trim()
  # Reject junk / boilerplate / numbers-only / overly long sentences
  if ($t.Length -lt 2 -or $t.Length -gt 48) { return "" }
  if ($t -match '^(初級|中級|上級|初心者|Beginner|Intermediate|Advanced|コース名|ゲレンデ|距離|斜度|平均|最大|滑走|全長|標高|リフト|運行|営業|開放|閉鎖|○|×|△|\-|—|\d+%?|\d+m|\d+°)$') { return "" }
  if ($t -match 'http|www\.|PDF|ダウンロード|クリック|詳しく|お問い合|アクセス|料金|チケット|ホテル|レンタル|スクール') { return "" }
  # Clean katakana course words into readable Traditional Chinese / clean romaji-friendly labels without leaving broken gaps
  $t = $t.Replace("ファミリーコース","家庭滑道").Replace("ファミリーゲレンデ","家庭雪道區").Replace("林間コース","林間滑道").Replace("パノラマコース","全景滑道").Replace("ダイナミックコース","動感滑道").Replace("チャンピオンコース","冠軍滑道").Replace("スラロームコース","迴轉滑道").Replace("ダウンヒルコース","速降滑道").Replace("ビギナーコース","初學者滑道").Replace("ビギナーズコース","初學者滑道").Replace("メインコース","主滑道").Replace("チャレンジコース","挑戰滑道").Replace("パラダイスコース","天堂滑道").Replace("連絡コース","聯絡滑道").Replace("迂回コース","迂迴滑道").Replace("グリーンコース","綠線滑道").Replace("レッドコース","紅線滑道").Replace("ゲレンデ","雪道區").Replace("コース","滑道")
  # If still contains katakana/hiragana, keep only if it's mostly clean or skip noisy JP fragments
  if ([regex]::IsMatch($t, '[\u3040-\u309F\u30A0-\u30FF]')) { return "" }
  return $t.Trim()
}

function Extract-CoursesFromHtml([string]$html) {
  $beg = [System.Collections.Generic.List[string]]::new()
  $int = [System.Collections.Generic.List[string]]::new()
  if (-not $html) { return @{ beg=@(); int=@() } }
  $cleanHtml = [regex]::Replace($html, '<(script|style|nav|footer|header)[^>]*>.*?</\1>', '', 'Singleline,IgnoreCase')

  # Strategy 1: Parse <tr> rows where one cell has level tag and an earlier/adjacent cell has course name
  $trMatches = [regex]::Matches($cleanHtml, '<tr[^>]*>(.*?)</tr>', 'Singleline,IgnoreCase')
  foreach ($tr in $trMatches) {
    $rowHtml = $tr.Groups[1].Value
    $cells = @([regex]::Matches($rowHtml, '<t[hd][^>]*>(.*?)</t[hd]>', 'Singleline,IgnoreCase') | ForEach-Object { [System.Net.WebUtility]::HtmlDecode([regex]::Replace($_.Groups[1].Value, '<[^>]+>', ' ')).Trim() })
    if ($cells.Count -lt 2) { continue }
    $rowJoined = $cells -join " "
    $isBeg = ($rowJoined -match '(初級|初心者|\bBeginner\b|\bNovice\b|\bEasy\b)') -and ($rowJoined -notmatch '上級|Advanced|Expert')
    $isInt = ($rowJoined -match '(中級|\bIntermediate\b)') -and ($rowJoined -notmatch '上級|Advanced|Expert')
    if (-not $isBeg -and -not $isInt) { continue }
    $cand = Clean-CourseText $cells[0]
    if (-not $cand -and $cells.Count -ge 2) { $cand = Clean-CourseText $cells[1] }
    if ($cand) {
      if ($isBeg -and (-not $beg.Contains($cand)) -and $beg.Count -lt 6) { $beg.Add($cand) }
      if ($isInt -and (-not $int.Contains($cand)) -and $int.Count -lt 6) { $int.Add($cand) }
    }
  }
  return @{ beg=@($beg); int=@($int) }
}

$targets = @($dir | Where-Object {
  $k = $_.snowjapan_key
  (-not $courseMap.ContainsKey($k)) -and (
    ($_.official_map_url -and $_.official_map_url.Trim() -ne "" -and $_.official_map_url -notmatch '\.pdf(\?|$)') -or
    ($_.official_website -and $_.official_website.Trim() -ne "")
  )
})

Write-Output "SCRAPE_COURSE_TARGETS=$($targets.Count)"
$foundBeg = 0; $foundInt = 0; $idx = 0

foreach ($d in $targets) {
  $idx++
  $k = $d.snowjapan_key
  $urlsToTry = @()
  if ($d.official_map_url -and $d.official_map_url -notmatch '\.pdf(\?|$)') { $urlsToTry += $d.official_map_url.Trim() }
  elseif ($d.official_website) {
    $base = $d.official_website.Trim().TrimEnd("/")
    $urlsToTry += "$base/course/"
    $urlsToTry += "$base/gelande/"
    $urlsToTry += "$base/slope/"
  }

  foreach ($u in $urlsToTry) {
    try {
      $resp = Invoke-WebRequest -Uri $u -TimeoutSec 6 -MaximumRedirection 3 -UseBasicParsing -Headers @{ "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" }
      if ($resp.StatusCode -eq 200 -and $resp.Content) {
        $ext = Extract-CoursesFromHtml $resp.Content
        if ($ext.beg.Count -gt 0 -or $ext.int.Count -gt 0) {
          $courseMap[$k] = [PSCustomObject]@{
            beginner_runs = @($ext.beg)
            intermediate_runs = @($ext.int)
            source_url = $u
          }
          if ($ext.beg.Count -gt 0) { $foundBeg++ }
          if ($ext.int.Count -gt 0) { $foundInt++ }
          break
        }
      }
    } catch {}
  }

  if ($idx % 40 -eq 0) {
    Write-Output "PROGRESS $idx/$($targets.Count) | +beg=$foundBeg +int=$foundInt total_resorts=$($courseMap.Count)"
  }
}

$outObj = [PSCustomObject]@{
  retrieved_at_hkt = "2026-12-13 (UTC+8)"
  rule = $existingJson.rule
  resorts = $courseMap
}
$jsonOut = $outObj | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($CourseFile, $jsonOut, [System.Text.UTF8Encoding]::new($false))
Write-Output "SCRAPE_COURSES_DONE: TOTAL_RESORTS_WITH_COURSES=$($courseMap.Count) NEW_BEG=$foundBeg NEW_INT=$foundInt"
