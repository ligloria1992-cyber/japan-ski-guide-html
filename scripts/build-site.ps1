$ErrorActionPreference = "Stop"

$Root = "C:\Users\TI\.gemini\antigravity\scratch\japan-ski-guide-html"
$DataDir = Join-Path $Root "data"
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$SiteBaseUrl = if ($env:SITE_BASE_URL -and $env:SITE_BASE_URL.Trim() -ne "") { $env:SITE_BASE_URL.Trim().TrimEnd("/") } else { "https://japan-ski-guide-html.vercel.app" }
$LastModDate = "2026-12-14"

function Get-SiteFaqs($lang, $snowCount = 161) {
  if ($lang -eq "en") {
    return @(
      @{ q="How many Japan ski resorts does Yukimichi Japan cover, and how do I find beginner or intermediate runs?"; a="Yukimichi Japan features 177 curated Japan ski resorts with real mountain photography, including 51 resorts with official named beginner runs and 50 resorts with official named intermediate runs. You can filter instantly by region, skill level, or Live Cam on the Japan Ski Resorts page or browse the dedicated Beginner and Intermediate guides." },
      @{ q="How is the live snow data updated, and does it replace official lift status?"; a="The Snow & Live Cams page loads live temperature, snow depth, today's snowfall, and 7-day snowfall across $snowCount Japan ski resorts via the Open-Meteo public weather API. Always check each resort's linked official snow status page or official Live Cam for real-time lift operations." },
      @{ q="What is the difference between Japan's major official ski area passes?"; a="The YUZAWA SNOW LINK Three-Mountain Pass covers ONLY Yuzawa Kogen, GALA Yuzawa, and Ishiuchi Maruyama (2026-12-24 to 2027-03-22, 1-day window rate Adult ¥10,300 / Child ¥6,500); the Hakuba Valley All-Mountain Day Pass covers 10 official Hakuba Valley member resorts; and the Niseko United All Mountain Pass covers Grand Hirafu, HANAZONO, Niseko Village, and Annupuri (excluding Niseko Moiwa)." },
      @{ q="Why do some ski resorts display 'Official trail names not listed'?"; a="We only publish official trail names verified on each resort's official website or trail map and never guess. When an official site does not list named courses in text, the page states 'Official trail names not listed' alongside a direct link to the official trail map." }
    )
  }
  return @(
    @{ q="雪程日本收錄幾多個日本滑雪場？點樣揀適合初級或中級嘅雪場？"; a="雪程日本精選 177 個附帶實景相片的日本滑雪場，當中 51 場提供官方具名初級雪道、50 場提供官方具名中級雪道。你可以直接在「日本雪場」或「初級／中級」頁面按地區與程度即時篩選，每張卡片及詳情頁最頂端均列出官方雪道名稱。" },
    @{ q="雪況數據係點樣更新？係咪官方纜車開放狀態？"; a="睇雪況頁面透過 Open-Meteo 公開氣象介面即時載入 $snowCount 個日本雪場的目前氣溫、積雪深度、今日降雪與未來 7 日總降雪量；實際纜車與雪道開放情況，請點擊每張卡片上的官方雪況頁或官方 Live Cam 連結確認。" },
    @{ q="日本主要區域通票（例如湯澤三山、白馬、二世谷）有咩分別？"; a="YUZAWA SNOW LINK 三山共通券只涵蓋湯澤高原、GALA 湯澤與石打丸山（2026-12-24 至 2027-03-22 窗口 1 日成人 ¥10,300、兒童 ¥6,500）；Hakuba Valley 全山共通券涵蓋白馬山谷 10 個官方成員雪場；Niseko United 全山共通券涵蓋比羅夫、HANAZONO、Niseko Village 及 Annupuri 四場（不包括 Niseko Moiwa）。" },
    @{ q="點解部分雪場會寫「官方未有列出雪道名」？"; a="本站嚴格只採用雪場官方網站或官方雪道圖實際公佈的雪道名稱，絕不猜測或編造。若該雪場官網未提供文字版具名雪道表，頁面會如實標註「官方未有列出雪道名」並附上官方雪道地圖連結供直接查閱。" }
  )
}

function Build-SiteJsonLd($lang, $canonPath = "/", $snowCount = 161) {
  $isEn = ($lang -eq "en")
  $faqs = Get-SiteFaqs $lang $snowCount
  $faqEntities = @($faqs | ForEach-Object {
    [ordered]@{
      "@type" = "Question"
      "name" = $_.q
      "acceptedAnswer" = [ordered]@{
        "@type" = "Answer"
        "text" = $_.a
      }
    }
  })
  $graph = @(
    [ordered]@{
      "@type" = "Organization"
      "@id" = "$SiteBaseUrl/#organization"
      "name" = "雪程日本 / Yukimichi Japan"
      "alternateName" = @("雪程日本", "Yukimichi Japan")
      "url" = "$SiteBaseUrl/"
      "logo" = "$SiteBaseUrl/images/hero/niseko-hirafu-mt-yotei.jpg"
      "description" = $(if ($isEn) { "Bilingual (Traditional Chinese & English) Japan ski resort guide covering 177 photo-featured ski resorts, official beginner & intermediate trail names, live Open-Meteo snow depth, official Live Cams, trail maps, lift tickets, access, and lodging." } else { "繁體中文與英文雙語日本滑雪場指南，精選 177 個實景日本雪場，提供官方具名初／中級雪道、即時雪況與 7 日降雪、官方 Live Cam、地圖、門票、交通與住宿官方入口。" })
      "areaServed" = @("JP", "HK", "TW")
      "knowsLanguage" = @("zh-Hant", "en")
      "sameAs" = @("https://github.com/ligloria1992-cyber/japan-ski-guide-html")
    },
    [ordered]@{
      "@type" = "WebSite"
      "@id" = "$SiteBaseUrl/#website"
      "url" = "$SiteBaseUrl/"
      "name" = "雪程日本 / Yukimichi Japan"
      "inLanguage" = @("zh-Hant", "en")
      "publisher" = [ordered]@{ "@id" = "$SiteBaseUrl/#organization" }
    },
    [ordered]@{
      "@type" = "ItemList"
      "@id" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/#area-passes"
      "name" = $(if ($isEn) { "Japan Official Multi-Resort Ski Area Passes (2026-27)" } else { "日本官方區域通票總覽（2026–27）" })
      "url" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/"
      "itemListElement" = @(
        [ordered]@{
          "@type" = "ListItem"; "position" = 1
          "item" = [ordered]@{
            "@type" = "WebPage"
            "name" = $(if ($isEn) { "YUZAWA SNOW LINK Three-Mountain Pass (2026-27)" } else { "YUZAWA SNOW LINK 三山共通券（2026–27）" })
            "description" = $(if ($isEn) { "Official multi-resort lift pass covering Yuzawa Kogen, GALA Yuzawa, and Ishiuchi Maruyama (2026-12-24 to 2027-03-22; window 1-day Adult ¥10,300 / Child ¥6,500)." } else { "官方三山共通纜車券，涵蓋湯澤高原、GALA 湯澤及石打丸山（2026-12-24 至 2027-03-22；窗口 1 日成人 ¥10,300／兒童 ¥6,500）。" })
            "url" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/"
          }
        },
        [ordered]@{
          "@type" = "ListItem"; "position" = 2
          "item" = [ordered]@{
            "@type" = "WebPage"
            "name" = $(if ($isEn) { "Hakuba Valley All-Mountain Day Pass (2026-27)" } else { "Hakuba Valley 全山共通券（2026–27）" })
            "description" = $(if ($isEn) { "Official 1 to 10 day multi-resort ski pass covering 10 official Hakuba Valley member resorts." } else { "覆蓋白馬山谷官方 10 個成員雪場的 1 至 10 日共通纜車券。" })
            "url" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/"
          }
        },
        [ordered]@{
          "@type" = "ListItem"; "position" = 3
          "item" = [ordered]@{
            "@type" = "WebPage"
            "name" = $(if ($isEn) { "Niseko United All Mountain Pass (2026-27)" } else { "Niseko United 全山共通券（2026–27）" })
            "description" = $(if ($isEn) { "Official lift pass covering Grand Hirafu, HANAZONO, Niseko Village, and Annupuri (excludes Niseko Moiwa)." } else { "覆蓋比羅夫、HANAZONO、Niseko Village、Annupuri 四場的官方全山共通券（不包括 Niseko Moiwa）。" })
            "url" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/"
          }
        },
        [ordered]@{
          "@type" = "ListItem"; "position" = 4
          "item" = [ordered]@{
            "@type" = "WebPage"
            "name" = $(if ($isEn) { "Yuzawa & Minami-Uonuma Common Lift Tickets (ELEVEN+)" } else { "湯澤・南魚沼共通纜車券（ELEVEN+ 等）" })
            "description" = $(if ($isEn) { "Exchange-for-one-resort-day-ticket pass covering 17 official resorts." } else { "涵蓋官方 17 場（可兌換其中一場一日券或時數券）。" })
            "url" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/passes/"
          }
        }
      )
    }
  )
  if ($canonPath -eq "/") {
    $graph += [ordered]@{
      "@type" = "FAQPage"
      "@id" = "$SiteBaseUrl$(if ($isEn) {'/en'} else {''})/#faq"
      "inLanguage" = $(if ($isEn) {"en"} else {"zh-Hant"})
      "mainEntity" = $faqEntities
    }
  }
  $obj = [ordered]@{
    "@context" = "https://schema.org"
    "@graph" = $graph
  }
  return ($obj | ConvertTo-Json -Depth 10 -Compress)
}

function Build-ResortJsonLd($e, $name, $regPrefLbl, $regLbl, $regSlug, $lang, $canonAbs, $desc, $imgAbs) {
  $isEn = ($lang -eq "en")
  $prefix = if ($isEn) {"/en"} else {""}
  $skiResort = [ordered]@{
    "@type" = "SkiResort"
    "@id" = "$canonAbs#skiresort"
    "name" = $name
    "description" = $desc
    "url" = $canonAbs
    "image" = $imgAbs
    "address" = [ordered]@{
      "@type" = "PostalAddress"
      "addressRegion" = $regPrefLbl
      "addressCountry" = "JP"
    }
  }
  if (Has-ValidCoords $e) {
    $skiResort["geo"] = [ordered]@{
      "@type" = "GeoCoordinates"
      "latitude" = [double]$e.lat
      "longitude" = [double]$e.lon
    }
  }
  if ($e.official_website -and $e.official_website.Trim() -ne "") {
    $skiResort["sameAs"] = $e.official_website.Trim()
  }
  $breadcrumbs = [ordered]@{
    "@type" = "BreadcrumbList"
    "itemListElement" = @(
      [ordered]@{ "@type" = "ListItem"; "position" = 1; "name" = $(if ($isEn) {"Home"} else {"首頁"}); "item" = "$SiteBaseUrl$prefix/" },
      [ordered]@{ "@type" = "ListItem"; "position" = 2; "name" = $(if ($isEn) {"Japan Ski Resorts"} else {"日本滑雪場"}); "item" = "$SiteBaseUrl$prefix/resorts/" },
      [ordered]@{ "@type" = "ListItem"; "position" = 3; "name" = $regLbl; "item" = "$SiteBaseUrl$prefix/regions/$regSlug/" },
      [ordered]@{ "@type" = "ListItem"; "position" = 4; "name" = $name; "item" = $canonAbs }
    )
  }
  $obj = [ordered]@{
    "@context" = "https://schema.org"
    "@graph" = @($skiResort, $breadcrumbs)
  }
  return ($obj | ConvertTo-Json -Depth 10 -Compress)
}

function Normalize-ExternalUrl($u) {
  if (-not $u) { return "" }
  $s = ([string]$u).Trim()
  return [regex]::Replace($s, '(?<!:)/{2,}', '/')
}

foreach ($oldDir in @("guide","gear","rental","en\guide","en\gear","en\rental")) {
  $p = Join-Path $Root $oldDir
  if (Test-Path $p) { Remove-Item -Recurse -Force $p }
}

function Read-Json($path) { return Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json }
function Write-Html($relPath, $html) {
  $full = Join-Path $Root $relPath
  $dir = Split-Path -Parent $full
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText($full, $html, $Utf8NoBom)
}
function Esc($s) { if ($null -eq $s) { return "" }; return [System.Net.WebUtility]::HtmlEncode([string]$s) }
function Format-Date($val, $lang = "zh") {
  if (-not $val) { return "2026-12-07" }
  if ($lang -eq "en") { return ([string]$val).Replace("（香港時間，UTC+8）"," (HKT)").Replace("（Asia/Hong_Kong）"," (HKT)").Replace("（香港時間）"," (HKT)") }
  return ([string]$val).Replace(" (Hong Kong Time, UTC+8)","（香港時間）").Replace(" (Hong Kong Time, UTC+08:00)","（香港時間）").Replace(" (Asia/Hong_Kong)","（香港時間）")
}
function Leaf-Slug($url) { if (-not $url) { return "" }; return (([string]$url).TrimEnd('/') -split '/')[-1] }
function Norm-Name($v) {
  if (-not $v) { return "" }
  $s = ([string]$v).ToLowerInvariant().Normalize([System.Text.NormalizationForm]::FormKC)
  $s = [regex]::Replace($s, "ski|resorts?|areas?|mountainfield|mountainresort", "")
  $s = [regex]::Replace($s, "スキー場|スキー|スノーリゾート|マウンテンリゾート", "")
  return [regex]::Replace($s, "[^\p{L}\p{N}]", "")
}

function Has-CJK-Or-Kana($s) { return ([string]$s) -match '[\u3040-\u309F\u30A0-\u30FF\u4E00-\u9FFF]' }
function Has-Kana($s) { return ([string]$s) -match '[\u3040-\u309F\u30A0-\u30FF]' }

function Translate-TicketText($s, $lang = "zh") {
  if (-not $s) { return "" }
  $t = [string]$s
  if ($lang -eq "en") {
    $pairs = @(
      @("1日券","1-Day Pass"), @("2日券","2-Day Pass"), @("3日券","3-Day Pass"), @("半日券","Half-Day Pass"),
      @("4時間券","4-Hour Pass"), @("5時間券","5-Hour Pass"), @("1回券","Single Ride"), @("回数券","Multi-Ride Ticket"),
      @("シーズン券","Season Pass"), @("早割","Early Bird "), @("前売","Advance "), @("Web販売価格","Online"), @("WEB","Online"),
      @("窓口","Window"), @("通常券","Regular Pass"), @("通常","Regular"), @("ピークシーズン","Peak Season"), @("レギュラーシーズン","Regular Season"),
      @("春シーズン","Spring Season"), @("ナイター","Night Skiing"), @("共通リフト券","Area Lift Pass"), @("共通時間券","Area Hour Pass"),
      @("ポイント券","Point Ticket"), @("大人","Adult"), @("小学生","Elementary Child"), @("小児","Child"), @("子供","Child"),
      @("小人","Child"), @("中高生","Junior/High School"), @("中学生","Junior High"), @("高校生","High School"),
      @("シニア","Senior"), @("幼児","Preschool"), @("未就学児","Preschool"), @("歳以上"," & up"), @("歳"," yrs"),
      @("スキー場","Ski Area"), @("販売期間","Sale period"), @("利用期間","Valid period"), @("予定","Scheduled"),
      @("備 考","Notes"), @("備考","Notes")
    )
    foreach ($p in $pairs) { $t = $t.Replace($p[0], $p[1]) }
    if (Has-CJK-Or-Kana $t) { return "Official Pass Rate (see resort page)" }
    return $t.Trim()
  } else {
    $pairs = @(
      @("Web販売価格","網上價"), @("シーズン券","季票"), @("早割","早鳥"), @("前売","預售"),
      @("ピークシーズン","旺季"), @("レギュラーシーズン","平季"), @("春シーズン","春季"), @("ナイター","夜場"),
      @("共通リフト券","共通纜車券"), @("リフト券","纜車券"), @("ゴンドラ","吊廂纜車"), @("ポイント券","點數券"),
      @("シニア","長者"), @("小学生","小學生"), @("小児","兒童"), @("子供","兒童"), @("小人","兒童"),
      @("中高生","中學生"), @("中学生","初中生"), @("高校生","高中生"), @("幼児","幼兒"), @("未就学児","學齡前兒童"),
      @("大人","成人"), @("歳以上","歲以上"), @("歳","歲"), @("スキー場","滑雪場"), @("予定","預計"),
      @("販売期間","發售期間"), @("利用期間","使用期間"), @("公式ページに年齢区分の別価格なし","單一價格"),
      @("ゲレンデ","雪道"), @("コース","滑道"), @("備 考","備註"), @("備考","備註")
    )
    foreach ($p in $pairs) { $t = $t.Replace($p[0], $p[1]) }
    # Remove any remaining stray kana gracefully
    if (Has-Kana $t) { $t = ([regex]::Replace($t, '[\u3040-\u309F\u30A0-\u30FF]+', '')).Trim() }
    if (-not $t) { return "官方票種" }
    return $t
  }
}

$RegionEnMap = @{ "北海道"="Hokkaido"; "東北"="Tohoku"; "關東"="Kanto"; "信越"="Shinetsu"; "北陸"="Hokuriku"; "東海"="Tokai"; "甲信"="Koshin"; "近畿・西日本"="Kinki & West Japan" }
$PrefEnMap = @{
  "北海道"="Hokkaido"; "青森縣"="Aomori"; "岩手縣"="Iwate"; "宮城縣"="Miyagi"; "秋田縣"="Akita"; "山形縣"="Yamagata"; "福島縣"="Fukushima";
  "茨城縣"="Ibaraki"; "栃木縣"="Tochigi"; "群馬縣"="Gunma"; "埼玉縣"="Saitama"; "新潟縣"="Niigata"; "富山縣"="Toyama"; "石川縣"="Ishikawa";
  "福井縣"="Fukui"; "山梨縣"="Yamanashi"; "長野縣"="Nagano"; "岐阜縣"="Gifu"; "靜岡縣"="Shizuoka"; "愛知縣"="Aichi"; "三重縣"="Mie";
  "滋賀縣"="Shiga"; "京都府"="Kyoto"; "兵庫縣"="Hyogo"; "奈良縣"="Nara"; "鳥取縣"="Tottori"; "島根縣"="Shimane"; "岡山縣"="Okayama";
  "廣島縣"="Hiroshima"; "愛媛縣"="Ehime"; "大分縣"="Oita"; "宮崎縣"="Miyazaki"; "佐賀縣"="Saga"
}
function Reg-Label($r, $lang) { if ($lang -eq "en" -and $RegionEnMap.ContainsKey($r)) { return $RegionEnMap[$r] }; return $r }
function Pref-Label($p, $lang) { if ($lang -eq "en" -and $PrefEnMap.ContainsKey($p)) { return $PrefEnMap[$p] }; return $p }
function Format-RegionPref($region, $pref, $lang) {
  $r = Reg-Label $region $lang
  $p = Pref-Label $pref $lang
  if (-not $p -or $r -eq $p) { return $r }
  return "$r · $p"
}

$TohokuSlopeData = @(
  @{ slug="zao-onsen"; name_ja="蔵王温泉スキー場"; name_en="Zao Onsen Ski Area"; maxSlope=38; courses=26; longestM=10000; srcZh="東北觀光推進機構・藏王溫泉雪場資料"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/detail_zao-onsen.html" },
  @{ slug="miyagi-zao-shiroishi"; name_ja="みやぎ蔵王白石スキー場"; name_en="Miyagi Zao Shiroishi"; maxSlope=38; courses=7; longestM=1600; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="amihari-onsen"; name_ja="網張温泉スキー場"; name_en="Amihari Onsen"; maxSlope=37; courses=7; longestM=3000; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="miyagi-zao-shichikashuku"; name_ja="みやぎ蔵王七ヶ宿スキー場"; name_en="Miyagi Zao Shichikashuku"; maxSlope=37; courses=5; longestM=2000; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="hachimantai-tayama"; name_ja="八幡平田山スキー場"; name_en="Hachimantai Tayama"; maxSlope=37; courses=3; longestM=1100; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="listel-ski-fantasia"; name_ja="リステルスキーファンタジア"; name_en="Listel Ski Fantasia"; maxSlope=37; courses=7; longestM=2000; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="aizu-kogen-nango"; name_ja="会津高原南郷スキー場"; name_en="Aizu Kogen Nango"; maxSlope=37; courses=12; longestM=3000; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="geto-kogen"; name_ja="夏油高原スキー場"; name_en="Geto Kogen Ski Area"; maxSlope=36; courses=14; longestM=2980; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="spring-valley-sendai-izumi"; name_ja="スプリングバレー仙台泉スキー場"; name_en="Spring Valley Sendai Izumi"; maxSlope=36; courses=12; longestM=1400; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="miyagi-zao-eboshi-resort"; name_ja="みやぎ蔵王えぼしリゾート"; name_en="Miyagi Zao Eboshi Resort"; maxSlope=35; courses=9; longestM=4300; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="appi-kogen"; name_ja="安比高原スキー場"; name_en="Appi Kogen Ski Resort"; maxSlope=34; courses=21; longestM=5500; srcZh="東北觀光推進機構・安比高原雪場資料"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/detail_appi.html" },
  @{ slug="iwate-kogen-snow-park"; name_ja="岩手高原スノーパーク"; name_en="Iwate Kogen Snow Park"; maxSlope=34; courses=10; longestM=2600; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" },
  @{ slug="shizukuishi"; name_ja="雫石スキー場"; name_en="Shizukuishi Ski Area"; maxSlope=33; courses=20; longestM=2648; srcZh="東北觀光推進機構雪場資料庫"; srcEn="Tohoku Tourism Official Ski Database"; url="https://snow.tohokukanko.jp/resorts/index.html" }
)
$TohokuSlopeBySlug = @{}; foreach ($ts in $TohokuSlopeData) { $TohokuSlopeBySlug[$ts.slug] = $ts }

# Load data
$directory = Read-Json "$DataDir\directory.json"
$officialMaps = Read-Json "$DataDir\official-maps.json"
$officialStatus = Read-Json "$DataDir\official-status.json"
$ticketsJson = Read-Json "$DataDir\tickets-passes.json"
$liveJson = Read-Json "$DataDir\livestreams.json"
$lodgingJson = Read-Json "$DataDir\lodging.json"
$beginnerIndex = Read-Json "$DataDir\beginner-index.json"
$intermediateIndex = Read-Json "$DataDir\intermediate-index.json"
$legacyResorts = Read-Json "$DataDir\resorts-legacy.json"
$photoManifest = Read-Json "$DataDir\docs\manifest.json"
$chineseNamesDoc = Read-Json "$DataDir\docs\chinese-names.json"
$i18nDict = Read-Json "$DataDir\i18n-dictionary.json"

$autoPhotoManifest = if (Test-Path "$DataDir\docs\commons-auto-manifest.json") { Read-Json "$DataDir\docs\commons-auto-manifest.json" } else { $null }
$enrichedLinksJson = if (Test-Path "$DataDir\enriched-links.json") { Read-Json "$DataDir\enriched-links.json" } else { $null }
$enrichedByKey = @{}
if ($enrichedLinksJson -and $enrichedLinksJson.items) {
  foreach ($prop in $enrichedLinksJson.items.PSObject.Properties) { $enrichedByKey[$prop.Name] = $prop.Value }
}
$officialCoursesJson = if (Test-Path "$DataDir\official-course-names.json") { Read-Json "$DataDir\official-course-names.json" } else { $null }
$coursesByKey = @{}
if ($officialCoursesJson -and $officialCoursesJson.resorts) {
  foreach ($prop in $officialCoursesJson.resorts.PSObject.Properties) { $coursesByKey[$prop.Name] = $prop.Value }
}

$zhNameMap = @{}
foreach ($it in $chineseNamesDoc.can_add_now_conventional_place_name) { $zhNameMap[$it.slug] = $it.name_zh_hant }
foreach ($prop in $i18nDict.zhNames.PSObject.Properties) { $zhNameMap[$prop.Name] = $prop.Value }

# --- Photo Registry ---
$by = "https://creativecommons.org/licenses/by/2.0/"; $by3 = "https://creativecommons.org/licenses/by/3.0/"
$bySa2 = "https://creativecommons.org/licenses/by-sa/2.0/"; $bySa3 = "https://creativecommons.org/licenses/by-sa/3.0/"; $bySa4 = "https://creativecommons.org/licenses/by-sa/4.0/"
function Mk-Photo($src, $altZh, $capZh, $capEn, $author, $file, $license, $licenseUrl, $shareAlike = $false, $noteZh = "", $noteEn = "") {
  return [PSCustomObject]@{
    src=$src; alt=$altZh; caption=$capZh; captionEn=$capEn; author=$author
    source="https://commons.wikimedia.org/wiki/File:$file"; sourceLabel="Wikimedia Commons 原檔"; sourceLabelEn="Wikimedia Commons"
    license=$license; licenseUrl=$licenseUrl; shareAlike=$shareAlike; note=$noteZh; noteEn=$noteEn
  }
}

$photos = @{
  yotei = Mk-Photo "/images/hero/niseko-hirafu-mt-yotei.jpg" "二世谷 Grand Hirafu 雪道與羊蹄山" "二世谷 Grand Hirafu 雪道與羊蹄山" "Mt. Yotei viewed from Niseko ski slopes" "MIKI Yoshihito" "Mount_Y%C5%8Dtei_from_Niseko_Annupuri_(33253188670).jpg" "CC BY 2.0" $by
  hakubaHero = Mk-Photo "/images/hero/hakuba-happo-one-slopes.jpg" "白馬八方尾根雪道" "白馬八方尾根雪道" "Groomed slopes at Hakuba Happo-One" "Raita Futo" "Hakuba_ski_resort_(51845003642).jpg" "CC BY 2.0" $by
  zaoHero = Mk-Photo "/images/hero/zao-onsen-dusk.jpg" "藏王溫泉滑雪場黃昏樹冰" "藏王溫泉滑雪場黃昏" "Zao Onsen Ski Area at dusk" "Raita Futo" "Zao_onsen_ski_area_(51842282082).jpg" "CC BY 2.0" $by
  inawashiro = Mk-Photo "/images/resorts/inawashiro-ski-area-panorama.jpg" "豬苗代滑雪場全景與磐梯山" "豬苗代滑雪場全景" "Inawashiro Ski Area panorama" "Go.n2020" "%E7%8C%AA%E8%8B%97%E4%BB%A3%E3%82%B9%E3%82%AD%E3%83%BC%E5%A0%B4%E5%85%A8%E6%99%AF.jpg" "CC BY-SA 4.0" $bySa4 $true
  akakuraRun = Mk-Photo "/images/resorts/akakura-onsen-ski-run.jpg" "妙高赤倉溫泉滑雪場林間雪道" "赤倉溫泉林間雪道" "Akakura Onsen tree-lined ski run" "Raita Futo" "Akakura_onsen_ski_resort_slopes_(49819875818).jpg" "CC BY 2.0" $by
  akakuraVillage = Mk-Photo "/images/resorts/akakura-onsen-snow-path.jpg" "赤倉溫泉街積雪步道" "赤倉溫泉街積雪小路" "Snowy street in Akakura Onsen village" "Raita Futo" "Akakura_onsen_ski_resort_(49819864097).jpg" "CC BY 2.0" $by
  karuizawa = Mk-Photo "/images/resorts/karuizawa-prince-snow-resort.jpg" "輕井澤 Prince 滑雪場緩坡與淺間山" "輕井澤 Prince 滑雪場緩坡" "Gentle slopes at Karuizawa Prince" "Ski Mania" "Prince_Snow_Resort_Karuizawa.JPG" "Public Domain" "https://commons.wikimedia.org/wiki/Commons:Licensing"
  tsugaike = Mk-Photo "/images/resorts/tsugaike-kogen-slopes.jpg" "栂池高原寬闊雪坡" "栂池高原寬闊雪坡" "Wide slopes at Tsugaike Mountain Resort" "Tetsuji Sakakibara" "Tsugaike_Kogen_Ski_Resort_(8352066015).jpg" "CC BY-SA 2.0" $bySa2 $true
  nozawa = Mk-Photo "/images/resorts/nozawa-onsen-winter-from-village.jpg" "野澤溫泉雪道與積雪村落" "從野澤溫泉村望向雪道" "Nozawa Onsen slopes viewed from the village" "Fin 22" "Kenashi-yama_Mountain_observed_from_Nozawa-onsen_in_winter.jpg" "CC BY-SA 4.0" $bySa4 $true
  zao = Mk-Photo "/images/resorts/zao-onsen-dusk.jpg" "藏王溫泉滑雪場黃昏樹冰" "藏王溫泉滑雪場黃昏與樹冰" "Zao Onsen Ski Area slopes at dusk" "Raita Futo" "Zao_onsen_ski_area_(51842282082).jpg" "CC BY 2.0" $by
  furano = Mk-Photo "/images/resorts/furano-kitanomine.jpg" "富良野滑雪場北之峰雪道" "富良野北之峰雪道遠景" "Furano Ski Resort Kitanomine slopes" "wakimasa" "Furano_Snow_Resort_view2.JPG" "Public Domain" "https://commons.wikimedia.org/wiki/Commons:Licensing"
  niseko = Mk-Photo "/images/resorts/niseko-hirafu-lifts-yotei.jpg" "二世谷雪道、纜椅與羊蹄山" "二世谷雪道、纜椅與羊蹄山" "Niseko ski lifts with Mt. Yotei" "Lasthib" "2018_skiing_in_niseko.jpg" "CC BY-SA 3.0" $bySa3 $true
  happo = Mk-Photo "/images/resorts/hakuba-happo-one-mountain.jpg" "白馬八方尾根全山雪道" "從谷地望向白馬八方尾根全山" "Hakuba Happo-One Winter Resort" "Ski Mania" "Hakuba_Happo-one_Winter_Resort.JPG" "Public Domain" "https://commons.wikimedia.org/wiki/Commons:Licensing"
  galaSlopes = Mk-Photo "/images/resorts/gala-yuzawa-southern-slopes.jpg" "GALA 湯澤南側雪道" "GALA 湯澤南側雪道" "Southern slopes of GALA Yuzawa" "Ski Mania" "Southern_area_of_Gala-Yuzawa_Snow_Resort.JPG" "Public Domain" "https://commons.wikimedia.org/wiki/Commons:Licensing"
  galaBase = Mk-Photo "/images/resorts/gala-yuzawa-base.jpg" "GALA 湯澤基地與初學區" "GALA 湯澤基地與初學區" "GALA Yuzawa base area" "Roodee" "Gala_Yuzawa_03.jpg" "CC BY 2.0" $by
  rusutsu = Mk-Photo "/images/resorts/rusutsu-resort-hotel-winter.jpg" "留壽都度假村冬季外觀" "留壽都度假村酒店冬景" "Rusutsu Resort hotel exterior in winter" "alonfloc" "%E3%83%AB%E3%82%B9%E3%83%84%E3%83%AA%E3%82%BE%E3%83%BC%E3%83%88_-_panoramio.jpg" "CC BY 3.0" $by3 $false "照片為度假村酒店冬景。" "Photo shows the resort hotel exterior in winter."
  appi = Mk-Photo "/images/resorts/appi-kogen-slopes.jpg" "岩手安比高原寬闊雪坡" "安比高原寬闊雪坡" "Wide slopes at Appi Kogen Ski Resort" "掬茶" "APPI_Ski_Resort_jan_2023h.jpg" "CC BY-SA 4.0" $bySa4 $true
}

$resortPhotos = @{
  "inawashiro"=@{primary=$photos.inawashiro}; "akakura-onsen"=@{primary=$photos.akakuraRun;secondary=$photos.akakuraVillage};
  "karuizawa-prince"=@{primary=$photos.karuizawa}; "tsugaike"=@{primary=$photos.tsugaike}; "nozawa-onsen"=@{primary=$photos.nozawa};
  "zao-onsen"=@{primary=$photos.zao}; "furano"=@{primary=$photos.furano}; "niseko-grand-hirafu"=@{primary=$photos.niseko};
  "happo-one"=@{primary=$photos.happo;secondary=$photos.hakubaHero}; "gala-yuzawa"=@{primary=$photos.galaSlopes;secondary=$photos.galaBase};
  "rusutsu"=@{primary=$photos.rusutsu}; "appi-kogen"=@{primary=$photos.appi}
}

foreach ($item in $photoManifest.items) {
  $cleanCapZh = if (Has-Kana $item.caption_zh) { "$(if ($zhNameMap.ContainsKey($item.slug)) {$zhNameMap[$item.slug]} else {$item.slug})實景雪道照片。" } else { $item.caption_zh }
  $cleanCapEn = if ($item.source_image_description -and -not (Has-CJK-Or-Kana $item.source_image_description)) { $item.source_image_description } else { "Ski slopes view ($($item.slug))." }
  $cleanAuthor = if (Has-Kana $item.author) { "Wikimedia Commons" } else { $item.author }
  $pObj = [PSCustomObject]@{
    src="/images/$($item.filename)"; alt=$cleanCapZh; caption=$cleanCapZh; captionEn=$cleanCapEn
    author=$cleanAuthor; source=$item.commons_page; sourceLabel="Wikimedia Commons 原檔"; sourceLabelEn="Wikimedia Commons"
    license=$item.license; licenseUrl=$item.license_url; shareAlike=[bool]$item.share_alike; note=""; noteEn=""
  }
  $photos[$item.slug] = $pObj; $resortPhotos[$item.slug] = @{ primary = $pObj }
}

if ($autoPhotoManifest -and $autoPhotoManifest.items) {
  foreach ($item in $autoPhotoManifest.items) {
    if ($resortPhotos.ContainsKey($item.slug)) { continue }
    $fullImg = Join-Path $Root "images\$($item.filename)"
    if (-not (Test-Path $fullImg)) { continue }
    $zhTitle = if ($zhNameMap.ContainsKey($item.slug)) { $zhNameMap[$item.slug] } elseif ($zhNameMap.ContainsKey($item.snowjapan_key)) { $zhNameMap[$item.snowjapan_key] } else { $item.slug }
    $cleanCapZh = "$zhTitle 實景照片。"
    $cleanCapEn = if ($item.caption_en -and -not (Has-CJK-Or-Kana $item.caption_en)) { $item.caption_en } else { "Ski area view ($($item.slug))." }
    $cleanAuthor = if (Has-CJK-Or-Kana $item.author) { "Wikimedia Commons" } else { $item.author }
    $pObj = [PSCustomObject]@{
      src="/images/$($item.filename)"; alt=$cleanCapZh; caption=$cleanCapZh; captionEn=$cleanCapEn
      author=$cleanAuthor; source=$item.commons_page; sourceLabel="Wikimedia Commons 原檔"; sourceLabelEn="Wikimedia Commons"
      license=$item.license; licenseUrl=$item.license_url; shareAlike=[bool]$item.share_alike; note=""; noteEn=""
    }
    $photos[$item.slug] = $pObj; $resortPhotos[$item.slug] = @{ primary = $pObj }
    if ($item.snowjapan_key -and -not $resortPhotos.ContainsKey($item.snowjapan_key)) { $resortPhotos[$item.snowjapan_key] = @{ primary = $pObj } }
  }
}

function Get-ResortPhoto($slug, $legacySlug = "", $key = "") {
  if ($slug -and $resortPhotos.ContainsKey($slug)) { return $resortPhotos[$slug] }
  if ($legacySlug -and $resortPhotos.ContainsKey($legacySlug)) { return $resortPhotos[$legacySlug] }
  if ($key -and $resortPhotos.ContainsKey($key)) { return $resortPhotos[$key] }
  return $null
}

# --- Names (ZERO Japanese kana on ZH & EN display names!) ---
function Get-ZhName($e) {
  if ($e.slug -and $zhNameMap.ContainsKey($e.slug)) { return $zhNameMap[$e.slug] }
  if ($e.key -and $zhNameMap.ContainsKey($e.key)) { return $zhNameMap[$e.key] }
  if ($e.name_zh_hant -and $e.name_zh_hant.Trim() -ne "" -and -not (Has-Kana $e.name_zh_hant)) { return $e.name_zh_hant.Trim() }
  if ($e.name_en -and $e.name_en.Trim() -ne "") { return $e.name_en.Trim() }
  return "日本滑雪場"
}
function Get-DisplayName($e, $lang) {
  if ($lang -eq "en") {
    if ($e.name_en -and $e.name_en.Trim() -ne "" -and -not (Has-CJK-Or-Kana $e.name_en)) { return $e.name_en.Trim() }
    return ($e.slug -replace "-", " ")
  }
  return Get-ZhName $e
}

# --- Alignment ---
$dirByKey = @{}; $dirByUrl = @{}; $dirByJa = @{}; $dirByEnLower = @{}; $dirByNormJa = @{}; $dirByNormEn = @{}
foreach ($d in $directory) {
  $k = if ($d.snowjapan_key) { $d.snowjapan_key } else { Leaf-Slug $d.snowjapan_url }
  $d | Add-Member -NotePropertyName "_key" -NotePropertyValue $k -Force
  $dirByKey[$k] = $d; $dirByUrl[$d.snowjapan_url] = $d
  if ($d.name_ja) { if (-not $dirByJa.ContainsKey($d.name_ja)) {$dirByJa[$d.name_ja]=@()}; $dirByJa[$d.name_ja]+=$d; $nja=Norm-Name $d.name_ja; if ($nja) {if (-not $dirByNormJa.ContainsKey($nja)){$dirByNormJa[$nja]=@()}; $dirByNormJa[$nja]+=$d} }
  if ($d.name_en) { $el=$d.name_en.ToLowerInvariant(); if (-not $dirByEnLower.ContainsKey($el)) {$dirByEnLower[$el]=@()}; $dirByEnLower[$el]+=$d; $nen=Norm-Name $d.name_en; if ($nen) {if (-not $dirByNormEn.ContainsKey($nen)){$dirByNormEn[$nen]=@()}; $dirByNormEn[$nen]+=$d} }
}
function Find-DirByNames($ja, $en, $key = "") {
  if ($key -and $dirByKey.ContainsKey($key)) { return $dirByKey[$key] }
  $combo = "$ja $en"
  if ($combo -match "グランヒラフ|Grand\s*HIRAFU|ニセコユナイテッド|Niseko United") { return $dirByKey["niseko-tokyu-grand-hirafu-ski-area"] }
  if ($combo -match "ガーラ湯沢|GALA Yuzawa") { return $dirByKey["gala-yuzawa-mountain-field"] }
  if ($combo -match "キロロリゾート|Kiroro") { return $dirByKey["kiroro-snow-world"] }
  if ($combo -match "新富良野|Furano.*Hotel") { return $dirByKey["furano"] }
  if ($ja -and $dirByJa.ContainsKey($ja) -and $dirByJa[$ja].Count -eq 1) { return $dirByJa[$ja][0] }
  if ($en) { $el=$en.ToLowerInvariant(); if ($dirByEnLower.ContainsKey($el) -and $dirByEnLower[$el].Count -eq 1) { return $dirByEnLower[$el][0] } }
  $nja=Norm-Name $ja; if ($nja -and $dirByNormJa.ContainsKey($nja) -and $dirByNormJa[$nja].Count -eq 1) { return $dirByNormJa[$nja][0] }
  $nen=Norm-Name $en; if ($nen -and $dirByNormEn.ContainsKey($nen) -and $dirByNormEn[$nen].Count -eq 1) { return $dirByNormEn[$nen][0] }
  return $null
}

$legacyByKey = @{}; $supplementalLegacy = @()
foreach ($leg in $legacyResorts) {
  if ($leg.slug -eq "shiga-kogen-central") { $supplementalLegacy += $leg; continue }
  $matched = Find-DirByNames $leg.ja $leg.en ""
  if (-not $matched -and $leg.slug -eq "gala-yuzawa") { $matched = $dirByKey["gala-yuzawa-mountain-field"] }
  if (-not $matched -and $leg.slug -eq "inawashiro") { $matched = $dirByKey["inawashiro"] }
  if ($matched) { $legacyByKey[$matched._key] = $leg } else { $supplementalLegacy += $leg }
}
function Group-ByKey($items) {
  $map = @{}; foreach ($it in $items) { $d = Find-DirByNames $it.resort_name_ja $it.resort_name_en $it.snowjapan_key; if ($d) { if (-not $map.ContainsKey($d._key)) {$map[$d._key]=@()}; $map[$d._key]+=$it } }; return $map
}
$mapsByKey = Group-ByKey $officialMaps.items; $statusByKey = Group-ByKey $officialStatus.items
$ticketsByKey = Group-ByKey $ticketsJson.resort_ticket_pages; $webcamsByKey = Group-ByKey $liveJson.items
$lodgingByKey = Group-ByKey $lodgingJson.official_lodging_pages

$areaPassesByKey = @{}
foreach ($pass in $ticketsJson.area_passes) {
  $cov = @(); if ($pass.coverage) {$cov+=$pass.coverage}; if ($pass.coverage_eleven_plus) {$cov+=$pass.coverage_eleven_plus}
  foreach ($c in $cov) { if ($c.snowjapan_key) { if (-not $areaPassesByKey.ContainsKey($c.snowjapan_key)) {$areaPassesByKey[$c.snowjapan_key]=@()}; $areaPassesByKey[$c.snowjapan_key]+=$pass } }
}
function Build-LevelMap($idx) {
  $m = @{}; foreach ($reg in $idx.regions) { foreach ($pref in $reg.prefectures) { foreach ($rec in $pref.verified_recommendations) {
    $d = if ($rec.snowjapan_url -and $dirByUrl.ContainsKey($rec.snowjapan_url)) { $dirByUrl[$rec.snowjapan_url] } else { Find-DirByNames $rec.name_ja $rec.name_en "" }
    if ($d) { $m[$d._key] = $rec }
  } } }; return $m
}
$beginnerRecByKey = Build-LevelMap $beginnerIndex; $intermediateRecByKey = Build-LevelMap $intermediateIndex

function Build-MergedCourseNames($k, $level, $rec, $coursesByKey) {
  $list = @()
  if ($coursesByKey.ContainsKey($k)) {
    $oc = $coursesByKey[$k]
    $rawArr = if ($level -eq "beginner") { $oc.beginner_runs } else { $oc.intermediate_runs }
    if ($rawArr) {
      foreach ($rn in @($rawArr)) {
        $s = ([string]$rn).Trim()
        if ($s -and $s.Length -ge 2 -and $s -notmatch '滑走不可|コース未定|閉鎖中' -and $s -ne '-' -and $s -ne '—' -and ($list -notcontains $s)) { $list += $s }
      }
    }
  }
  if ($rec -and $rec.named_runs) {
    foreach ($r in @($rec.named_runs)) {
      $cand = if ($r.name_en -and -not (Has-Kana $r.name_en)) { $r.name_en.Trim() } else { [string]$r.name_ja }
      if ($cand -and (Has-Kana $cand)) {
        $cand = $cand.Replace("ゲレンデ","雪道區").Replace("コース","滑道").Replace("ファミリー","家庭").Replace("ビギナーズ","初學者").Replace("グリーン","綠線").Replace("レッド","紅線").Replace("メイン","主").Replace("パノラマ","全景").Replace("シルバーベル","銀鈴").Replace("パラダイス","天堂")
        $cand = ([regex]::Replace($cand, '[\u3040-\u309F\u30A0-\u30FF・]+', ' ')).Trim()
        $cand = ([regex]::Replace($cand, '\s{2,}', ' ')).Trim()
      }
      if ($cand -and $cand.Length -ge 2 -and $cand -notmatch '滑走不可|コース未定|閉鎖中' -and $cand -ne '-' -and $cand -ne '—' -and ($list -notcontains $cand)) { $list += $cand }
    }
  }
  return @($list)
}

$directoryEntries = @(); $entryBySlug = @{}; $entryByKey = @{}
foreach ($d in $directory) {
  $k = $d._key; $leg = if ($legacyByKey.ContainsKey($k)) {$legacyByKey[$k]} else {$null}; $slug = if ($leg) {$leg.slug} else {$k}
  $enr = if ($enrichedByKey.ContainsKey($k)) { $enrichedByKey[$k] } else { $null }
  $bRec = if ($beginnerRecByKey.ContainsKey($k)) {$beginnerRecByKey[$k]} else {$null}
  $iRec = if ($intermediateRecByKey.ContainsKey($k)) {$intermediateRecByKey[$k]} else {$null}
  $begRuns = @(Build-MergedCourseNames $k "beginner" $bRec $coursesByKey)
  $intRuns = @(Build-MergedCourseNames $k "intermediate" $iRec $coursesByKey)
  $courseSrc = if ($coursesByKey.ContainsKey($k) -and $coursesByKey[$k].source_url) { $coursesByKey[$k].source_url } else { "" }
  $bestSite = if ($d.official_website -and $d.official_website.Trim() -ne "" -and ($d.official_website_note -notmatch "wikidata")) { $d.official_website.Trim() }
    elseif ($d.wikidata_website -and $d.wikidata_website.Trim() -ne "") { $d.wikidata_website.Trim() }
    elseif ($leg -and $leg.official) { $leg.official } else { "" }
  $entry = [PSCustomObject]@{
    slug=$slug; key=$k; name_ja=$d.name_ja; name_en=$d.name_en; name_zh_hant=$d.name_zh_hant
    region=$d.region; prefecture=$d.prefecture; town=$d.town; snowjapan_url=$d.snowjapan_url; sources=$d.sources
    official_website=$bestSite; official_map_url=$d.official_map_url; official_map_type=$d.official_map_type
    official_ticket_url=$(if ($d.official_ticket_url) {$d.official_ticket_url} elseif ($enr -and $enr.ticket_url) {$enr.ticket_url} else {""})
    official_status_url=$(if ($d.official_status_url) {$d.official_status_url} elseif ($enr -and $enr.status_url) {$enr.status_url} else {""})
    enriched_access_url=$(if ($enr -and $enr.access_url) {$enr.access_url} else {""})
    enriched_lodging_url=$(if ($enr -and $enr.lodging_url) {$enr.lodging_url} else {""})
    enriched_livecam_url=$(if ($enr -and $enr.livecam_url) {$enr.livecam_url} else {""})
    lat=$d.lat; lon=$d.lon; match_confidence=$d.match_confidence; legacy=$leg
    maps=@(if ($mapsByKey.ContainsKey($k)) {$mapsByKey[$k]}); statuses=@(if ($statusByKey.ContainsKey($k)) {$statusByKey[$k]})
    tickets=@(if ($ticketsByKey.ContainsKey($k)) {$ticketsByKey[$k]}); areaPasses=@(if ($areaPassesByKey.ContainsKey($k)) {$areaPassesByKey[$k]})
    webcams=@(if ($webcamsByKey.ContainsKey($k)) {$webcamsByKey[$k]}); lodging=@(if ($lodgingByKey.ContainsKey($k)) {$lodgingByKey[$k]})
    beginnerRec=$bRec; intermediateRec=$iRec
    officialBegRuns=$begRuns; officialIntRuns=$intRuns; officialCourseSource=$courseSrc
    tohokuSlope=$(if ($TohokuSlopeBySlug.ContainsKey($slug)) {$TohokuSlopeBySlug[$slug]} else {$null})
  }
  $directoryEntries += $entry; $entryBySlug[$slug] = $entry; $entryByKey[$k] = $entry
}
function Has-ValidCoords($e) { return ($null -ne $e.lat -and $null -ne $e.lon -and $e.match_confidence -ne "low") }

function Get-RunSlope($run, $lang = "zh") {
  $text = "$($run.official_table_stats) $($run.why_suitable)"; $parts = @(); $avg=""; $max=""; $len=""
  if ($text -match "平均\s*[\/／]\s*最大斜度\s*([\d.]+)\s*°?\s*[\/／]\s*([\d.]+)\s*°?") { $avg=$matches[1]; $max=$matches[2] }
  elseif ($text -match "平均\s*([\d.]+)\s*°\s*[\/／]\s*最大\s*([\d.]+)\s*°") { $avg=$matches[1]; $max=$matches[2] }
  else {
    if ($text -match "(?:平均(?:斜度)?|average(?:\s+gradient)?|avg\.?)\s*[:：]?\s*([\d.]+)\s*°") { $avg=$matches[1] }
    if ($text -match "(?:最大(?:斜度)?|maximum(?:\s+gradient)?|max\.?)\s*[:：]?\s*([\d.]+)\s*°") { $max=$matches[1] }
  }
  if ($text -match "([\d,]+(?:\.\d+)?)\s*(km|公里|m)\b") { $u=$matches[2]; if ($lang -eq "en") {$u=$u.Replace("公里","km")}; $len="$($matches[1])$u" }
  if ($lang -eq "en") { if ($avg){$parts+="Avg ${avg}°"}; if ($max){$parts+="Max ${max}°"}; if ($len){$parts+="$len"} }
  else { if ($avg){$parts+="平均斜度 ${avg}°"}; if ($max){$parts+="最大斜度 ${max}°"}; if ($len){$parts+="長度 $len"} }
  return ($parts -join " · ")
}

function Clean-RunName($run, $lang) {
  if ($lang -eq "en") {
    if ($run.name_en -and -not (Has-CJK-Or-Kana $run.name_en)) { return $run.name_en.Trim() }
    return "Official Recommended Course"
  }
  if ($run.name_en -and -not (Has-Kana $run.name_en)) { return $run.name_en.Trim() }
  $s = [string]$run.name_ja
  if (Has-Kana $s) {
    $s = $s.Replace("ゲレンデ","雪道區").Replace("コース","滑道").Replace("ファミリー","家庭").Replace("ビギナーズ","初學者").Replace("グリーン","綠線").Replace("レッド","紅線").Replace("メイン","主").Replace("パノラマ","全景").Replace("シルバーベル","銀鈴").Replace("パラダイス","天堂").Replace("林間","林間")
    $s = ([regex]::Replace($s, '[\u3040-\u309F\u30A0-\u30FF・]+', ' ')).Trim()
    $s = ([regex]::Replace($s, '\s{2,}', ' ')).Trim()
  }
  if (-not $s -or $s.Length -lt 2) { return "官方推薦滑道" }
  return $s
}

function Clean-Ratios($val, $lang) {
  if (-not $val) { return "" }
  $s = [string]$val
  if ($s -match "(\d+)%.*?(\d+)%.*?(\d+)%") {
    if ($lang -eq "en") { return "Terrain: Beginner $($matches[1])% / Intermediate $($matches[2])% / Advanced $($matches[3])%" }
    return "全場比例：初級 $($matches[1])% ／ 中級 $($matches[2])% ／ 高級 $($matches[3])%"
  }
  if ($s -match "(\d+)\s*beginner.*?(\d+)\s*intermediate.*?(\d+)\s*advanced") {
    if ($lang -eq "en") { return "Trails: Beginner $($matches[1]) / Intermediate $($matches[2]) / Advanced $($matches[3])" }
    return "雪道分佈：初級 $($matches[1]) 條 ／ 中級 $($matches[2]) 條 ／ 高級 $($matches[3]) 條"
  }
  if ($s -match "上級\s*(\d+).*?中級\s*(\d+).*?初級\s*(\d+)") {
    if ($lang -eq "en") { return "Trails: Beginner $($matches[3]) / Intermediate $($matches[2]) / Advanced $($matches[1])" }
    return "雪道分佈：初級 $($matches[3]) 條 ／ 中級 $($matches[2]) 條 ／ 高級 $($matches[1]) 條"
  }
  if ($s -match "初級\s*(\d+).*?中級\s*(\d+).*?上級\s*(\d+)") {
    if ($lang -eq "en") { return "Trails: Beginner $($matches[1]) / Intermediate $($matches[2]) / Advanced $($matches[3])" }
    return "雪道分佈：初級 $($matches[1]) 條 ／ 中級 $($matches[2]) 條 ／ 高級 $($matches[3]) 條"
  }
  return ""
}

function Get-CleanRunList($rec, $lang, $maxCount = 4) {
  if (-not $rec -or -not $rec.named_runs) { return @() }
  $list = @()
  foreach ($r in $rec.named_runs) {
    $rn = Clean-RunName $r $lang
    if ($rn -and $rn -ne "官方推薦滑道" -and $rn -ne "Official Recommended Course" -and ($list -notcontains $rn)) {
      $list += $rn
    }
    if ($list.Count -ge $maxCount) { break }
  }
  return $list
}

function Clean-WhyText($rec, $lang, $lvlEn) {
  $isEn = ($lang -eq "en")
  $isBeg = ($lvlEn -eq "Beginner")
  $runs = @(Get-CleanRunList $rec $lang 4)
  $ratio = Clean-Ratios $rec.official_ratios $lang
  $rawWhy = [string]$rec.why
  $extraZh = ""; $extraEn = ""
  if ($isBeg -and $rawWhy -match "25[–\-]28°") {
    $extraZh = "部分初級道最大斜度可達 25–28°，新手建議先從北之峰 F1 或免費初學練習區開始。"
    $extraEn = "Note that some beginner-marked runs reach 25–28° max gradient — start on Kitanomine F1 or the free Beginner Zone."
  } elseif ($rawWhy -match "Toomi" -and $rawWhy -match "Iimori") {
    $extraZh = "新手建議先由遠見（Toomi）及飯森（Iimori）斜面起步。"
    $extraEn = "Beginners and families should start on the Toomi and Iimori slopes."
  } elseif (-not $isBeg -and $rawWhy -match "ミネロ") {
    $extraZh = "中級滑雪者推薦前往 Minero 區域的中級斜面。"
    $extraEn = "Intermediate skiers will enjoy the Minero area slopes."
  }

  if ($isEn) {
    if ($runs.Count -gt 0) {
      $lead = if ($isBeg) { "Beginners can start on $($runs -join ', ')." } else { "Intermediate skiers can enjoy $($runs -join ', ')." }
    } elseif ($extraEn) {
      $lead = $extraEn; $extraEn = ""
    } else {
      $lead = if ($isBeg) { "Well-suited for beginners with gentle groomed slopes." } else { "Great for intermediate skiers looking for longer groomed runs." }
    }
    $parts = @($lead)
    if ($extraEn) { $parts += $extraEn }
    if ($ratio) { $parts += "$ratio." }
    return ($parts -join " ")
  }

  if ($runs.Count -gt 0) {
    $lead = if ($isBeg) { "初級可以先滑 $($runs -join '、')。" } else { "中級推薦滑行 $($runs -join '、')。" }
  } elseif ($extraZh) {
    $lead = $extraZh; $extraZh = ""
  } else {
    $lead = if ($isBeg) { "本場設有適合新手練習的初級滑道。" } else { "本場中級滑道豐富，適合穩定滑行與進階練習。" }
  }
  $out = $lead
  if ($extraZh) { $out += $extraZh }
  if ($ratio) { $out += "（$ratio）" }
  return $out
}

function Format-EntrySlopeSentence($e, $lang, $level) {
  $isEn = ($lang -eq "en")
  $isBeg = ($level -eq "beginner")
  $runs = if ($isBeg) { @($e.officialBegRuns) } else { @($e.officialIntRuns) }
  $rec = if ($isBeg) { $e.beginnerRec } else { $e.intermediateRec }
  $ratio = if ($rec) { Clean-Ratios $rec.official_ratios $lang } else { "" }
  $rawWhy = if ($rec) { [string]$rec.why } else { "" }

  if ($runs.Count -eq 0) {
    if ($isEn) {
      return $(if ($isBeg) { "Beginner: Official trail names not listed — please check the official trail map or resort website below." } else { "Intermediate: Official trail names not listed — please check the official trail map or resort website below." })
    }
    return $(if ($isBeg) { "初級：官方未有列出雪道名（請直接查看下方官方雪道地圖或官網）。" } else { "中級：官方未有列出雪道名（請直接查看下方官方雪道地圖或官網）。" })
  }

  $topRuns = @($runs | Select-Object -First 4)
  $extraZh = ""; $extraEn = ""
  if ($isBeg -and $rawWhy -match "25[–\-]28°") {
    $extraZh = "部分初級道最大斜度可達 25–28°，新手建議先從北之峰 F1 或免費初學練習區開始。"
    $extraEn = "Note that some beginner-marked runs reach 25–28° max gradient — start on Kitanomine F1 or the free Beginner Zone."
  } elseif ($isBeg -and $rawWhy -match "Toomi" -and $rawWhy -match "Iimori") {
    $extraZh = "新手建議先由遠見（Toomi）及飯森（Iimori）斜面起步。"
    $extraEn = "Beginners and families should start on the Toomi and Iimori slopes."
  }

  if ($isEn) {
    $lead = if ($isBeg) { "Beginners can start on $($topRuns -join ', ')." } else { "Intermediate skiers can enjoy $($topRuns -join ', ')." }
    $parts = @($lead)
    if ($extraEn) { $parts += $extraEn }
    if ($ratio) { $parts += "$ratio." }
    return ($parts -join " ")
  }
  $lead = if ($isBeg) { "初級可以先滑 $($topRuns -join '、')。" } else { "中級推薦滑行 $($topRuns -join '、')。" }
  $out = $lead
  if ($extraZh) { $out += $extraZh }
  if ($ratio) { $out += "（$ratio）" }
  return $out
}

function Render-CardSlopeLines($e, $lang) {
  $isEn = ($lang -eq "en")
  $unlisted = if ($isEn) { "Official trail names not listed" } else { "官方未有列出雪道名" }
  $begRuns = @($e.officialBegRuns | Select-Object -First 3)
  $intRuns = @($e.officialIntRuns | Select-Object -First 3)
  $begTxt = if ($begRuns.Count -gt 0) { if ($isEn) { $begRuns -join ", " } else { $begRuns -join "、" } } else { $unlisted }
  $intTxt = if ($intRuns.Count -gt 0) { if ($isEn) { $intRuns -join ", " } else { $intRuns -join "、" } } else { $unlisted }
  $begTag = if ($isEn) {"Beginner"} else {"初級"}
  $intTag = if ($isEn) {"Intermediate"} else {"中級"}
  $begCls = if ($begRuns.Count -gt 0) { "" } else { " class=`"muted`"" }
  $intCls = if ($intRuns.Count -gt 0) { "" } else { " class=`"muted`"" }
  return "<div class=`"resort-card__runs`"><div class=`"resort-card__run-line`"><span class=`"resort-card__run-tag resort-card__run-tag--beg`">$begTag</span><span$begCls>$(Esc $begTxt)</span></div><div class=`"resort-card__run-line`"><span class=`"resort-card__run-tag resort-card__run-tag--int`">$intTag</span><span$intCls>$(Esc $intTxt)</span></div></div>"
}

function Render-CardFeatureBadges($e, $lang) {
  $isEn = ($lang -eq "en"); $b = @()
  if ($e.tohokuSlope) { $b += "<span class=`"badge badge--adv`">$(if ($isEn) {"Max $($e.tohokuSlope.maxSlope)°"} else {"最大坡度 $($e.tohokuSlope.maxSlope)°"})</span>" }
  if ($e.webcams.Count -gt 0 -or ($e.enriched_livecam_url -and $e.enriched_livecam_url.Trim() -ne "")) { $b += "<span class=`"badge badge--cam`">📹 Live Cam</span>" }
  if ($b.Count -eq 0) { return "" }
  return "<div class=`"resort-card__badges`">$($b -join '')</div>"
}

function Render-LevelBadges($e, $lang) {
  $isEn = ($lang -eq "en"); $b = @()
  if ($e.officialBegRuns.Count -gt 0 -or $e.beginnerRec) { $b += "<span class=`"badge badge--beg`">$(if ($isEn) {'Beginner Friendly'} else {'初級推薦'})</span>" }
  if ($e.officialIntRuns.Count -gt 0 -or $e.intermediateRec) { $b += "<span class=`"badge badge--int`">$(if ($isEn) {'Intermediate Friendly'} else {'中級推薦'})</span>" }
  if ($e.tohokuSlope) { $b += "<span class=`"badge badge--adv`">$(if ($isEn) {"Max $($e.tohokuSlope.maxSlope)°"} else {"最大坡度 $($e.tohokuSlope.maxSlope)°"})</span>" }
  if ($e.statuses.Count -gt 0 -or ($e.official_status_url -and $e.official_status_url.Trim() -ne "")) { $b += "<span class=`"badge badge--snow`">$(if ($isEn) {'Live Snow Link'} else {'官方雪況'})</span>" }
  if ($e.webcams.Count -gt 0 -or ($e.enriched_livecam_url -and $e.enriched_livecam_url.Trim() -ne "")) { $b += "<span class=`"badge badge--cam`">📹 Live Cam</span>" }
  if ($b.Count -eq 0) { return "" }
  return "<div class=`"resort-card__badges`">$($b -join '')</div>"
}

function Render-ReportBoard($lang, $slug = "", $resortName = "", $resortOptionsHtml = "") {
  $isEn = ($lang -eq "en")
  $hdr = if ($isEn) { if ($resortName) {"Skier Snow Reports · $resortName"} else {"Skier Live Snow Report Board"} } else { if ($resortName) {"雪友現場雪況回報 · $resortName"} else {"雪友現場雪況回報區"} }
  $lead = if ($isEn) {"At the resort right now? Share what the snow actually looks like (powder, groomed, icy, or no snow yet) to help other skiers plan."} else {"剛到雪場或正在滑雪？歡迎即時回報現場積雪狀況（粉雪、壓雪、偏硬或未有雪），幫其他雪友掌握最新實況。"}
  $resortField = if (-not $slug) {
    $lbl = if ($isEn) {"Ski Resort"} else {"雪場名稱"}
    $ph = if ($isEn) {"Select or type resort name..."} else {"輸入或選擇雪場名稱（例：二世谷、白馬八方尾根）"}
    "<label>$lbl<input type=`"text`" name=`"resort`" list=`"report-resort-list`" placeholder=`"$(Esc $ph)`" required /></label><datalist id=`"report-resort-list`">$resortOptionsHtml</datalist>"
  } else { "" }
  $condOpts = if ($isEn) {
    '<option value="powder">Powder Snow</option><option value="groomed">Good Groomed</option><option value="icy">Firm / Icy</option><option value="low">Low Snow</option><option value="none">No Snow Yet</option>'
  } else {
    '<option value="powder">粉雪充沛</option><option value="groomed">壓雪良好</option><option value="icy">偏硬結冰</option><option value="low">積雪偏薄</option><option value="none">尚未積雪</option>'
  }
  $note = if ($isEn) {"Note: Reports are currently saved only in your own browser (local storage) and are not visible to other skiers yet."} else {"注意：目前回報只會儲存在你自己這部瀏覽器內（本機暫存），其他雪友暫時看不到。"}
  return @"
<section class="report-board" data-report-board data-resort-slug="$(Esc $slug)" data-resort-name="$(Esc $resortName)">
  <span class="eyebrow">$(if ($isEn) {'Community Snow Check'} else {'雪友即時回報'})</span>
  <h3 class="text-xl font-semibold mt-1" style="margin:4px 0 6px">$(Esc $hdr)</h3>
  <p class="text-sm muted" style="margin:0 0 12px">$(Esc $lead)</p>
  <form class="report-form">
    $resortField
    <label>$(if ($isEn) {'Snow Condition'} else {'現場雪況'})<select name="cond">$condOpts</select></label>
    <label>$(if ($isEn) {'Est. Depth (cm, optional)'} else {'估計積雪深度（cm，可選）'})<input type="number" name="depth" min="0" max="600" placeholder="e.g. 120" /></label>
    <label>$(if ($isEn) {'Nickname (optional)'} else {'暱稱（可選）'})<input type="text" name="author" maxlength="30" placeholder="$(if ($isEn) {'Skier from HK'} else {'例：阿明 / 雪友'})" /></label>
    <label class="report-form__full">$(if ($isEn) {'What do you see on the slopes?'} else {'現場雪況補充（例如：山頂有粉雪、山腳未積雪、能見度等）'})<textarea name="note" rows="2" maxlength="300" required placeholder="$(if ($isEn) {'Share snow quality, open runs, or visibility...'} else {'分享今日實際見到的積雪、壓雪質素或開放雪道...'})"></textarea></label>
    <div class="report-form__full"><button type="submit" class="btn-primary">$(if ($isEn) {'Post Snow Report'} else {'發佈現場雪況回報'})</button></div>
  </form>
  <p class="text-xs muted mt-3" style="margin-bottom:0">$(Esc $note)</p>
  <div class="report-list"></div>
</section>
"@
}

function Render-LiveSnowWidget($e, $lang, $compact = $false) {
  if (-not (Has-ValidCoords $e)) { return "" }
  $isEn = ($lang -eq "en")
  $loading = if ($isEn) {"Loading..."} else {"載入中"}
  if ($compact) {
    $l1=if($isEn){"Temp"}else{"氣溫"}; $l2=if($isEn){"Depth"}else{"積雪"}; $l3=if($isEn){"Today"}else{"今日降雪"}; $l4=if($isEn){"7-Day"}else{"7日降雪"}
    return "<div class=`"snow-mini-metrics`" data-snow-lat=`"$($e.lat)`" data-snow-lon=`"$($e.lon)`"><div><span>$l1</span><b data-snow-temp>$loading</b></div><div><span>$l2</span><b data-snow-depth>$loading</b></div><div><span>$l3</span><b data-snow-fall>$loading</b></div><div><span>$l4</span><b data-snow-week>$loading</b></div></div>"
  }
  $hdr = if ($isEn) {"Live Mountain Weather &amp; Snowfall (Open-Meteo)"} else {"即時山區氣溫與落雪數據（Open-Meteo）"}
  $l1=if($isEn){"Temperature"}else{"目前氣溫"}; $l2=if($isEn){"Snow Depth"}else{"積雪深度"}; $l3=if($isEn){"Today Snowfall"}else{"今日降雪"}; $l4=if($isEn){"7-Day Snowfall"}else{"7日總降雪"}
  $note = if ($isEn) {"Live meteorological data for resort coordinates via Open-Meteo. Check the official resort link above for lift operations."} else {"依雪場座標透過 Open-Meteo 公開氣象介面即時更新；實際纜車開放請以上方官方雪況頁為準。"}
  return "<div class=`"snow-live-panel`" data-snow-lat=`"$($e.lat)`" data-snow-lon=`"$($e.lon)`"><div class=`"flex-between`"><b class=`"text-sm`">$hdr</b></div><div class=`"snow-live-grid`" style=`"grid-template-columns:repeat(4,minmax(0,1fr))`"><div class=`"snow-metric`"><span class=`"snow-metric__label`">$l1</span><span class=`"snow-metric__val`" data-snow-temp>$loading</span></div><div class=`"snow-metric`"><span class=`"snow-metric__label`">$l2</span><span class=`"snow-metric__val`" data-snow-depth>$loading</span></div><div class=`"snow-metric`"><span class=`"snow-metric__label`">$l3</span><span class=`"snow-metric__val`" data-snow-fall>$loading</span></div><div class=`"snow-metric`"><span class=`"snow-metric__label`">$l4</span><span class=`"snow-metric__val`" data-snow-week>$loading</span></div></div><p class=`"snow-live-note`">$note</p></div>"
}

function Render-SlopeGuide($lang) {
  if ($lang -eq "en") {
    return "<section class=`"slope-guide`"><span class=`"eyebrow`">Slope &amp; Gradient Guide</span><h2 class=`"text-xl font-semibold mt-1`" style=`"margin:4px 0 8px`">Beginner, Intermediate &amp; Advanced Slopes in Japan</h2><p class=`"text-sm muted`">Beginner runs typically average <strong>7°–10°</strong>, intermediate runs offer longer groomed cruisers, and steep advanced slopes reach <strong>33°–38°</strong>. Click any resort card below for live snow depth, trail maps, tickets, access, and lodging.</p></section>"
  }
  return "<section class=`"slope-guide`"><span class=`"eyebrow`">坡度與程度參考</span><h2 class=`"text-xl font-semibold mt-1`" style=`"margin:4px 0 8px`">如何按坡度選擇初級、中級、高級雪場</h2><p class=`"text-sm muted`">日本初級滑道多落於<strong>平均 7°–10°</strong>，中級道坡度較陡且路線較長，高級急坡最大斜度可達 <strong>33°–38°</strong>。點擊下方任何雪場卡片即可查看即時雪況、地圖、門票、交通與住宿。</p></section>"
}

function Render-Layout($title, $desc, $lang, $canonPath, $activeNav, $bodyHtml, $ogImage = "", $jsonLdOverride = "") {
  $isEn = ($lang -eq "en"); $htmlLang = if ($isEn) {"en"} else {"zh-Hant"}; $prefix = if ($isEn) {"/en"} else {""}
  $zhUrl = "$SiteBaseUrl$canonPath"; $enUrl = if ($canonPath -eq "/") {"$SiteBaseUrl/en/"} else {"$SiteBaseUrl/en$canonPath"}
  $canonAbs = if ($isEn) {$enUrl} else {$zhUrl}
  $ogImgRaw = if ($ogImage -and $ogImage.Trim() -ne "") { $ogImage.Trim() } else { "$SiteBaseUrl/images/hero/niseko-hirafu-mt-yotei.jpg" }
  $ogImgAbs = if ($ogImgRaw.StartsWith("http")) { $ogImgRaw } else { "$SiteBaseUrl$ogImgRaw" }
  $ogLocale = if ($isEn) {"en_US"} else {"zh_HK"}
  $snowCnt = if ($snowResortsSorted) { $snowResortsSorted.Count } else { 161 }
  $jsonLdScript = if ($jsonLdOverride -and $jsonLdOverride.Trim() -ne "") {
    "`n  <script type=`"application/ld+json`">$jsonLdOverride</script>"
  } elseif ($canonPath -eq "/" -or $canonPath -eq "/passes/" -or $canonPath -eq "/resorts/" -or $canonPath -eq "/snow/") {
    "`n  <script type=`"application/ld+json`">$(Build-SiteJsonLd $lang $canonPath $snowCnt)</script>"
  } else { "" }
  $brandName = if ($isEn) {"Yukimichi Japan"} else {"雪程日本"}
  $fullTitle = "$title｜$brandName"
  $navItems = if ($isEn) {
    @(@("Japan Ski Resorts","/en/resorts/"), @("Beginner","/en/levels/beginner/"), @("Intermediate","/en/levels/intermediate/"), @("Snow & Live Cams","/en/snow/"), @("Area Passes","/en/passes/"), @("Regions","/en/regions/"))
  } else {
    @(@("日本雪場","/resorts/"), @("初級","/levels/beginner/"), @("中級","/levels/intermediate/"), @("睇雪況 & Live Cam","/snow/"), @("區域通票","/passes/"), @("地區","/regions/"))
  }
  $navHtml = ($navItems | ForEach-Object { $cur = if ($activeNav -eq $_[1]) {' aria-current="page"'} else {""}; "<a href=`"$($_[1])`"$cur>$(Esc $_[0])</a>" }) -join ""
  $zhRel = $canonPath; $enRel = if ($canonPath -eq "/") {"/en/"} else {"/en$canonPath"}
  $langSwitch = if ($isEn) { "<div class=`"lang-switch`"><a href=`"$(Esc $zhRel)`" hreflang=`"zh-Hant`">繁中</a><span class=`"lang-current`">EN</span></div>" } else { "<div class=`"lang-switch`"><span class=`"lang-current`">繁中</span><a href=`"$(Esc $enRel)`" hreflang=`"en`">EN</a></div>" }
  $footerLinks = if ($isEn) { "<a href=`"/en/resorts/`">Japan Ski Resorts</a><a href=`"/en/snow/`">Snow Status</a><a href=`"/en/passes/`">Area Passes</a><a href=`"/en/sources/`">Sources &amp; Photo Credits</a>" } else { "<a href=`"/resorts/`">日本雪場</a><a href=`"/snow/`">睇雪況</a><a href=`"/passes/`">區域通票</a><a href=`"/sources/`">資料來源與圖片授權</a>" }
  $footerLead = if ($isEn) { "Bilingual Japan ski resort atlas with real mountain photos, Beginner / Intermediate / Advanced slopes, live snow status, trail maps, lift tickets, access, and lodging." } else { "專注日本滑雪場實景照片、初／中／高級坡度推薦，以及每個雪場的雪況、地圖、門票、交通與住宿官方入口。" }
  $footerDate = if ($isEn) { "Updated: $LastModDate (HKT). Lift operations, prices, and schedules change by season — always check official resort websites." } else { "更新日期：$LastModDate（香港時間 UTC+8）。營業狀態、票價與接駁班次隨雪季變動，請以各雪場官方公告為準。" }

  return @"
<!DOCTYPE html>
<html lang="$htmlLang">
<head>
  <!-- Google tag (GTM-MW2BQGHM) -->
  <script async src="https://www.googletagmanager.com/gtm.js?id=GTM-MW2BQGHM"></script>
  <script>
    window.dataLayer = window.dataLayer || [];
    function gtag(){dataLayer.push(arguments);}
    gtag('js', new Date());
    gtag('config', 'G-DSRLNBKLKN');
  </script>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+TC:wght@400;500;600;700&family=Noto+Serif+TC:wght@600;700&display=swap" />
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="google-site-verification" content="EvgDUlulxyGEvFQEnFJWmRX-XztRpxKreMt7hfT5-U4" />
  <meta name="msvalidate.01" content="B08AA78233B3C772997CA3DF5E7D315D" />
  <title>$(Esc $fullTitle)</title>
  <meta name="description" content="$(Esc $desc)" />
  <link rel="canonical" href="$(Esc $canonAbs)" />
  <link rel="alternate" hreflang="zh-Hant" href="$(Esc $zhUrl)" />
  <link rel="alternate" hreflang="en" href="$(Esc $enUrl)" />
  <link rel="alternate" hreflang="x-default" href="$(Esc $zhUrl)" />
  <meta property="og:type" content="website" />
  <meta property="og:title" content="$(Esc $fullTitle)" />
  <meta property="og:description" content="$(Esc $desc)" />
  <meta property="og:url" content="$(Esc $canonAbs)" />
  <meta property="og:image" content="$(Esc $ogImgAbs)" />
  <meta property="og:locale" content="$ogLocale" />
  <meta name="twitter:card" content="summary_large_image" />
  <link rel="stylesheet" href="/assets/styles.css" />$jsonLdScript
</head>
<body>
  <a class="skip-link" href="#main-content">$(if ($isEn) {'Skip to content'} else {'跳至主要內容'})</a>
  <header class="site-header">
    <div class="container site-header__inner">
      <a href="$prefix/" class="brand">$(Esc $brandName)</a>
      <nav class="site-nav" aria-label="$(if ($isEn) {'Main navigation'} else {'主要導覽'})">$navHtml</nav>
      $langSwitch
    </div>
  </header>
  <main id="main-content">
$bodyHtml
  </main>
  <footer class="site-footer">
    <div class="container">
      <div class="site-footer__top">
        <div><b>$(Esc $brandName)</b><p>$footerLead</p></div>
        <div class="site-footer__links">$footerLinks</div>
      </div>
      <p class="site-footer__date">$footerDate</p>
    </div>
  </footer>
  <script src="/assets/app.js" defer></script>
</body>
</html>
"@
}

function Render-PhotoCredit($p, $lang = "zh") {
  $auth = if ($lang -eq "en" -and (Has-CJK-Or-Kana $p.author)) { "Wikimedia Commons" } else { $p.author }
  if ($lang -eq "en") { return "<span class=`"photo-credit`">Photo: $(Esc $auth) · <a href=`"$(Esc $p.source)`" target=`"_blank`" rel=`"noreferrer`">$(Esc $p.sourceLabelEn)</a> · <a href=`"$(Esc $p.licenseUrl)`" target=`"_blank`" rel=`"noreferrer`">$(Esc $p.license)</a></span>" }
  return "<span class=`"photo-credit`">攝影：$(Esc $auth) · <a href=`"$(Esc $p.source)`" target=`"_blank`" rel=`"noreferrer`">$(Esc $p.sourceLabel)</a> · <a href=`"$(Esc $p.licenseUrl)`" target=`"_blank`" rel=`"noreferrer`">$(Esc $p.license)</a></span>"
}
function Render-PhotoFigure($p, $lang = "zh", $priority = $false) {
  $load = if ($priority) {'loading="eager" fetchpriority="high"'} else {'loading="lazy"'}
  $cap = if ($lang -eq "en") {$p.captionEn} else {$p.caption}; $note = if ($lang -eq "en") {$p.noteEn} else {$p.note}
  return "<figure class=`"photo-figure`"><img src=`"$(Esc $p.src)`" alt=`"$(Esc $cap)`" width=`"1200`" height=`"750`" $load decoding=`"async`" /><figcaption><span>$(Esc $cap)</span>$(if ($note) {'<span class="photo-note">' + (Esc $note) + '</span>'})$(Render-PhotoCredit $p $lang)</figcaption></figure>"
}

$PriceDisclaimerZh = "票價會因季節、日期、年齡區分與優惠活動而變動，購票前請以官方票務頁最新公告為準。"
$PriceDisclaimerEn = "Prices fluctuate by season, date, and age band — always recheck the official ticket page before booking."

function Get-PassMeta($pass, $lang) {
  $n = [string]$pass.name
  if ($lang -eq "en") {
    if ($n -match "Hakuba") { return @{ title="Hakuba Valley All-Mountain Day Pass (2026–27)"; cov="Covers 10 official Hakuba Valley member resorts."; notes="Official 1–10 day pass table." } }
    if ($n -match "Niseko") { return @{ title="Niseko United All Mountain Pass (2026–27)"; cov="Covers Grand Hirafu, HANAZONO, Niseko Village, Annupuri. <strong>Excludes Niseko Moiwa.</strong>"; notes="Official lift ticket &amp; season pass rates." } }
    if ($n -match "YUZAWA SNOW LINK") { return @{ title="YUZAWA SNOW LINK Three-Mountain Pass (2026–27)"; cov="<strong>ONLY</strong> Yuzawa Kogen, GALA Yuzawa, Ishiuchi Maruyama. <strong>Excludes Iwappara &amp; Kandatsu.</strong>"; notes="1-day Adult ¥10,300 / Child ¥6,500 (2026-12-24 to 2027-03-22)." } }
    return @{ title="Yuzawa &amp; Minami-Uonuma Common Lift Tickets (ELEVEN+)"; cov="ELEVEN+ covers 17 official resorts (incl. NASPA Ski Garden)."; notes="<strong>Important:</strong> Exchange-for-one-resort-1-day-ticket (or hour-pass), NOT unlimited same-day roaming." }
  }
  if ($n -match "Hakuba") { return @{ title="Hakuba Valley 全山共通券（2026–27）"; cov="覆蓋白馬山谷官方 10 個成員雪場。"; notes="2026–27 官方 1–10 日通票。" } }
  if ($n -match "Niseko") { return @{ title="Niseko United 全山共通券（2026–27）"; cov="覆蓋比羅夫、HANAZONO、Niseko Village、Annupuri 四場；<strong>不包括 Niseko Moiwa</strong>。"; notes="以官方價目表為準；另設全山季票。" } }
  if ($n -match "YUZAWA SNOW LINK") { return @{ title="YUZAWA SNOW LINK 三山共通券（2026–27）"; cov="<strong>只包括</strong>湯澤高原、GALA湯澤、石打丸山；<strong>不包括岩原、神立</strong>。"; notes="窗口 1 日成人 ¥10,300／兒童 ¥6,500；販售／使用 2026-12-24～2027-03-22。" } }
  return @{ title="湯澤・南魚沼共通纜車券（ELEVEN+ 等）"; cov="ELEVEN+ 涵蓋官方 17 場（含 NASPA 滑雪花園）。"; notes="<strong>重要說明：</strong>屬於「<strong>兌換其中一場一日券（或時數券）</strong>」，並非當日無限走遍所有山。" }
}

function Render-AreaPassCard($pass, $lang = "zh", $compact = $false) {
  $isEn = ($lang -eq "en"); $pm = Get-PassMeta $pass $lang
  $prices = @(); if ($pass.example_prices) { $prices = @($pass.example_prices | Where-Object { $t="$($_.ticket_type) $($_.notes) $($_.season)"; ($t -notmatch "SOLD OUT") -and (-not ($pass.name -match "ELEVEN" -and $_.ticket_type -match "早割" -and $_.notes -match "11月30日")) }) }
  $priceRows = ""
  if ($prices.Count -gt 0) {
    $disp = if ($compact) {
      if ($pass.name -match "Niseko") { @($prices | Where-Object { ($_.ticket_type -match "1日券|シーズン券|Season Pass") -and ($_.age_band -match "大人|Adult") } | Select-Object -First 6) }
      elseif ($pass.name -match "Hakuba") { @($prices | Where-Object { $_.ticket_type -match "^(1|2|3|5) day" } | Select-Object -First 6) }
      elseif ($pass.name -match "YUZAWA SNOW LINK") { @($prices | Where-Object { $_.ticket_type -match "1日券" } | Select-Object -First 6) }
      else { @($prices | Select-Object -First 6) }
    } else { @($prices | Select-Object -First 12) }
    if ($disp.Count -eq 0) { $disp = @($prices | Select-Object -First 6) }
    $rows = ($disp | ForEach-Object {
      $tt = Translate-TicketText $_.ticket_type $lang
      $ab = Translate-TicketText $_.age_band $lang
      $sn = Translate-TicketText "$($_.season) $($_.season_dates)".Trim() $lang
      if (-not $_.amount -and ($tt -match '備註|Notes' -or (-not $tt -and -not $ab))) { return "" }
      $amt = if ($_.amount) {"¥$([string]::Format('{0:N0}', [int]$_.amount)) $(Esc $_.currency)"} else {"—"}
      "<tr><td>$(Esc $tt)</td><td>$(Esc $ab)</td><td class=`"price-amount`">$amt</td><td class=`"text-xs muted`">$(Esc $sn)</td></tr>"
    }) -join ""
    $th = if ($isEn) {"<th>Ticket</th><th>Age</th><th>Price</th><th>Season</th>"} else {"<th>票種</th><th>年齡區</th><th>示例價</th><th>季節</th>"}
    $priceRows = "<div class=`"price-table-wrap`"><table class=`"price-table`"><thead><tr>$th</tr></thead><tbody>$rows</tbody></table></div>"
  }
  $covLinksHtml = ""
  if (-not $compact) {
    $covArr = @(); if ($pass.coverage) {$covArr += $pass.coverage}; if ($pass.coverage_eleven_plus) {$covArr += $pass.coverage_eleven_plus}
    if ($covArr.Count -gt 0) {
      $covPrefix = if ($isEn) {"/en"} else {""}
      $covLinks = ($covArr | ForEach-Object {
        $ck = $_.snowjapan_key
        $ce = if ($ck -and $entryByKey.ContainsKey($ck)) { $entryByKey[$ck] } else { $null }
        if ($ce -and $activeSlugSet.ContainsKey($ce.slug)) {
          $cName = Get-DisplayName $ce $lang
          "<a class=`"hero-pill`" href=`"$covPrefix/resorts/$(Esc $ce.slug)/`">$(Esc $cName)</a>"
        } else {
          $cFallback = if ($isEn) { $_.name_en } elseif ($_.name_zh_hant) { $_.name_zh_hant } else { $_.name_en }
          if ($cFallback) { "<span class=`"hero-pill`">$(Esc $cFallback)</span>" } else { "" }
        }
      }) -join ""
      if ($covLinks) {
        $covLbl = if ($isEn) {"Covered Ski Resorts"} else {"適用雪場直達入口"}
        $covLinksHtml = "<div class=`"mt-2`"><span class=`"eyebrow`">$covLbl</span><div class=`"flex-wrap mt-2`">$covLinks</div></div>"
      }
    }
  }
  return "<article class=`"card stack`"><div><span class=`"eyebrow`">$(if ($isEn) {'Official Area Pass'} else {'官方區域通票'})</span><h3 class=`"mt-1 text-xl font-semibold`">$(Esc $pm.title)</h3></div><p class=`"text-sm`">$($pm.cov)</p><p class=`"text-sm muted`">$($pm.notes)</p>$covLinksHtml$priceRows<p class=`"text-xs muted`">$(Esc $(if ($isEn) {$PriceDisclaimerEn} else {$PriceDisclaimerZh}))</p><div><a class=`"btn-outline`" href=`"$(Esc $pass.url)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Official Area Pass Page ↗'} else {'查看官方區域通票 ↗'})</a></div></article>"
}

# Partition photo-rich resorts (177 curated photo resorts; 301 photoless local hills pruned from output while directory.json remains archived)
$photoEntries = @()
foreach ($e in $directoryEntries) {
  $p = Get-ResortPhoto $e.slug $(if ($e.legacy) {$e.legacy.slug} else {""}) $e.key
  if ($p) { $photoEntries += $e }
}
$prioritySlugs = @("niseko-grand-hirafu","happo-one","furano","tsugaike","nozawa-onsen","zao-onsen","gala-yuzawa","rusutsu","appi-kogen","karuizawa-prince","akakura-onsen","inawashiro","tomamu","kiroro","naeba","kagura","ishiuchi-maruyama","hakuba-goryu","hakuba47","hakuba-iwatake","madarao","sugadaira-kogen")
$photoEntriesSorted = @(($prioritySlugs | ForEach-Object { $s=$_; $photoEntries | Where-Object { $_.slug -eq $s } }) + ($photoEntries | Where-Object { $prioritySlugs -notcontains $_.slug }))
$activeSlugSet = @{}; foreach ($pe in $photoEntriesSorted) { $activeSlugSet[$pe.slug] = $true }

# Clean orphan resort detail directories not in the 177 curated photo resorts
foreach ($resDirRel in @("resorts","en\resorts")) {
  $resDirFull = Join-Path $Root $resDirRel
  if (Test-Path $resDirFull) {
    Get-ChildItem -Path $resDirFull -Directory | ForEach-Object {
      if (-not $activeSlugSet.ContainsKey($_.Name)) { Remove-Item -Recurse -Force $_.FullName }
    }
  }
}

$regionOrder = @("北海道","東北","關東","信越","北陸","東海","甲信","近畿・西日本")
$presentRegions = @($regionOrder | Where-Object { $r=$_; $photoEntriesSorted | Where-Object { $_.region -eq $r } | Select-Object -First 1 })
$regionSlugMap = @{ "北海道"="hokkaido"; "東北"="tohoku"; "關東"="kanto"; "信越"="shinetsu"; "北陸"="hokuriku"; "東海"="tokai"; "甲信"="koshin"; "近畿・西日本"="kinki-west" }
$picks = @("niseko-grand-hirafu","happo-one","furano","tsugaike","nozawa-onsen","zao-onsen","gala-yuzawa","rusutsu","appi-kogen")
$snowResortsSorted = @($photoEntriesSorted | Where-Object { Has-ValidCoords $_ })

$RegionIntros = @{
  "hokkaido" = @{
    zh = "北海道雪季通常由 11 月下旬延續至翌年 5 月初，以乾爽輕盈的粉雪聞名，二世谷、富良野、留壽都及喜樂樂皆是熱門選擇。從新千歲機場出發可乘 JR 或直達雪場巴士前往各大雪區，無論想找寬闊新手緩坡或樹林粉雪都相當方便。"
    en = "Hokkaido's ski season typically runs from late November through early May and is famous for dry, featherlight powder across Niseko, Furano, Rusutsu, and Kiroro. Direct airport buses and JR trains from New Chitose Airport make both beginner-friendly resorts and powder bowls easy to reach."
  }
  "tohoku" = @{
    zh = "東北地區雪季約為 12 月上旬至 4 月上旬，藏王溫泉樹冰、安比高原寬闊壓雪道及夏油高原豪雪區各具特色。旅客可經東北新幹線抵達盛岡、仙台或山形後轉乘接駁巴士，人潮相對少而雪質穩定。"
    en = "Tohoku's ski season runs from early December to early April, featuring Zao Onsen's snow monsters, Appi Kogen's wide groomed cruisers, and Geto Kogen's deep snowfall. Reach the region via the Tohoku Shinkansen to Sendai, Morioka, or Yamagata with fewer lift queues."
  }
  "kanto" = @{
    zh = "關東地區（群馬、栃木為主）雪季多為 12 月中旬至 3 月下旬，主打東京圈當天或週末輕鬆往返，草津、萬座與丸沼高原海拔較高、雪質穩。從東京乘新幹線或高速公路巴士 2 至 3 小時即可抵達多個親子與初學者友善雪場。"
    en = "Kanto (Gunma and Tochigi) offers a December-to-March season ideal for quick weekend or day trips from Tokyo, with high-elevation snow at Kusatsu, Manza, and Marunuma Kogen. Shinkansen and highway buses from Tokyo reach many beginner and family resorts in 2–3 hours."
  }
  "shinetsu" = @{
    zh = "信越地區涵蓋長野與新潟兩大滑雪重鎮，雪季由 12 月上旬至 5 月黃金週，從越後湯澤新幹線直達的 GALA 湯澤、苗場，到白馬山谷及野澤溫泉一應俱全。新手與進階滑雪者亦可善用區域通票暢滑多座連峰雪場。"
    en = "Shinetsu spans Nagano and Niigata from early December through Golden Week in May, covering Shinkansen-connected Yuzawa resorts (GALA Yuzawa, Naeba) as well as Hakuba Valley and Nozawa Onsen. Multi-resort passes make it easy to link neighboring mountains."
  }
  "hokuriku" = @{
    zh = "北陸（富山、石川、福井）受日本海濕氣影響降雪量豐沛，雪季多為 12 月中旬至 3 月下旬，代表雪場包括立山山麓與福井和泉等。從金澤、富山或福井乘北陸新幹線與路線巴士即可前往，適合想體驗地道雪國氣氛的旅客。"
    en = "Hokuriku (Toyama, Ishikawa, and Fukui) receives abundant Sea of Japan snowfall from mid-December to late March. Accessible via the Hokuriku Shinkansen from Kanazawa, Toyama, or Fukui, its resorts offer uncrowded local slopes and authentic snow-country towns."
  }
  "tokai" = @{
    zh = "東海地區（岐阜、靜岡為主）雪季約為 12 月中旬至 3 月下旬，奧美濃高鷲 Snow Park、Dynaland 與富士山周邊雪場最受關東及名古屋旅客歡迎。從名古屋或東京駕車及搭乘巴士皆非常便利，初學者與公園玩家選擇眾多。"
    en = "Tokai (Gifu and Shizuoka) runs from mid-December through late March, led by Okumino's Takasu Snow Park & Dynaland and slopes near Mt. Fuji. Easy highway and bus access from Nagoya and Tokyo makes it a favorite for beginners and park riders."
  }
  "koshin" = @{
    zh = "甲信地區主要集中在山梨富士山與八岳周邊，雪季由 12 月至 3 月底，晴天率極高且擁有人造雪穩定供雪，適合新手首次體驗滑雪。從新宿乘中央線特急或高速巴士約 1.5 至 2 小時即達。"
    en = "Koshin (Yamanashi around Mt. Fuji and Yatsugatake) enjoys high sunshine rates and reliable snowmaking from December to late March. Just 1.5–2 hours from Shinjuku by train or highway bus, it is an easy choice for first-time skiers."
  }
  "kinki-west" = @{
    zh = "近畿・西日本（滋賀琵琶湖、兵庫神鍋、廣島與九州等）雪季一般為 12 月下旬至 3 月中旬，方便由大阪、京都、神戶或福岡當天來回。許多雪場設有寬闊初級緩坡與親子雪盆區，適合安排關西順道滑雪行程。"
    en = "Kinki & West Japan (Lake Biwa, Hyogo, Hiroshima, and Kyushu) operates from late December to mid-March with convenient day-trip access from Osaka, Kyoto, Kobe, and Fukuoka. Gentle beginner zones make these resorts ideal add-ons to a western Japan itinerary."
  }
  "niigata-joetsu" = @{
    zh = "新潟縣（越後湯澤、妙高、上越）雪季從 12 月上旬延續至 5 月，上越新幹線從東京僅約 70 分鐘即可直達越後湯澤站或 GALA 湯澤站，交通全日本最方便。區內初級緩坡、長距離林間道與粉雪名山齊備。"
    en = "Niigata (Echigo-Yuzawa, Myoko, and Joetsu) runs from early December to May and offers Japan's fastest Shinkansen access—about 70 minutes from Tokyo directly to Echigo-Yuzawa or GALA Yuzawa. The prefecture pairs gentle beginner slopes with deep Myoko powder."
  }
  "nagano" = @{
    zh = "長野縣匯聚白馬山谷 10 大雪場、志賀高原、野澤溫泉及輕井澤，雪季由 11 月下旬持續至 5 月初，曾舉辦冬奧而設施完善。經北陸新幹線至長野或輕井澤站即可轉乘雪場接駁車，初級至高級雪道選擇極為豐富。"
    en = "Nagano brings together Hakuba Valley's 10 member resorts, Shiga Kogen, Nozawa Onsen, and Karuizawa from late November to early May. Served by the Hokuriku Shinkansen to Nagano and Karuizawa stations, it delivers world-class terrain for every skill level."
  }
}

foreach ($lang in @("zh", "en")) {
  $isEn = ($lang -eq "en"); $outPrefix = if ($isEn) {"en\"} else {""}; $urlPrefix = if ($isEn) {"/en"} else {""}

  # --- 1. HOMEPAGE ---
  $pickCards = ($picks | ForEach-Object {
    $e = $entryBySlug[$_]; if (-not $e) { return "" }
    $p = Get-ResortPhoto $e.slug $(if ($e.legacy) {$e.legacy.slug} else {""}) $e.key
    $name = Get-DisplayName $e $lang; $regLbl = Format-RegionPref $e.region $e.prefecture $lang
    $slopeLines = Render-CardSlopeLines $e $lang
    $featBadges = Render-CardFeatureBadges $e $lang; $pr = $p.primary
    $cap = if ($isEn) {$pr.captionEn} else {$pr.caption}
    $ctaLbl = if ($isEn) {'Details →'} else {'詳情 →'}
    "<article class=`"resort-card`"><a class=`"resort-card__image-link`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/`"><img src=`"$(Esc $pr.src)`" alt=`"$(Esc $cap)`" width=`"640`" height=`"400`" loading=`"lazy`" decoding=`"async`" /></a><div class=`"resort-card__body`"><span class=`"eyebrow`">$(Esc $regLbl)</span><h3><a href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$(Esc $name)</a></h3>$slopeLines$featBadges<div class=`"resort-card__cta`"><a class=`"btn-outline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$ctaLbl</a></div></div></article>"
  }) -join "`n"

  $allRegLbl = if ($isEn) {"All Regions"} else {"全部地域"}; $allPrefLbl = if ($isEn) {"All Prefectures"} else {"全部都道府縣"}
  $regionOpts = (@($allRegLbl) + ($presentRegions | ForEach-Object { Reg-Label $_ $lang }) | ForEach-Object { "<option value=`"$(Esc $_)`">$(Esc $_)</option>" }) -join ""
  $lvlOpts = if ($isEn) {
    '<option value="all">All Skill Levels</option><option value="beginner">Beginner Friendly</option><option value="intermediate">Intermediate Friendly</option><option value="advanced">Steep Slopes (33°–38°)</option><option value="cam">With Live Cam</option><option value="status">Official Snow Status Link</option>'
  } else {
    '<option value="all">全部程度／雪場</option><option value="beginner">初級推薦</option><option value="intermediate">中級推薦</option><option value="advanced">急坡參考（33°–38°）</option><option value="cam">有 Live Cam 即時影像</option><option value="status">有官方雪況頁</option>'
  }
  $resortDatalistOpts = ($photoEntriesSorted | ForEach-Object { "<option value=`"$(Esc (Get-DisplayName $_ $lang))`"></option>" }) -join ""

  $homeFaqList = Get-SiteFaqs $lang $snowResortsSorted.Count
  $homeFaqHtml = ($homeFaqList | ForEach-Object { "<article class=`"card`"><h3 class=`"text-lg font-semibold`" style=`"margin:0 0 6px`">$(Esc $_.q)</h3><p class=`"text-sm muted`" style=`"margin:0`">$(Esc $_.a)</p></article>" }) -join ""
  $homeBody = @"
<section class="alpine-hero alpine-hero--home">
  <div class="alpine-hero__inner">
    <h1>$(if ($isEn) {'Japan Ski Resorts.<br />Slopes, Live Cams &amp; Snow Reports.'} else {'日本雪場實景圖鑑<br />一按篩選程度、睇雪況與 Live Cam'})</h1>
    <p class="alpine-hero__lead">$(if ($isEn) {'Pick your region and skill level right here — real mountain photos, Live Cams, snow depth, trail maps, lift tickets, access, and lodging under every resort.'} else {'在首頁直接按地區、初／中／高級程度或關鍵字篩選日本雪場；每個雪場內齊備即時雪況、Live Cam、地圖、門票、交通與住宿。'})</p>
    <form class="hero-finder" action="$urlPrefix/resorts/" method="get">
      <label>$(if ($isEn) {'Region'} else {'地區'})<select name="region">$regionOpts</select></label>
      <label>$(if ($isEn) {'Skill Level / Feature'} else {'滑雪程度／特色'})<select name="level">$lvlOpts</select></label>
      <label>$(if ($isEn) {'Keyword (optional)'} else {'雪場關鍵字（可選）'})<input type="search" name="q" placeholder="$(if ($isEn) {'e.g. Niseko, Hakuba, Gala...'} else {'例：白馬、二世谷、富良野、藏王...'})" /></label>
      <button type="submit">$(if ($isEn) {'Find Resorts'} else {'確定搜尋雪場'})</button>
    </form>
    <div class="hero-quick-links">
      <a class="hero-pill" href="$urlPrefix/resorts/?level=beginner">$(if ($isEn) {'Beginner (7°–10°)'} else {'初級緩坡（7°–10°）'})</a>
      <a class="hero-pill" href="$urlPrefix/resorts/?level=intermediate">$(if ($isEn) {'Intermediate Slopes'} else {'中級滑道'})</a>
      <a class="hero-pill" href="$urlPrefix/resorts/?level=advanced">$(if ($isEn) {'Advanced (up to 38°)'} else {'高級急坡（最高 38°）'})</a>
      <a class="hero-pill" href="$urlPrefix/resorts/?level=cam">$(if ($isEn) {'📹 Live Cam Resorts'} else {'📹 有 Live Cam 雪場'})</a>
      <a class="hero-pill" href="$urlPrefix/snow/">$(if ($isEn) {'Live Snow &amp; Reports'} else {'睇雪況 &amp; 雪友回報'})</a>
      <a class="hero-pill" href="$urlPrefix/passes/">$(if ($isEn) {'Official Area Passes'} else {'官方區域通票'})</a>
    </div>
    $(Render-PhotoCredit $photos.yotei $lang)
  </div>
</section>
<div class="container py-8 stack-lg">
  <section>
    <div class="flex-between mb-4">
      <h2 class="section-heading-light" style="margin:0">$(if ($isEn) {'Featured Japan Ski Resorts'} else {'精選日本雪場'})</h2>
      <a class="hero-pill" href="$urlPrefix/resorts/">$(if ($isEn) {"Browse all $($photoEntriesSorted.Count) photo resorts →"} else {"瀏覽全部 $($photoEntriesSorted.Count) 個實景雪場 →"})</a>
    </div>
    <div class="resort-grid">$pickCards</div>
  </section>
  <section class="glass-panel">
    <div class="section-block" style="margin-top:0">
      <h2>$(if ($isEn) {'Explore by Region'} else {'按地域探索日本雪場'})</h2>
      <div class="grid-3">
        $(($presentRegions | ForEach-Object { $r=$_; $cnt=($photoEntriesSorted | Where-Object {$_.region -eq $r}).Count; "<a class=`"card`" href=`"$urlPrefix/regions/$($regionSlugMap[$r])/`"><span class=`"eyebrow`">$cnt $(if ($isEn) {'resorts'} else {'場'})</span><b class=`"block mt-1 text-lg`">$(Esc (Reg-Label $r $lang))</b></a>" }) -join "")
      </div>
    </div>
  </section>
  <section class="glass-panel" id="faq">
    <div class="section-block" style="margin-top:0">
      <h2>$(if ($isEn) {'Frequently Asked Questions'} else {'常見問題'})</h2>
      <div class="stack">
        $homeFaqHtml
      </div>
    </div>
  </section>
</div>
"@
  Write-Html "${outPrefix}index.html" (Render-Layout $(if ($isEn) {"Japan Ski Resorts｜Slopes, Snow & Official Guides"} else {"日本雪場圖鑑｜坡度、雪況、門票、交通與住宿"}) $(if ($isEn) {"Japan ski resorts with real photos, Beginner/Intermediate/Advanced slope gradients, live snow status, trail maps, tickets, access and lodging."} else {"日本雪場實景照片、初／中／高級坡度建議、即時雪況、地圖、門票、交通與住宿。"}) $lang "/" "$urlPrefix/" $homeBody)

  # --- 2. JAPAN SKI RESORTS DIRECTORY (+ Explicit Apply/Reset Form + Live Cam Filter) ---
  $allPrefs = @($photoEntriesSorted | ForEach-Object { Pref-Label $_.prefecture $lang } | Sort-Object -Unique)
  $prefOpts = (@($allPrefLbl) + $allPrefs | ForEach-Object { "<option value=`"$(Esc $_)`">$(Esc $_)</option>" }) -join ""

  $quickPillsHtml = if ($isEn) {
    '<div class="quick-pills"><button type="button" class="quick-pill is-active" data-quick-level="all" data-quick-region="All Regions">All</button><button type="button" class="quick-pill" data-quick-level="beginner" data-quick-region="All Regions">Beginner</button><button type="button" class="quick-pill" data-quick-level="intermediate" data-quick-region="All Regions">Intermediate</button><button type="button" class="quick-pill" data-quick-level="advanced" data-quick-region="All Regions">Advanced Steep</button><button type="button" class="quick-pill" data-quick-level="cam" data-quick-region="All Regions">📹 Live Cam</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="Hokkaido">Hokkaido</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="Shinetsu">Nagano &amp; Niigata</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="Tohoku">Tohoku</button></div>'
  } else {
    '<div class="quick-pills"><button type="button" class="quick-pill is-active" data-quick-level="all" data-quick-region="全部地域">全部雪場</button><button type="button" class="quick-pill" data-quick-level="beginner" data-quick-region="全部地域">初級推薦</button><button type="button" class="quick-pill" data-quick-level="intermediate" data-quick-region="全部地域">中級推薦</button><button type="button" class="quick-pill" data-quick-level="advanced" data-quick-region="全部地域">高級急坡</button><button type="button" class="quick-pill" data-quick-level="cam" data-quick-region="全部地域">📹 有 Live Cam</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="北海道">北海道</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="信越">長野／新潟</button><button type="button" class="quick-pill" data-quick-level="all" data-quick-region="東北">東北</button></div>'
  }

  $sbCards = [System.Text.StringBuilder]::new()
  foreach ($e in $photoEntriesSorted) {
    $p = Get-ResortPhoto $e.slug $(if ($e.legacy) {$e.legacy.slug} else {""}) $e.key
    $name = Get-DisplayName $e $lang; $regLbl = Reg-Label $e.region $lang; $prefLbl = Pref-Label $e.prefecture $lang; $regPrefLbl = Format-RegionPref $e.region $e.prefecture $lang
    $hasStatus = ($e.statuses.Count -gt 0) -or ($e.official_status_url -and $e.official_status_url.Trim() -ne "")
    $hasCam = ($e.webcams.Count -gt 0) -or ($e.enriched_livecam_url -and $e.enriched_livecam_url.Trim() -ne "")
    $searchKey = ("$($e.name_en) $(Get-ZhName $e) $regLbl $prefLbl $($e.slug)").ToLowerInvariant()
    $imgBlock = "<a class=`"resort-card__image-link`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/`"><img src=`"$(Esc $p.primary.src)`" alt=`"$(Esc $(if ($isEn) {$p.primary.captionEn} else {$p.primary.alt}))`" width=`"640`" height=`"400`" loading=`"lazy`" decoding=`"async`" /></a>"
    $slopeLines = Render-CardSlopeLines $e $lang
    $featBadges = Render-CardFeatureBadges $e $lang
    $ctaLbl = if ($isEn) {'Details →'} else {'詳情 →'}
    [void]$sbCards.Append("<article class=`"resort-card`" data-region=`"$(Esc $regLbl)`" data-pref=`"$(Esc $prefLbl)`" data-search=`"$(Esc $searchKey)`" data-beg=`"$(if ($e.officialBegRuns.Count -gt 0 -or $e.beginnerRec) {'1'} else {'0'})`" data-int=`"$(if ($e.officialIntRuns.Count -gt 0 -or $e.intermediateRec) {'1'} else {'0'})`" data-adv=`"$(if ($e.tohokuSlope) {'1'} else {'0'})`" data-photo=`"1`" data-status=`"$(if ($hasStatus) {'1'} else {'0'})`" data-cam=`"$(if ($hasCam) {'1'} else {'0'})`">$imgBlock<div class=`"resort-card__body`"><span class=`"eyebrow`">$(Esc $regPrefLbl)</span><h3><a href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$(Esc $name)</a></h3>$slopeLines$featBadges<div class=`"resort-card__cta`"><a class=`"btn-outline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$ctaLbl</a></div></div></article>")
  }

  $countTpl = if ($isEn) {"Showing {shown} / {total} Japan ski resorts with photos"} else {"顯示 {shown} / {total} 個精選實景日本雪場"}
  $resortsBody = @"
<section class="page-intro"><div class="container"><span class="eyebrow">$(if ($isEn) {'Japan Ski Atlas'} else {'日本滑雪場總覽'})</span><h1>$(if ($isEn) {"Japan Ski Resorts ($($photoEntriesSorted.Count) Photo Resorts)"} else {"日本滑雪場總覽（$($photoEntriesSorted.Count) 個實景雪場）"})</h1><p>$(if ($isEn) {'Results update automatically as you pick a skill level, region, or keyword. Cards highlight recommended beginner and intermediate runs — click Details for snow, maps, tickets, access, and lodging.'} else {'揀選程度、地區或輸入關鍵字即自動顯示結果。每張卡片直接列出適合初級與中級的雪道名，點擊「詳情」即可查看雪況、地圖、門票、交通與住宿。'})</p></div></section>
<div class="container py-6" data-directory-browser data-all-region="$(Esc $allRegLbl)" data-all-pref="$(Esc $allPrefLbl)" data-count-tpl="$(Esc $countTpl)">
  <form id="filter-form" class="filters">
    <label for="filter-search">$(if ($isEn) {'Search Resort'} else {'搜尋日本雪場'})<input id="filter-search" type="search" placeholder="$(if ($isEn) {'e.g. Niseko, Hakuba, Zao...'} else {'例：白馬、二世谷、藏王、富良野...'})" /></label>
    <label for="filter-level">$(if ($isEn) {'Skill Level / Feature'} else {'適合程度／特色'})<select id="filter-level">$lvlOpts</select></label>
    <label for="filter-region">$(if ($isEn) {'Region'} else {'地域'})<select id="filter-region">$regionOpts</select></label>
    <label for="filter-pref">$(if ($isEn) {'Prefecture'} else {'都道府縣'})<select id="filter-pref">$prefOpts</select></label>
    <div class="filter-actions">
      <button type="button" id="filter-reset" class="btn-reset">$(if ($isEn) {'Reset Filters'} else {'重設條件'})</button>
    </div>
  </form>
  $quickPillsHtml
  <p id="filter-count" class="my-5 text-sm" style="color:#fff;font-weight:600">$(if ($isEn) {"Showing $($photoEntriesSorted.Count) / $($photoEntriesSorted.Count) Japan ski resorts with photos"} else {"顯示 $($photoEntriesSorted.Count) / $($photoEntriesSorted.Count) 個精選實景日本雪場"})</p>
  <div id="filter-empty" class="filter-empty mt-6" hidden>
    <p class="text-lg font-semibold" style="margin:0 0 8px">$(if ($isEn) {'No ski resorts match your current filter.'} else {'暫時找不到符合目前篩選條件的雪場。'})</p>
    <p class="text-sm muted" style="margin:0 0 14px">$(if ($isEn) {'Try clearing the keyword or resetting your skill level / region selection.'} else {'建議清空關鍵字或按下方按鈕重設程度與地區條件。'})</p>
    <button type="button" id="empty-reset-btn" class="btn-primary">$(if ($isEn) {'Reset All Filters'} else {'重設全部篩選條件'})</button>
  </div>
  <div class="resort-grid">$($sbCards.ToString())</div>
</div>
"@
  $resTitle = if ($isEn) {"Japan Ski Resorts ($($photoEntriesSorted.Count) Resorts)｜Slopes, Snow & Live Cams"} else {"日本滑雪場總覽（$($photoEntriesSorted.Count) 場）｜初級／中級雪道、即時雪況與 Live Cam"}
  $resDesc = if ($isEn) {"Filter $($photoEntriesSorted.Count) curated Japan ski resorts by region, beginner/intermediate runs, steep slopes, and Live Cams with official trail maps, lift tickets, access, and lodging."} else {"瀏覽日本 $($photoEntriesSorted.Count) 個精選實景日本滑雪場，按北海道、長野、新潟、東北等地區及初級／中級程度與 Live Cam 即時篩選，查看官方雪道名稱、雪況、門票與交通。"}
  Write-Html "${outPrefix}resorts\index.html" (Render-Layout $resTitle $resDesc $lang "/resorts/" "$urlPrefix/resorts/" $resortsBody)

  # --- 3. ALL 177 CURATED PHOTO RESORT DETAIL PAGES ---
  foreach ($e in $photoEntriesSorted) {
    $name = Get-DisplayName $e $lang; $regLbl = Reg-Label $e.region $lang; $prefLbl = Pref-Label $e.prefecture $lang; $regPrefLbl = Format-RegionPref $e.region $e.prefecture $lang
    $p = Get-ResortPhoto $e.slug $(if ($e.legacy) {$e.legacy.slug} else {""}) $e.key
    $siteUrl = if ($e.official_website) {$e.official_website} else {""}
    $fallbackUrl = if ($siteUrl) {$siteUrl} else {$e.snowjapan_url}
    $fallbackLabelZh = if ($siteUrl) {"前往雪場官方網站 ↗"} else {"查看 SnowJapan 雪場專頁 ↗"}
    $fallbackLabelEn = if ($siteUrl) {"Visit Official Resort Website ↗"} else {"View SnowJapan Resort Page ↗"}
    $validCoords = Has-ValidCoords $e; $badges = Render-LevelBadges $e $lang

    $galleryHtml = if ($p) {
      $secHtml = if ($p.secondary) { Render-PhotoFigure $p.secondary $lang $false } else { "" }
      "<div class=`"resort-detail-gallery mb-5`">$(Render-PhotoFigure $p.primary $lang $true)$secHtml</div>"
    } else { "" }

    $statusItems = @($e.statuses | Where-Object { $_.url -and ([string]$_.http_status -notmatch "^404") })
    $primaryStatusUrl = if ($statusItems.Count -gt 0) {$statusItems[0].url} elseif ($e.official_status_url) {$e.official_status_url} else {""}
    $statusHtml = if ($primaryStatusUrl) { "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $primaryStatusUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Official Snow &amp; Lift Status ↗'} else {'查看官方雪況與纜車運作 ↗'})</a></div>" } else { "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $fallbackUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {if ($siteUrl) {'Check Snow Status on Official Website ↗'} else {$fallbackLabelEn}} else {if ($siteUrl) {'前往官方網站查即時雪況 ↗'} else {$fallbackLabelZh}})</a></div>" }
    $camUrls = @(); $camSeen = @{}
    foreach ($wc in $e.webcams) {
      $u = Normalize-ExternalUrl $(if ($wc.livestream_url) {$wc.livestream_url} else {$wc.url})
      $uk = $u.TrimEnd('/')
      if ($u -and -not $camSeen.ContainsKey($uk)) { $camSeen[$uk] = $true; $camUrls += $u }
    }
    if ($e.enriched_livecam_url) {
      $eu = Normalize-ExternalUrl $e.enriched_livecam_url
      $euk = $eu.TrimEnd('/')
      if ($eu -and -not $camSeen.ContainsKey($euk)) { $camSeen[$euk] = $true; $camUrls += $eu }
    }
    $camHtml = if ($camUrls.Count -gt 0) { "<div class=`"flex-wrap mt-3`">" + (($camUrls | ForEach-Object { "<a class=`"btn-outline`" href=`"$(Esc $_)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'📹 Official Live Cam ↗'} else {'📹 開啟官方 Live Cam 即時影像 ↗'})</a>" }) -join "") + "</div>" } else { "" }
    $liveSnowHtml = Render-LiveSnowWidget $e $lang $false
    $resortReportHtml = Render-ReportBoard $lang $e.slug $name ""

    $mapItems = @($e.maps | Where-Object { ($_.map_url -or $_.url) -and ([string]$_.http_status -notmatch "^404") })
    $primaryMapUrl = if ($mapItems.Count -gt 0) {if ($mapItems[0].map_url) {$mapItems[0].map_url} else {$mapItems[0].url}} elseif ($e.official_map_url) {$e.official_map_url} else {""}
    $primaryMapType = if ($mapItems.Count -gt 0) {$mapItems[0].map_type} else {$e.official_map_type}
    $mapOfficialHtml = if ($primaryMapUrl) { $btn = if ($isEn) {if ($primaryMapType -match "pdf") {"Open Official Trail Map (PDF) ↗"} else {"View Official Trail Map ↗"}} else {if ($primaryMapType -match "pdf") {"開啟官方雪道地圖（PDF）↗"} else {"查看官方雪道地圖 ↗"}}; "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $primaryMapUrl)`" target=`"_blank`" rel=`"noreferrer`">$btn</a></div>" } else { "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $fallbackUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {if ($siteUrl) {'Check Trail Map on Official Website ↗'} else {$fallbackLabelEn}} else {if ($siteUrl) {'前往官方網站查雪道地圖 ↗'} else {$fallbackLabelZh}})</a></div>" }
    $osmHtml = if ($validCoords) { $lat=$e.lat; $lon=$e.lon; $osmLink="https://www.openstreetmap.org/?mlat=$lat&mlon=$lon#map=13/$lat/$lon"; $osmSnow="https://www.opensnowmap.org/embed.html?lat=$lat&lon=$lon&zoom=12"; "<div class=`"mt-4`"><iframe title=`"$(Esc $name) OpenSnowMap`" class=`"map-frame`" src=`"$(Esc $osmSnow)`" loading=`"lazy`" referrerpolicy=`"no-referrer-when-downgrade`"></iframe><p class=`"mt-2 text-xs muted`">© <a class=`"underline`" href=`"https://www.openstreetmap.org/copyright`" target=`"_blank`" rel=`"noreferrer`">OpenStreetMap</a> (ODbL) · <a class=`"underline`" href=`"https://www.opensnowmap.org/`" target=`"_blank`" rel=`"noreferrer`">OpenSnowMap</a> (CC BY-SA) · <a class=`"underline`" href=`"$(Esc $osmLink)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Open Map ↗'} else {'另開開放街圖 ↗'})</a></p></div>" } else { "" }

    $ticketItems = @($e.tickets | Where-Object { $_.url -and ([string]$_.http_status -notmatch "^404") })
    $primaryTicketUrl = if ($ticketItems.Count -gt 0) {$ticketItems[0].url} elseif ($e.official_ticket_url) {$e.official_ticket_url} else {""}
    $examplePrices = @(); foreach ($ti in $ticketItems) { if ($ti.example_prices -and $ti.example_prices.Count -gt 0) {$examplePrices+=$ti.example_prices} }
    $ticketHtml = if ($primaryTicketUrl) {
      $priceBlock = if ($examplePrices.Count -gt 0) {
        $rows = (@($examplePrices | Select-Object -First 12) | ForEach-Object {
          $tt = Translate-TicketText $_.ticket_type $lang; $ab = Translate-TicketText $_.age_band $lang; $sn = Translate-TicketText "$($_.season) $($_.season_dates)".Trim() $lang
          if (-not $_.amount -and ($tt -match '備註|Notes' -or (-not $tt -and -not $ab))) { return "" }
          $amt = if ($_.amount) {"¥$([string]::Format('{0:N0}',[int]$_.amount)) $(Esc $_.currency)"} else {"—"}
          "<tr><td>$(Esc $tt)</td><td>$(Esc $ab)</td><td class=`"price-amount`">$amt</td><td class=`"text-xs muted`">$(Esc $sn)</td></tr>"
        }) -join ""
        $th = if ($isEn) {"<th>Ticket</th><th>Age</th><th>Price</th><th>Season</th>"} else {"<th>票種</th><th>年齡區</th><th>金額</th><th>季節</th>"}
        "<div class=`"price-table-wrap`"><table class=`"price-table`"><thead><tr>$th</tr></thead><tbody>$rows</tbody></table></div><p class=`"mt-2 text-xs muted`">$(Esc $(if ($isEn) {$PriceDisclaimerEn} else {$PriceDisclaimerZh}))</p>"
      } else { "" }
      "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $primaryTicketUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Official Lift Tickets &amp; Prices ↗'} else {'查看官方門票與價錢 ↗'})</a>$priceBlock</div>"
    } else { "<div class=`"card`"><a class=`"btn-primary`" href=`"$(Esc $fallbackUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {if ($siteUrl) {'Check Lift Tickets on Official Website ↗'} else {$fallbackLabelEn}} else {if ($siteUrl) {'前往官方網站查門票價錢 ↗'} else {$fallbackLabelZh}})</a></div>" }
    $areaPassHtml = if ($e.areaPasses.Count -gt 0) { "<div class=`"mt-4 stack`"><h3 class=`"text-lg font-semibold`">$(if ($isEn) {'Applicable Official Area Passes'} else {'適用官方區域通票'})</h3>$(($e.areaPasses | ForEach-Object { Render-AreaPassCard $_ $lang $true }) -join '')</div>" } else { "" }

    $accessText = if (-not $isEn -and $e.legacy -and $e.legacy.access) { ([regex]::Replace(($e.legacy.access -replace "待確認","以官方最新班次為準"), '[\u3040-\u309F\u30A0-\u30FF]+', '')) } else { "" }
    $accessUrl = if ($e.enriched_access_url) {$e.enriched_access_url} else {$fallbackUrl}
    $accessBtnLbl = if ($e.enriched_access_url) { if ($isEn) {'Official Access &amp; Shuttle Guide ↗'} else {'查看官方交通與接駁指南 ↗'} } else { if ($isEn) {if ($siteUrl) {'Check Access on Official Website ↗'} else {$fallbackLabelEn}} else {if ($siteUrl) {'前往官方網站查交通方式 ↗'} else {$fallbackLabelZh}} }
    $gmapDir = if ($validCoords) { "<a class=`"btn-outline`" href=`"https://www.google.com/maps/dir/?api=1&amp;destination=$($e.lat),$($e.lon)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Google Maps Directions ↗'} else {'Google Maps 路線導航 ↗'})</a>" } else { "" }
    $accessHtml = "<div class=`"card`">$(if ($accessText) {'<p class="text-sm mb-3">' + (Esc $accessText) + '</p>'})<div class=`"flex-wrap`"><a class=`"btn-primary`" href=`"$(Esc $accessUrl)`" target=`"_blank`" rel=`"noreferrer`">$accessBtnLbl</a>$gmapDir</div></div>"

    $lodgeUrl = if ($e.lodging.Count -gt 0) {if ($e.lodging[0].url) {$e.lodging[0].url} else {$e.lodging[0].source_url}} elseif ($e.enriched_lodging_url) {$e.enriched_lodging_url} else {$fallbackUrl}
    $hasDedicatedLodge = ($e.lodging.Count -gt 0) -or ($e.enriched_lodging_url -ne "")
    $lodgeBtnLbl = if ($hasDedicatedLodge) { if ($isEn) {'Official Resort Lodging &amp; Hotels ↗'} else {'查看官方住宿與酒店資訊 ↗'} } else { if ($isEn) {if ($siteUrl) {'Check Lodging on Official Website ↗'} else {$fallbackLabelEn}} else {if ($siteUrl) {'前往官方網站查住宿 ↗'} else {$fallbackLabelZh}} }
    $gmapHotel = if ($validCoords) { "<a class=`"btn-outline`" href=`"https://www.google.com/maps/search/hotels+near+$($e.lat),$($e.lon)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Nearby Hotels on Google Maps ↗'} else {'Google Maps 搜尋周邊住宿 ↗'})</a>" } else { "" }
    $lodgingHtml = "<div class=`"card`"><div class=`"flex-wrap`"><a class=`"btn-primary`" href=`"$(Esc $lodgeUrl)`" target=`"_blank`" rel=`"noreferrer`">$lodgeBtnLbl</a>$gmapHotel</div></div>"

    $slopeItems = @()
    foreach ($pair in @(@("初級","Beginner","beginner",$e.officialBegRuns,$e.beginnerRec), @("中級","Intermediate","intermediate",$e.officialIntRuns,$e.intermediateRec))) {
      $lbl = if ($isEn) {$pair[1]} else {$pair[0]}
      $lvlKey = $pair[2]; $runList = @($pair[3]); $rec = $pair[4]
      $summaryTxt = Format-EntrySlopeSentence $e $lang $lvlKey
      $runChips = ""
      if ($runList.Count -gt 0) {
        $slopeByRun = @{}
        if ($rec -and $rec.named_runs) {
          foreach ($nr in @($rec.named_runs)) {
            $cn = Clean-RunName $nr $lang; $sl = Get-RunSlope $nr $lang
            if ($cn -and $sl) { $slopeByRun[$cn] = $sl }
          }
        }
        $runChips = "<ul class=`"mt-2 text-sm`">" + (($runList | ForEach-Object {
          $sl = if ($slopeByRun.ContainsKey($_)) { $slopeByRun[$_] } else { "" }
          "<li><b>$(Esc $_)</b>$(if ($sl) {' <span class="slope-badge">' + (Esc $sl) + '</span>'})</li>"
        }) -join "") + "</ul>"
      }
      $slopeItems += "<article class=`"card`"><span class=`"eyebrow`">$(if ($isEn) {"$lbl Runs"} else {"${lbl}雪道"})</span><p class=`"mt-1 text-sm`">$(Esc $summaryTxt)</p>$runChips</article>"
    }
    if ($e.tohokuSlope) { $ts=$e.tohokuSlope; $slopeItems += "<div class=`"card`"><span class=`"eyebrow`">$(if ($isEn) {'Official Slope Stats'} else {'官方坡度數據'})</span><p class=`"mt-1 text-sm`"><strong>$(if ($isEn) {"Max $($ts.maxSlope)°"} else {"最大坡度 $($ts.maxSlope)°"})</strong> · $($ts.courses) $(if ($isEn) {'courses'} else {'條雪道'}) · $($ts.longestM)m</p></div>" }
    $slopeSection = "<section class=`"section-block`" id=`"slopes`"><h2>$(if ($isEn) {'Suitable Skill Levels &amp; Slopes'} else {'適合程度與滑道坡度'})</h2><div class=`"stack`">$($slopeItems -join '')</div></section>"
    $slopesJumpLink = "<a href=`"#slopes`">$(if ($isEn) {'Slopes'} else {'適合滑道'})</a>"
    $resortReportSummary = if ($isEn) { "Skier Snow Report Board · $name (Click to expand — saved locally in your browser only)" } else { "雪友現場雪況回報區 · $name（按此展開，僅儲存於本機瀏覽器）" }
    $resortReportBox = "<section class=`"section-block`" id=`"reports`"><details class=`"details-box`"><summary>$(Esc $resortReportSummary)</summary><div class=`"details-box__body`">$resortReportHtml</div></details></section>"

    $regSlug = $regionSlugMap[$e.region]
    $crumb = "<nav class=`"breadcrumb`" aria-label=`"Breadcrumb`"><a href=`"$urlPrefix/`">$(if ($isEn) {'Home'} else {'首頁'})</a><span class=`"sep`">/</span><a href=`"$urlPrefix/resorts/`">$(if ($isEn) {'Japan Ski Resorts'} else {'日本滑雪場'})</a><span class=`"sep`">/</span><a href=`"$urlPrefix/regions/$regSlug/`">$(Esc $regLbl)</a><span class=`"sep`">/</span><span>$(Esc $name)</span></nav>"
    $sameRegResorts = @($photoEntriesSorted | Where-Object { $_.region -eq $e.region -and $_.slug -ne $e.slug } | Select-Object -First 4)
    $sameRegCards = ($sameRegResorts | ForEach-Object {
      $re = $_; $rp = Get-ResortPhoto $re.slug $(if ($re.legacy) {$re.legacy.slug} else {""}) $re.key
      $rName = Get-DisplayName $re $lang; $rRegPref = Format-RegionPref $re.region $re.prefecture $lang
      $rCap = if ($isEn) {$rp.primary.captionEn} else {$rp.primary.alt}
      "<article class=`"resort-card`"><a class=`"resort-card__image-link`" href=`"$urlPrefix/resorts/$(Esc $re.slug)/`"><img src=`"$(Esc $rp.primary.src)`" alt=`"$(Esc $rCap)`" width=`"640`" height=`"400`" loading=`"lazy`" decoding=`"async`" /></a><div class=`"resort-card__body`"><span class=`"eyebrow`">$(Esc $rRegPref)</span><h3><a href=`"$urlPrefix/resorts/$(Esc $re.slug)/`">$(Esc $rName)</a></h3>$(Render-CardSlopeLines $re $lang)<div class=`"resort-card__cta`"><a class=`"btn-outline`" href=`"$urlPrefix/resorts/$(Esc $re.slug)/`">$(if ($isEn) {'Details →'} else {'詳情 →'})</a></div></div></article>"
    }) -join ""
    $sameRegHtml = if ($sameRegCards) {
      "<section class=`"section-block`" id=`"related-resorts`"><h2>$(if ($isEn) {"More Ski Resorts in $regLbl"} else {"同地區其他精選日本滑雪場"})</h2><div class=`"grid-2`">$sameRegCards</div></section>"
    } else { "" }
    $ctxLinks = @()
    if ($e.officialBegRuns.Count -gt 0) { $ctxLinks += "<a class=`"underline`" href=`"$urlPrefix/levels/beginner/`">$(if ($isEn) {'Beginner Japan Ski Resorts'} else {'初級日本滑雪場推薦'})</a>" }
    if ($e.officialIntRuns.Count -gt 0) { $ctxLinks += "<a class=`"underline`" href=`"$urlPrefix/levels/intermediate/`">$(if ($isEn) {'Intermediate Japan Ski Resorts'} else {'中級日本滑雪場推薦'})</a>" }
    $ctxLinks += "<a class=`"underline`" href=`"$urlPrefix/regions/$regSlug/`">$(if ($isEn) {"All $regLbl Ski Resorts"} else {"${regLbl}雪場總覽"})</a>"
    $ctxLinks += "<a class=`"underline`" href=`"$urlPrefix/snow/`">$(if ($isEn) {'Snow Status Hub'} else {'睇雪況 &amp; Live Cam'})</a>"
    if ($e.areaPasses.Count -gt 0) { $ctxLinks += "<a class=`"underline`" href=`"$urlPrefix/passes/`">$(if ($isEn) {'Official Area Passes'} else {'適用官方區域通票'})</a>" }
    $ctxLinksHtml = "<p class=`"mt-4 text-sm flex-wrap`">$($ctxLinks -join ' · ')</p>"
    $detailBody = @"
<section class="page-intro">
  <div class="container--narrow">
    $crumb
    <span class="eyebrow">$(Esc $regPrefLbl)</span>
    <h1>$(Esc $name)</h1>
    $badges
    <nav class="detail-jump-nav" aria-label="Jump to section">
      $slopesJumpLink
      <a href="#snow-check">$(if ($isEn) {'Snow Status'} else {'雪況'})</a>
      <a href="#maps">$(if ($isEn) {'Trail Map'} else {'地圖'})</a>
      <a href="#tickets">$(if ($isEn) {'Lift Tickets'} else {'門票'})</a>
      <a href="#access">$(if ($isEn) {'Access'} else {'交通'})</a>
      <a href="#lodging">$(if ($isEn) {'Lodging'} else {'住宿'})</a>
    </nav>
  </div>
</section>
<div class="container--narrow py-6">
  <div class="glass-panel">
    $slopeSection
    $galleryHtml
    <section class="section-block" id="snow-check"><h2>$(if ($isEn) {'Snow &amp; Live Cam'} else {'雪況與 Live Cam'})</h2>$statusHtml$camHtml$liveSnowHtml</section>
    <section class="section-block" id="maps"><h2>$(if ($isEn) {'Trail Map'} else {'地圖'})</h2>$mapOfficialHtml$osmHtml</section>
    <section class="section-block" id="tickets"><h2>$(if ($isEn) {'Lift Tickets'} else {'門票'})</h2>$ticketHtml$areaPassHtml</section>
    <section class="section-block" id="access"><h2>$(if ($isEn) {'Access &amp; Transport'} else {'交通'})</h2>$accessHtml</section>
    <section class="section-block" id="lodging"><h2>$(if ($isEn) {'Lodging'} else {'住宿'})</h2>$lodgingHtml</section>
    $resortReportBox
    $sameRegHtml
    $ctxLinksHtml
    <p class="mt-4 text-sm"><a class="underline" href="$urlPrefix/resorts/">$(if ($isEn) {'← Back to Japan Ski Resorts'} else {'← 返回日本滑雪場'})</a></p>
  </div>
</div>
"@
    $begSample = @($e.officialBegRuns | Select-Object -First 2)
    $intSample = @($e.officialIntRuns | Select-Object -First 2)
    $trailSnippetZh = if ($begSample.Count -gt 0 -or $intSample.Count -gt 0) {
      $parts = @()
      if ($begSample.Count -gt 0) { $parts += "初級道 $($begSample -join '、')" }
      if ($intSample.Count -gt 0) { $parts += "中級道 $($intSample -join '、')" }
      $parts -join "、"
    } else { "附官方雪道地圖" }
    $trailSnippetEn = if ($begSample.Count -gt 0 -or $intSample.Count -gt 0) {
      $parts = @()
      if ($begSample.Count -gt 0) { $parts += "beginner runs ($($begSample -join ', '))" }
      if ($intSample.Count -gt 0) { $parts += "intermediate runs ($($intSample -join ', '))" }
      $parts -join " & "
    } else { "with official trail map" }
    $detTitle = if ($isEn) {"$name — $regPrefLbl Slopes, Snow, Tickets & Access"} else {"$name｜${regPrefLbl}初級／中級雪道、即時雪況、門票與交通"}
    $detDesc = if ($isEn) {
      "$name in $regPrefLbl, Japan: explore official $trailSnippetEn, live Open-Meteo snow depth & 7-day forecast, $(if ($camUrls.Count -gt 0) {'official Live Cam, '} else {''})lift tickets, access, and lodging."
    } else {
      "$name 位於日本 $regPrefLbl。查看官方雪道（$trailSnippetZh）、Open-Meteo 即時雪況與 7 日降雪、$(if ($camUrls.Count -gt 0) {'官方 Live Cam、'} else {''})纜車門票、交通接駁及住宿官方入口。"
    }
    $detCanonAbs = if ($isEn) {"$SiteBaseUrl/en/resorts/$($e.slug)/"} else {"$SiteBaseUrl/resorts/$($e.slug)/"}
    $detImgAbs = if ($p -and $p.primary.src) {"$SiteBaseUrl$($p.primary.src)"} else {"$SiteBaseUrl/images/hero/niseko-hirafu-mt-yotei.jpg"}
    $detJsonLd = Build-ResortJsonLd $e $name $regPrefLbl $regLbl $regSlug $lang $detCanonAbs $detDesc $detImgAbs
    Write-Html "${outPrefix}resorts\$($e.slug)\index.html" (Render-Layout $detTitle $detDesc $lang "/resorts/$($e.slug)/" "$urlPrefix/resorts/" $detailBody $detImgAbs $detJsonLd)
  }

  # --- 4. SNOW CONDITIONS HUB (Curated 177 Photo Resorts with Coordinates) ---
  $snowAllReg = if ($isEn) {"All Regions"} else {"全部地域"}
  $snowRegOpts = (@($snowAllReg) + ($presentRegions | ForEach-Object { Reg-Label $_ $lang }) | ForEach-Object { "<option value=`"$(Esc $_)`">$(Esc $_)</option>" }) -join ""
  $snowLvlOpts = if ($isEn) {
    '<option value="all">All Resorts</option><option value="beginner">Beginner Friendly</option><option value="intermediate">Intermediate Friendly</option><option value="cam">With Live Cam</option>'
  } else {
    '<option value="all">全部雪場</option><option value="beginner">初級推薦</option><option value="intermediate">中級推薦</option><option value="cam">有 Live Cam</option>'
  }
  $snowSortOpts = if ($isEn) {
    '<option value="default">Popular First</option><option value="depth">Deepest Snow First</option><option value="week">Most 7-Day Snowfall First</option>'
  } else {
    '<option value="default">熱門雪場優先</option><option value="depth">按積雪深度（最深優先）</option><option value="week">按未來 7 日降雪（最多優先）</option>'
  }
  $snowCountTpl = if ($isEn) {"Showing {shown} / {total} resorts with live snow data"} else {"顯示 {shown} / {total} 個即時雪況雪場"}
  $snowCountInit = $snowCountTpl.Replace("{shown}", [string]$snowResortsSorted.Count).Replace("{total}", [string]$snowResortsSorted.Count)

  $sbSnow = [System.Text.StringBuilder]::new()
  $sIdx = 0
  foreach ($e in $snowResortsSorted) {
    $sIdx++
    $regLbl = Reg-Label $e.region $lang; $prefLbl = Pref-Label $e.prefecture $lang; $regPrefLbl = Format-RegionPref $e.region $e.prefecture $lang
    $rName = Get-DisplayName $e $lang
    $stUrl = if ($e.statuses.Count -gt 0) {$e.statuses[0].url} elseif ($e.official_status_url) {$e.official_status_url} elseif ($e.official_website) {$e.official_website} else {$e.snowjapan_url}
    $sKey = ("$($e.name_en) $(Get-ZhName $e) $regLbl $prefLbl $($e.slug)").ToLowerInvariant()
    $mini = Render-LiveSnowWidget $e $lang $true
    $badges = Render-LevelBadges $e $lang
    $camLink = Normalize-ExternalUrl $(if ($e.webcams.Count -gt 0) { if ($e.webcams[0].livestream_url) {$e.webcams[0].livestream_url} else {$e.webcams[0].url} } elseif ($e.enriched_livecam_url) { $e.enriched_livecam_url } else { "" })
    $camBtn = if ($camLink) { "<a class=`"btn-outline`" href=`"$(Esc $camLink)`" target=`"_blank`" rel=`"noreferrer`">📹 Live Cam ↗</a>" } else { "" }
    $isBeg = if ($e.officialBegRuns.Count -gt 0 -or $e.beginnerRec) {"1"} else {"0"}
    $isInt = if ($e.officialIntRuns.Count -gt 0 -or $e.intermediateRec) {"1"} else {"0"}
    $isCam = if ($camLink) {"1"} else {"0"}
    $snowQuickLinks = "<div class=`"snow-card__links`"><a class=`"underline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/#maps`">$(if ($isEn) {'Map'} else {'地圖'})</a><a class=`"underline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/#access`">$(if ($isEn) {'Access'} else {'交通'})</a><a class=`"underline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/#lodging`">$(if ($isEn) {'Lodging'} else {'住宿'})</a></div>"
    [void]$sbSnow.Append("<article class=`"card`" data-snow-card data-orig-idx=`"$sIdx`" data-region=`"$(Esc $regLbl)`" data-search=`"$(Esc $sKey)`" data-beg=`"$isBeg`" data-int=`"$isInt`" data-cam=`"$isCam`"><div class=`"flex-between`"><span class=`"eyebrow`">$(Esc $regPrefLbl)</span><a class=`"text-xs underline`" href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$(if ($isEn) {'Details →'} else {'詳情 →'})</a></div><h3 class=`"mt-1 text-lg font-semibold`"><a href=`"$urlPrefix/resorts/$(Esc $e.slug)/`">$(Esc $rName)</a></h3>$badges$mini$snowQuickLinks<div class=`"mt-3 flex-wrap text-sm`"><a class=`"btn-outline`" href=`"$(Esc $stUrl)`" target=`"_blank`" rel=`"noreferrer`">$(if ($isEn) {'Official Snow Page ↗'} else {'官方雪況頁 ↗'})</a>$camBtn</div></article>")
  }

  $hubReportHtml = "<section class=`"glass-panel mt-6`"><details class=`"details-box`"><summary>$(if ($isEn) {'Skier Snow Report Board (Local Browser Preview — Click to Expand)'} else {'雪友現場雪況回報區（目前僅儲存在本機瀏覽器，點擊展開）'})</summary><div class=`"details-box__body`">$(Render-ReportBoard $lang '' '' $resortDatalistOpts)</div></details></section>"

  $snowBody = @"
<section class="alpine-hero alpine-hero--snow">
  <div class="alpine-hero__inner">
    <h1>$(if ($isEn) {'Japan Ski Snow Conditions &amp; <span class="nowrap">Live Cams</span>'} else {'日本雪場即時雪況與 <span class="nowrap">Live Cam</span>'})</h1>
    <p class="alpine-hero__lead">$(if ($isEn) {"Live snow depth and 7-day snowfall across $($snowResortsSorted.Count) Japan ski resorts — filter by Beginner, Intermediate, Live Cam, or region."} else {"即時掌握 $($snowResortsSorted.Count) 個日本雪場積雪深度與 7 日降雪，支援按初級、中級、Live Cam 及地區快速篩選。"})</p>
    $(Render-PhotoCredit $photos.zaoHero $lang)
  </div>
</section>
<div class="container py-6" data-snow-hub data-all-region="$(Esc $snowAllReg)" data-count-tpl="$(Esc $snowCountTpl)">
  <section class="glass-panel">
    <div class="snow-controls">
      <label for="snow-search">$(if ($isEn) {'Search Resort'} else {'搜尋雪場'})<input id="snow-search" type="search" placeholder="$(if ($isEn) {'e.g. Niseko, Furano, Hakuba...'} else {'例：二世谷、富良野、白馬...'})" /></label>
      <label for="snow-level">$(if ($isEn) {'Skill Level / Live Cam'} else {'程度 / Live Cam'})<select id="snow-level">$snowLvlOpts</select></label>
      <label for="snow-region">$(if ($isEn) {'Region'} else {'地域篩選'})<select id="snow-region">$snowRegOpts</select></label>
      <label for="snow-sort">$(if ($isEn) {'Sort By'} else {'排序方式'})<select id="snow-sort">$snowSortOpts</select></label>
    </div>
    <p id="snow-count" class="text-sm muted mb-4" style="margin:0 0 14px">$(Esc $snowCountInit)</p>
    <div id="snow-grid" class="grid-3">$($sbSnow.ToString())</div>
  </section>
  $hubReportHtml
</div>
"@
  Write-Html "${outPrefix}snow\index.html" (Render-Layout $(if ($isEn) {"Snow Conditions & Live Snowfall"} else {"日本雪場即時雪況與落雪數據"}) $(if ($isEn) {"Live snow depth and 7-day snowfall across Japan ski resorts."} else {"即時查看日本各大雪場積雪深度、氣溫與 7 日降雪量。"}) $lang "/snow/" "$urlPrefix/snow/" $snowBody)

  # --- 5. AREA PASSES ---
  $allPassesHtml = ($ticketsJson.area_passes | ForEach-Object { Render-AreaPassCard $_ $lang $false }) -join ""
  Write-Html "${outPrefix}passes\index.html" (Render-Layout $(if ($isEn) {"Japan Ski Area Passes"} else {"日本官方區域通票"}) $(if ($isEn) {"Hakuba Valley, Niseko United, YUZAWA SNOW LINK, ELEVEN+."} else {"白馬山谷、二世谷聯合、YUZAWA SNOW LINK、湯澤南魚沼 ELEVEN+。"}) $lang "/passes/" "$urlPrefix/passes/" "<section class=`"page-intro`"><div class=`"container--narrow`"><span class=`"eyebrow`">$(if ($isEn) {'Area Passes'} else {'區域通票'})</span><h1>$(if ($isEn) {'Official Multi-Resort Ski Passes'} else {'日本官方區域通票總覽'})</h1></div></section><div class=`"container--narrow py-6`"><div class=`"glass-panel stack`">$allPassesHtml</div></div>")

  # --- 6. LEVEL INDEXES (Beginner, Intermediate, Advanced — ALL Curated Photo Resorts with Official Named Runs!) ---
  foreach ($lvlCfg in @(@{ key="beginner"; zh="初級"; en="Beginner" }, @{ key="intermediate"; zh="中級"; en="Intermediate" })) {
    $lvlKey = $lvlCfg.key; $lvlLbl = if ($isEn) {$lvlCfg.en} else {$lvlCfg.zh}; $pillsHtml=""; $panelsHtml=""; $isFirst=$true
    $eligible = @($photoEntriesSorted | Where-Object { if ($lvlKey -eq "beginner") { $_.officialBegRuns.Count -gt 0 } else { $_.officialIntRuns.Count -gt 0 } })
    foreach ($rNameRaw in $presentRegions) {
      $regResorts = @($eligible | Where-Object { $_.region -eq $rNameRaw })
      if ($regResorts.Count -eq 0) { continue }
      $regDisp = Reg-Label $rNameRaw $lang; $enc = [uri]::EscapeDataString($rNameRaw)
      $pillsHtml += "<a href=`"#region-$enc`" data-region=`"$(Esc $rNameRaw)`" class=`"region-pill $(if ($isFirst) {'region-pill--selected'} else {'region-pill--idle'})`"$(if ($isFirst) {' aria-current="page"'})>$(Esc $regDisp)（$($regResorts.Count)）</a>"
      $prefSections = ""
      $prefsInReg = @($regResorts | ForEach-Object { $_.prefecture } | Select-Object -Unique)
      foreach ($pRaw in $prefsInReg) {
        $prefDisp = Pref-Label $pRaw $lang; $cardsHtml = ""
        $pResorts = @($regResorts | Where-Object { $_.prefecture -eq $pRaw })
        foreach ($d in $pResorts) {
          $rName = Get-DisplayName $d $lang
          $rp = Get-ResortPhoto $d.slug $(if ($d.legacy){$d.legacy.slug}else{""}) $d.key
          $photoMedia = if ($rp) {
            "<a class=`"level-card__media`" href=`"$urlPrefix/resorts/$(Esc $d.slug)/`"><img src=`"$(Esc $rp.primary.src)`" alt=`"$(Esc $rName)`" width=`"640`" height=`"400`" loading=`"lazy`" decoding=`"async`" /></a>"
          } else { "" }
          $runList = if ($lvlKey -eq "beginner") { @($d.officialBegRuns) } else { @($d.officialIntRuns) }
          $rec = if ($lvlKey -eq "beginner") { $d.beginnerRec } else { $d.intermediateRec }
          $slopeByRun = @{}
          if ($rec -and $rec.named_runs) {
            foreach ($nr in @($rec.named_runs)) { $cn = Clean-RunName $nr $lang; $sl = Get-RunSlope $nr $lang; if ($cn -and $sl) { $slopeByRun[$cn] = $sl } }
          }
          $runsHtml = "<ul class=`"grid-2 mt-3`" style=`"padding:0`">" + (($runList | ForEach-Object {
            $sl = if ($slopeByRun.ContainsKey($_)) { $slopeByRun[$_] } else { "" }
            "<li class=`"level-run`"><b>$(Esc $_)</b>$(if ($sl) {'<br/><span class="slope-badge">' + (Esc $sl) + '</span>'})</li>"
          }) -join "") + "</ul>"
          $summaryTxt = Format-EntrySlopeSentence $d $lang $lvlKey
          $detailBtn = "<a class=`"btn-primary`" href=`"$urlPrefix/resorts/$(Esc $d.slug)/`">$(if ($isEn) {'Snow / Map / Tickets / Access / Lodging →'} else {'查看該場雪況、地圖、門票、交通、住宿 →'})</a>"
          $cardsHtml += "<article class=`"level-card level-card--with-photo`">$photoMedia<div class=`"level-card__inner`"><header class=`"level-card__header`"><span class=`"eyebrow`">$(Esc (Format-RegionPref $rNameRaw $pRaw $lang))</span><h4>$(Esc $rName)</h4></header><div class=`"level-card__why`"><p class=`"text-sm`" style=`"margin:0`">$(Esc $summaryTxt)</p></div>$runsHtml<div class=`"mt-4`">$detailBtn</div></div></article>"
        }
        $prefSections += "<section class=`"stack`"><h3 class=`"text-xl font-semibold`" style=`"margin:0`">$(Esc $prefDisp)</h3>$cardsHtml</section>"
      }
      $panelsHtml += "<section id=`"region-$enc`" class=`"region-panel stack-lg`" data-region=`"$(Esc $rNameRaw)`"$(if (-not $isFirst) {' hidden'})><h2 class=`"text-2xl font-semibold`" style=`"margin:0`">$(Esc $regDisp) · $lvlLbl</h2>$prefSections</section>"; $isFirst=$false
    }
    $lvlTitle = if ($isEn) {"$lvlLbl Japan Ski Resorts ($($eligible.Count) Resorts)｜Official Named Runs & Slopes"} else {"日本${lvlLbl}滑雪場推薦（共 $($eligible.Count) 場）｜官方具名${lvlLbl}雪道與坡度指南"}
    $lvlDesc = if ($isEn) {"Explore $($eligible.Count) Japan ski resorts with verified official $lvlLbl trail names, sorted by region with real mountain photos, slope gradients, live snow status, tickets, and access."} else {"精選 $($eligible.Count) 個具備官方具名${lvlLbl}雪道的日本滑雪場，按北海道、東北、信越等地區瀏覽實景照片、平均／最大斜度、即時雪況、門票與交通資訊。"}
    Write-Html "${outPrefix}levels\$($lvlCfg.key)\index.html" (Render-Layout $lvlTitle $lvlDesc $lang "/levels/$($lvlCfg.key)/" "$urlPrefix/levels/$($lvlCfg.key)/" "<section class=`"page-intro`"><div class=`"container`"><span class=`"eyebrow`">$(if ($isEn) {'Skill Level &amp; Slopes'} else {'程度與坡度指南'})</span><h1>$(if ($isEn) {"$lvlLbl Japan Ski Resorts &amp; Slopes ($($eligible.Count) Resorts)"} else {"${lvlLbl}日本滑雪場與官方雪道推薦（共 $($eligible.Count) 場）"})</h1></div></section><div class=`"container py-6`" data-level-index><div class=`"glass-panel`">$(Render-SlopeGuide $lang)<nav class=`"level-region-nav`">$pillsHtml</nav>$panelsHtml</div></div>")
  }

  # Advanced Page — Curated Photo Resorts with Steep Slopes!
  $advCardsHtml = ($TohokuSlopeData | Where-Object { $activeSlugSet.ContainsKey($_.slug) } | ForEach-Object {
    $ts = $_; $e = $entryBySlug[$ts.slug]
    $rn = if ($e) { Get-DisplayName $e $lang } else { if ($isEn) {$ts.name_en} else {$ts.name_ja} }
    $rp = if ($e) { Get-ResortPhoto $e.slug $(if ($e.legacy){$e.legacy.slug}else{""}) $e.key } else { $null }
    $photoMedia = if ($rp) { "<a class=`"level-card__media`" href=`"$urlPrefix/resorts/$(Esc $ts.slug)/`"><img src=`"$(Esc $rp.primary.src)`" alt=`"$(Esc $rn)`" width=`"640`" height=`"400`" loading=`"lazy`" decoding=`"async`" /></a>" } else { "" }
    $srcName = if ($isEn) {$ts.srcEn} else {$ts.srcZh}
    "<article class=`"level-card level-card--with-photo`">$photoMedia<div class=`"level-card__inner`"><div class=`"flex-between`"><span class=`"badge badge--adv`">$(if ($isEn) {"Max Slope $($ts.maxSlope)°"} else {"最大坡度 $($ts.maxSlope)°"})</span><span class=`"text-xs muted`">$($ts.courses) $(if ($isEn) {'courses'} else {'條雪道'}) · $($ts.longestM)m</span></div><h4 class=`"mt-2`" style=`"margin:8px 0 6px;font-family:var(--serif);font-size:1.35rem`">$(Esc $rn)</h4><p class=`"text-xs muted`"><a class=`"underline`" href=`"$(Esc $ts.url)`" target=`"_blank`" rel=`"noreferrer`">$(Esc $srcName) ↗</a></p><div class=`"mt-3`"><a class=`"btn-primary`" href=`"$urlPrefix/resorts/$(Esc $ts.slug)/`">$(if ($isEn) {'Snow / Map / Tickets / Access →'} else {'查看雪況、地圖、門票與交通 →'})</a></div></div></article>"
  }) -join ""
  Write-Html "${outPrefix}levels\advanced\index.html" (Render-Layout $(if ($isEn) {"Advanced Slopes"} else {"高級坡度參考"}) $(if ($isEn) {"Steep slopes in Japan."} else {"日本雪場高級急坡參考。"}) $lang "/levels/advanced/" "$urlPrefix/levels/advanced/" "<section class=`"page-intro`"><div class=`"container`"><span class=`"eyebrow`">$(if ($isEn) {'Skill Level &amp; Slopes'} else {'程度與坡度指南'})</span><h1>$(if ($isEn) {'Advanced Slopes &amp; Steep Gradients (33°–38°)'} else {'高級雪道與急坡度推薦（33°–38°）'})</h1></div></section><div class=`"container py-6`"><div class=`"glass-panel stack`">$(Render-SlopeGuide $lang)<div class=`"grid-2`">$advCardsHtml</div></div></div>")

  # --- 7. REGIONS (177 Curated Photo Resorts) ---
  $regCards = ($presentRegions | ForEach-Object { $r=$_; $cnt=($photoEntriesSorted | Where-Object {$_.region -eq $r}).Count; "<a class=`"card`" href=`"$urlPrefix/regions/$($regionSlugMap[$r])/`"><span class=`"eyebrow`">$cnt $(if ($isEn) {'resorts'} else {'場'})</span><h2 class=`"mt-2 text-xl font-semibold`">$(Esc (Reg-Label $r $lang))</h2></a>" }) -join ""
  $regsTitle = if ($isEn) {"Japan Ski Regions｜Explore 8 Ski Regions Across Japan"} else {"日本滑雪場地區導覽｜北海道、東北、信越、關東等 8 大滑雪地域"}
  $regsDesc = if ($isEn) {"Browse 177 Japan ski resorts across 8 regions including Hokkaido, Tohoku, Shinetsu (Nagano & Niigata), and Kanto with beginner/intermediate runs, snow status, and area passes."} else {"按北海道、東北、信越、關東、北陸、東海、甲信與近畿西日本 8 大滑雪地域瀏覽日本滑雪場，快速比較初／中級雪道、即時雪況、區域通票與交通指南。"}
  Write-Html "${outPrefix}regions\index.html" (Render-Layout $regsTitle $regsDesc $lang "/regions/" "$urlPrefix/regions/" "<section class=`"page-intro`"><div class=`"container`"><span class=`"eyebrow`">$(if ($isEn) {'Regions'} else {'地區導覽'})</span><h1>$(if ($isEn) {'Explore Japan Ski Resorts by Region'} else {'按 8 大地域探索日本滑雪場'})</h1></div></section><div class=`"container py-6`"><div class=`"glass-panel`"><div class=`"grid-3`">$regCards</div></div></div>")

  $regionPageTargets = @()
  foreach ($r in $presentRegions) { $regionPageTargets += @{ slug=$regionSlugMap[$r]; title=$(Reg-Label $r $lang); filterPref=""; filterRegion=$r } }
  $regionPageTargets += @{ slug="niigata-joetsu"; title=$(if ($isEn) {"Niigata"} else {"信越・新潟縣"}); filterPref="新潟縣"; filterRegion="" }
  $regionPageTargets += @{ slug="nagano"; title=$(if ($isEn) {"Nagano"} else {"信越・長野縣"}); filterPref="長野縣"; filterRegion="" }
  foreach ($rt in $regionPageTargets) {
    $items = if ($rt.filterPref) {@($photoEntriesSorted | Where-Object {$_.prefecture -eq $rt.filterPref})} else {@($photoEntriesSorted | Where-Object {$_.region -eq $rt.filterRegion})}
    $cards = ($items | ForEach-Object { "<a class=`"card`" href=`"$urlPrefix/resorts/$(Esc $_.slug)/`"><span class=`"eyebrow`">$(Esc (Pref-Label $_.prefecture $lang))</span><h3 class=`"mt-1 font-semibold`">$(Esc (Get-DisplayName $_ $lang))</h3>$(Render-LevelBadges $_ $lang)</a>" }) -join ""
    $introObj = if ($RegionIntros.ContainsKey($rt.slug)) { $RegionIntros[$rt.slug] } else { $null }
    $introText = if ($introObj) { if ($isEn) {$introObj.en} else {$introObj.zh} } else { "" }
    $introLinks = if ($isEn) {
      "<p class=`"text-sm mt-2`"><a class=`"underline`" href=`"/en/levels/beginner/`">Beginner Japan Ski Resorts</a> · <a class=`"underline`" href=`"/en/passes/`">Official Area Passes</a> · <a class=`"underline`" href=`"/en/snow/`">Live Snow &amp; Cams</a></p>"
    } else {
      "<p class=`"text-sm mt-2`"><a class=`"underline`" href=`"/levels/beginner/`">初級日本滑雪場推薦</a> · <a class=`"underline`" href=`"/passes/`">官方區域通票總覽</a> · <a class=`"underline`" href=`"/snow/`">即時雪況與 Live Cam</a></p>"
    }
    $regIntroHtml = if ($introText) { "<div class=`"region-intro`"><p class=`"text-sm`">$(Esc $introText)</p>$introLinks</div>" } else { "" }
    $regTitle = if ($isEn) {"$($rt.title) Ski Resorts in Japan ($($items.Count) Resorts)｜Slopes, Snow & Live Cams"} else {"$($rt.title)日本滑雪場推薦（$($items.Count) 場）｜初級／中級雪道、雪況與 Live Cam"}
    $regDesc = if ($isEn) {"Explore $($items.Count) photo-featured Japan ski resorts in $($rt.title) with official beginner & intermediate trail names, live Open-Meteo snow conditions, Live Cams, tickets, and access."} else {"收錄$($rt.title)共 $($items.Count) 個實景日本滑雪場，提供官方具名初／中級雪道、Open-Meteo 即時雪況、官方 Live Cam、雪道地圖、纜車門票與交通住宿入口。"}
    $regH1 = if ($isEn) {"$($rt.title) Ski Resorts ($($items.Count) Resorts)"} else {"$($rt.title)日本滑雪場（$($items.Count) 場）"}
    Write-Html "${outPrefix}regions\$($rt.slug)\index.html" (Render-Layout $regTitle $regDesc $lang "/regions/$($rt.slug)/" "$urlPrefix/regions/" "<section class=`"page-intro`"><div class=`"container`"><span class=`"eyebrow`">$(if ($isEn) {'Region'} else {'地域'})</span><h1>$(Esc $regH1)</h1><p>$($items.Count) $(if ($isEn) {'resorts'} else {'個雪場'})</p></div></section><div class=`"container py-6`"><div class=`"glass-panel`">$regIntroHtml<div class=`"grid-3`">$cards</div></div></div>")
  }

  # --- 8. SOURCES ---
  $allPhotoList = @($photos.Values | Sort-Object src -Unique)
  $creditLis = ($allPhotoList | ForEach-Object { "<li><b>$(Esc $(if ($isEn) {$_.captionEn} else {$_.caption}))</b><span>$(Render-PhotoCredit $_ $lang)</span></li>" }) -join ""
  $sourcesBody = "<section class=`"page-intro`"><div class=`"container--mid`"><span class=`"eyebrow`">$(if ($isEn) {'Sources &amp; Credits'} else {'資料來源'})</span><h1>$(if ($isEn) {'Data Sources &amp; Photo Attribution'} else {'資料來源與圖片授權'})</h1></div></section><div class=`"container--mid py-6`"><div class=`"glass-panel stack`"><p class=`"text-sm muted`">$(if ($isEn) {'All resort trail maps, snow status, lift ticket, access, and lodging links point directly to official resort websites or public open data (OpenStreetMap / OpenSnowMap / Open-Meteo).'} else {'本站所有雪道地圖、雪況、門票、交通與住宿按鈕皆直接連往各雪場官方網站或合法開放地圖與氣象介面（OpenStreetMap／OpenSnowMap／Open-Meteo）。'})</p><details class=`"image-credits`" open><summary>$(if ($isEn) {"Photo Credits ($($allPhotoList.Count))"} else {"圖片來源與授權（$($allPhotoList.Count) 張）"})</summary><ul>$creditLis</ul></details></div></div>"
  Write-Html "${outPrefix}sources\index.html" (Render-Layout $(if ($isEn) {"Sources & Photo Credits"} else {"資料來源與圖片授權"}) $(if ($isEn) {"Sources and photo credits."} else {"資料來源與圖片授權。"}) $lang "/sources/" "$urlPrefix/sources/" $sourcesBody)
}

# --- 9. SEO / GEO FILES (llms.txt, llms-full.txt, sitemap.xml, robots.txt) ---
function Extract-CleanPageText($relHtmlPath) {
  $fp = Join-Path $Root $relHtmlPath
  if (-not (Test-Path $fp)) { return "" }
  $raw = Get-Content -Raw -Encoding UTF8 $fp
  $mainMatch = [regex]::Match($raw, '<main[^>]*>(.*?)</main>', 'Singleline,IgnoreCase')
  $body = if ($mainMatch.Success) { $mainMatch.Groups[1].Value } else { $raw }
  $body = [regex]::Replace($body, '<(script|style|nav|form|iframe|datalist|details)[^>]*>.*?</\1>', '', 'Singleline,IgnoreCase')
  $body = [regex]::Replace($body, '</(h1|h2|h3|h4|p|li|tr|div|section|article)>', "`n", 'IgnoreCase')
  $body = [regex]::Replace($body, '<[^>]+>', ' ')
  $body = [System.Net.WebUtility]::HtmlDecode($body)
  $lines = @($body -split "`r?`n" | ForEach-Object { ([regex]::Replace($_, '\s+', ' ')).Trim() } | Where-Object { $_ -ne "" })
  return ($lines -join "`n")
}

$snowCount = $snowResortsSorted.Count
$llmsTxt = @"
# 雪程日本 / Yukimichi Japan

> 專為初級與中級滑雪者打造的繁體中文／英文雙語日本滑雪場指南，精選 177 個實景日本雪場，直接提供官方具名初／中級雪道、$snowCount 個雪場即時雪況與 7 日降雪、48 個官方 Live Cam、雪道地圖、區域通票、交通與住宿官方入口。

## Site Identity
- Name: 雪程日本 / Yukimichi Japan
- Type: Bilingual Japan Ski Resort Atlas & Snow Conditions Guide (Static Web Guide)
- Coverage & Audience: 177 photo-featured ski resorts across 8 regions of Japan, built for Hong Kong, Taiwan, and international skiers
- Languages: Traditional Chinese (`zh-Hant`) and English (`en`)
- Official Website: $SiteBaseUrl/
- Repository: https://github.com/ligloria1992-cyber/japan-ski-guide-html

## Key USPs
- **177 curated photo resorts** with licensed mountain photography and zero empty placeholder pages.
- **Official named beginner & intermediate runs** verified strictly from official resort websites/trail maps (51 beginner resorts, 50 intermediate resorts; resorts without published text trail lists clearly state "官方未有列出雪道名").
- **Live Open-Meteo snow telemetry** across $snowCount Japan ski resorts (current temperature, snow depth, today's snowfall, and 7-day snowfall) with instant region, skill-level, and Live Cam filters.
- **48 verified official Live Cam links** plus direct official links to snow status, trail maps, lift tickets, access, and lodging under every resort.
- **Verified 2026–27 official multi-resort Area Passes** (Hakuba Valley, Niseko United, YUZAWA SNOW LINK, ELEVEN+) with exact coverage notes and window rates.

## Key Pages (Traditional Chinese)
- [雪程日本首頁]($SiteBaseUrl/): 三欄式日本雪場即時篩選器、精選 9 大雪場、按 8 大地域探索及常見問題。
- [日本雪場總覽（177 場）]($SiteBaseUrl/resorts/): 按關鍵字、初／中／高級程度、有 Live Cam 與地區即時篩選 177 個實景雪場，每張卡片直接顯示官方初級與中級雪道名稱。
- [睇雪況與 Live Cam（$snowCount 場）]($SiteBaseUrl/snow/): 即時顯示氣溫、積雪深度、今日降雪與 7 日降雪，支援按雪深／降雪量排序，並附地圖、交通、住宿與官方 Live Cam 入口。
- [初級日本雪場與官方雪道推薦（51 場）]($SiteBaseUrl/levels/beginner/): 收錄全部具官方具名初級雪道的 51 個實景雪場，附坡度參考與實景照片。
- [中級日本雪場與官方雪道推薦（50 場）]($SiteBaseUrl/levels/intermediate/): 收錄全部具官方具名中級雪道的 50 個實景雪場，附滑道清單與實景照片。
- [日本官方區域通票總覽（2026–27）]($SiteBaseUrl/passes/): 白馬山谷、二世谷聯合、YUZAWA SNOW LINK 三山共通券與湯澤・南魚沼 ELEVEN+ 覆蓋範圍與官方示例票價。

## Key Pages (English)
- [Yukimichi Japan Home]($SiteBaseUrl/en/): 3-field Japan ski resort finder, featured resorts, regional explorer, and FAQ in English.
- [Japan Ski Resorts Directory (177 Resorts)]($SiteBaseUrl/en/resorts/): Filter 177 photo-featured ski resorts by keyword, skill level, Live Cam, and region with official beginner & intermediate trail names on every card.
- [Japan Snow Conditions & Live Cams ($snowCount Resorts)]($SiteBaseUrl/en/snow/): Live Open-Meteo temperature, snow depth, today's snowfall, and 7-day snowfall with Beginner/Intermediate/Live Cam filters.
- [Official Multi-Resort Area Passes (2026–27)]($SiteBaseUrl/en/passes/): Verified coverage rules and example rates for Hakuba Valley, Niseko United, YUZAWA SNOW LINK, and ELEVEN+.
"@
[System.IO.File]::WriteAllText((Join-Path $Root "llms.txt"), $llmsTxt, $Utf8NoBom)

$fullSections = @(
  @{ title="首頁 / Home (zh-Hant)"; url="$SiteBaseUrl/"; rel="index.html" },
  @{ title="日本雪場總覽 / Japan Ski Resorts (zh-Hant)"; url="$SiteBaseUrl/resorts/"; rel="resorts\index.html" },
  @{ title="日本雪場即時雪況與 Live Cam / Snow & Live Cams (zh-Hant)"; url="$SiteBaseUrl/snow/"; rel="snow\index.html" },
  @{ title="日本官方區域通票總覽 / Official Area Passes (zh-Hant)"; url="$SiteBaseUrl/passes/"; rel="passes\index.html" },
  @{ title="初級日本雪場與官方雪道推薦 / Beginner Guide (zh-Hant)"; url="$SiteBaseUrl/levels/beginner/"; rel="levels\beginner\index.html" },
  @{ title="中級日本雪場與官方雪道推薦 / Intermediate Guide (zh-Hant)"; url="$SiteBaseUrl/levels/intermediate/"; rel="levels\intermediate\index.html" },
  @{ title="English Home (en)"; url="$SiteBaseUrl/en/"; rel="en\index.html" },
  @{ title="Japan Ski Resorts Directory (en)"; url="$SiteBaseUrl/en/resorts/"; rel="en\resorts\index.html" },
  @{ title="Japan Snow Conditions & Live Cams (en)"; url="$SiteBaseUrl/en/snow/"; rel="en\snow\index.html" },
  @{ title="Official Area Passes (en)"; url="$SiteBaseUrl/en/passes/"; rel="en\passes\index.html" }
)
$sbFull = [System.Text.StringBuilder]::new()
[void]$sbFull.AppendLine("> Note: `llms.txt` is the lightweight index with summaries; this `llms-full.txt` bundles the full cleaned body text of key pages (navigation, scripts, styles, and duplicated footers removed) while preserving exact figures, prices, trail names, and dates.")
[void]$sbFull.AppendLine("")
[void]$sbFull.AppendLine("# 雪程日本 / Yukimichi Japan")
[void]$sbFull.AppendLine("")
[void]$sbFull.AppendLine("> 專為初級與中級滑雪者打造的繁體中文／英文雙語日本滑雪場指南，精選 177 個實景日本雪場，直接提供官方具名初／中級雪道、$snowCount 個雪場即時雪況與 7 日降雪、48 個官方 Live Cam、雪道地圖、區域通票、交通與住宿官方入口。")
[void]$sbFull.AppendLine("")
foreach ($fs in $fullSections) {
  [void]$sbFull.AppendLine("## $($fs.title)")
  [void]$sbFull.AppendLine("Source URL: $($fs.url)")
  [void]$sbFull.AppendLine("")
  [void]$sbFull.AppendLine((Extract-CleanPageText $fs.rel))
  [void]$sbFull.AppendLine("")
}
[System.IO.File]::WriteAllText((Join-Path $Root "llms-full.txt"), $sbFull.ToString(), $Utf8NoBom)

# Generate sitemap.xml (all site HTML pages excluding Google verification files + llms.txt + llms-full.txt)
$allHtmlFiles = Get-ChildItem -Path $Root -Recurse -Filter "*.html" | Where-Object { $_.Name -notmatch '^google[a-f0-9]+\.html$' } | Sort-Object FullName
$sbMap = [System.Text.StringBuilder]::new()
[void]$sbMap.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$sbMap.AppendLine('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')
foreach ($hf in $allHtmlFiles) {
  $rel = $hf.FullName.Substring($Root.Length).Replace('\','/')
  $webPath = if ($rel -eq "/index.html") { "/" } elseif ($rel.EndsWith("/index.html")) { $rel.Substring(0, $rel.Length - 10) } else { $rel }
  $prio = if ($webPath -eq "/" -or $webPath -eq "/en/") { "1.0" }
    elseif ($webPath -match "^/(en/)?(resorts|snow|passes|levels/(beginner|intermediate))/$") { "0.9" }
    elseif ($webPath -match "^/(en/)?regions/") { "0.7" }
    else { "0.8" }
  $freq = if ($webPath -match "/snow/") { "daily" } else { "weekly" }
  [void]$sbMap.AppendLine("  <url><loc>$(Esc "$SiteBaseUrl$webPath")</loc><lastmod>$LastModDate</lastmod><changefreq>$freq</changefreq><priority>$prio</priority></url>")
}
[void]$sbMap.AppendLine('</urlset>')
[System.IO.File]::WriteAllText((Join-Path $Root "sitemap.xml"), $sbMap.ToString(), $Utf8NoBom)

# Generate robots.txt
$robotsTxt = @"
User-agent: *
Allow: /

User-agent: Googlebot
Allow: /

User-agent: Bingbot
Allow: /

User-agent: GPTBot
Allow: /

User-agent: OAI-SearchBot
Allow: /

User-agent: ChatGPT-User
Allow: /

User-agent: ClaudeBot
Allow: /

User-agent: Claude-SearchBot
Allow: /

User-agent: PerplexityBot
Allow: /

User-agent: Google-Extended
Allow: /

User-agent: Applebot-Extended
Allow: /

User-agent: CCBot
Allow: /

Sitemap: $SiteBaseUrl/sitemap.xml
"@
[System.IO.File]::WriteAllText((Join-Path $Root "robots.txt"), $robotsTxt, $Utf8NoBom)

$totalHtml = $allHtmlFiles.Count
Write-Output "UX_I18N_BUILD_COMPLETE: TOTAL_HTML_PAGES=$totalHtml PHOTO_RESORTS=$($photoEntriesSorted.Count) SNOW_LIVE_CARDS=$($snowResortsSorted.Count) SEO_GEO=READY"
