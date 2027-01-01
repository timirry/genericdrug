$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$assetsDir = Join-Path $root 'assets'
$contentDir = Join-Path $root 'content'
$dataDir = Join-Path $root 'data'
$i18nDir = Join-Path $root 'i18n'
$distDir = Join-Path $root 'dist'

$siteUrl = 'https://genericdrug.world'
$siteHost = 'genericdrug.world'
$siteName = 'World Generic Drug Alliance'
$email = 'timirry@foxmail.com'
$whatsappHandle = 'timirry'
$whatsappNumber = ''
$reviewDate = '2026-12-11'
$buildDate = (Get-Date -Format 'yyyy-MM-dd')
$year = '2026'
$langs = @('en', 'es', 'fr', 'zh', 'de', 'pt', 'it', 'ja', 'ar', 'ru')

# Google SEO integration.
# Search Console verification uses a DNS TXT record at the Cloudflare zone (no meta tag needed).
# $gtmId is the Google Tag Manager container ID; leave empty to omit the GTM snippet.
$gtmId = 'GTM-KBPC5J7W'
$htmlLang = @{ en='en'; zh='zh-Hans'; es='es'; fr='fr'; de='de'; pt='pt'; it='it'; ja='ja'; ar='ar'; ru='ru' }
$langLabel = @{
  en='EN'; es='ES'; fr='FR'; de='DE'; pt='PT'; it='IT'; ja='JP'; ar='AR'; ru='RU'
  zh=(-join ([char[]]@(0x4E2D, 0x6587)))
}
$rtlLangs = @('ar')

function Read-Text([string]$path) {
  return [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
}

function Write-Text([string]$path, [string]$text) {
  $dir = Split-Path -Parent $path
  if (-not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }
  $full = [System.IO.Path]::GetFullPath($path)
  $ioPath = $full
  if ($ioPath -match '^[A-Za-z]:\\') { $ioPath = '\\?\' + $ioPath }
  [System.IO.File]::WriteAllText($ioPath, $text, (New-Object System.Text.UTF8Encoding($false)))
}

function Ensure-Dir([string]$path) {
  if (-not (Test-Path -LiteralPath $path)) {
    New-Item -ItemType Directory -Path $path -Force | Out-Null
  }
}

function Esc([string]$value) {
  if ($null -eq $value) { return '' }
  return $value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;').Replace("'", '&#39;')
}

function Html-ToText([string]$html) {
  if ($null -eq $html) { return '' }
  $s = [regex]::Replace($html, '<[^>]+>', ' ')
  $s = $s.Replace('&amp;', '&').Replace('&nbsp;', ' ').Replace('&quot;', '"').Replace('&#39;', "'").Replace('&lt;', '<').Replace('&gt;', '>')
  $s = $s.Replace('&rarr;', '').Replace('&nearr;', '').Replace('&middot;', '-').Replace('&mdash;', '-').Replace('&ndash;', '-')
  return ([regex]::Replace($s, '\s+', ' ').Trim())
}

function Category-Slug([string]$name) {
  return $name.ToLower().Replace('&', 'and').Replace(' ', '-').Replace('--', '-')
}

function Get-LdScript($value) {
  $json = $value | ConvertTo-Json -Depth 14 -Compress
  $json = $json.Replace('<', '\u003c')
  return '<script type="application/ld+json">' + $json + '</script>'
}

function Get-WhatsappLink([string]$message) {
  $encoded = [System.Uri]::EscapeDataString($message)
  if ($whatsappNumber) {
    return 'https://wa.me/' + $whatsappNumber + '?text=' + $encoded
  }
  return 'https://wa.me/?text=' + $encoded
}

function Get-EmailLink([string]$subject, [string]$body) {
  return 'mailto:' + $email + '?subject=' + [System.Uri]::EscapeDataString($subject) + '&body=' + [System.Uri]::EscapeDataString($body)
}

function Get-EnquiryForm([string]$lang) {
  $nextUrl = (PageUrl $lang '/thanks/')
  $opts = @('opt_correction','opt_general','opt_research','opt_media','opt_patient','opt_company','opt_membership')
  $optHtml = ''
  foreach ($k in $opts) { $optHtml += '<option value="' + (Esc (T $lang $k)) + '">' + (Esc (T $lang $k)) + '</option>' }
  $formId = 'enquiry-form-' + $lang
  $statusId = 'enquiry-status-' + $lang
  $h = '<section class="prose-card enquiry-card" id="enquiry" aria-labelledby="enquiry-title">'
  $h += '<p class="eyebrow">' + (Esc (T $lang 'form_eyebrow')) + '</p>'
  $h += '<h2 id="enquiry-title">' + (Esc (T $lang 'form_title')) + '</h2>'
  $h += '<p class="detail-sub">' + (Esc (T $lang 'form_lede')) + '</p>'
  $h += '<form class="enquiry-form" id="' + $formId + '" data-next="' + (Esc $nextUrl) + '" data-lang="' + (Esc $lang) + '">'
  $h += '<input type="text" name="_honey" class="enquiry-honey" tabindex="-1" autocomplete="off" aria-hidden="true">'
  $h += '<div class="field"><label for="enq-type-' + $lang + '">' + (Esc (T $lang 'form_type')) + '</label><select id="enq-type-' + $lang + '" name="enquiry_type" required>' + $optHtml + '</select></div>'
  $h += '<div class="field"><label for="enq-name-' + $lang + '">' + (Esc (T $lang 'form_name')) + '</label><input id="enq-name-' + $lang + '" name="name" type="text" placeholder="' + (Esc (T $lang 'form_name_ph')) + '" required></div>'
  $h += '<div class="field"><label for="enq-email-' + $lang + '">' + (Esc (T $lang 'form_email')) + '</label><input id="enq-email-' + $lang + '" name="email" type="email" placeholder="' + (Esc (T $lang 'form_email_ph')) + '" required></div>'
  $h += '<div class="field"><label for="enq-org-' + $lang + '">' + (Esc (T $lang 'form_org')) + ' <span class="detail-sub">' + (Esc (T $lang 'form_org_opt')) + '</span></label><input id="enq-org-' + $lang + '" name="organisation" type="text" placeholder="' + (Esc (T $lang 'form_org_ph')) + '"></div>'
  $h += '<div class="field"><label for="enq-msg-' + $lang + '">' + (Esc (T $lang 'form_message')) + '</label><textarea id="enq-msg-' + $lang + '" name="message" rows="5" placeholder="' + (Esc (T $lang 'form_message_ph')) + '" required></textarea></div>'
  $h += '<button class="btn btn-primary" type="submit">' + (Esc (T $lang 'form_submit')) + '</button>'
  $h += '<p class="enquiry-status" id="' + $statusId + '" role="status" aria-live="polite"></p>'
  $h += '</form>'
  $h += '<p class="contact-note">' + (Esc (T $lang 'form_note')) + '</p>'
  $h += '</section>'
  return $h
}

function BasePath([string]$lang) {
  if ($lang -eq 'en') { return '' }
  return '/' + $lang
}

function PageUrl([string]$lang, [string]$path) {
  return $siteUrl + (BasePath $lang) + $path
}

function DrugUrl($drug, [string]$lang) {
  if ($lang -eq 'en') { return $siteUrl + '/drugs/' + $drug.slug + '/' }
  return $siteUrl + '/' + $lang + '/drugs/' + $drug.slug + '/'
}

function OutPath([string]$lang, [string]$relative) {
  if ($lang -eq 'en') { return (Join-Path $distDir $relative) }
  return (Join-Path $distDir ($lang + '\' + $relative))
}

function T([string]$lang, [string]$key) {
  $ui = $i18n[$lang].ui
  $prop = $ui.PSObject.Properties[$key]
  if ($null -ne $prop) { return [string]$prop.Value }
  $fallback = $i18n['en'].ui.PSObject.Properties[$key]
  if ($null -ne $fallback) { return [string]$fallback.Value }
  return $key
}

function Fmt([string]$tpl, $map) {
  $t = $tpl
  foreach ($k in @($map.Keys)) { $t = $t.Replace('{' + $k + '}', [string]$map[$k]) }
  return $t
}

function Faq-Items([string]$lang, $pairs) {
  $html = '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_title')) + '</h2>'
  $entities = New-Object System.Collections.ArrayList
  foreach ($pair in $pairs) {
    $q = [string]$pair.q
    $a = [string]$pair.a
    $html += '<div class="faq-item"><h3>' + (Esc $q) + '</h3><p>' + (Esc $a) + '</p></div>'
    [void]$entities.Add([ordered]@{ '@type'='Question'; name=$q; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=$a } })
  }
  $html += '</section>'
  return [pscustomobject]@{ Html = $html; Entities = $entities.ToArray() }
}

function With-FaqLd($ld, $entities) {
  if ($null -eq $entities -or $entities.Count -eq 0) { return $ld }
  $faqPage = [ordered]@{ '@type'='FAQPage'; mainEntity = $entities }
  $graphProp = if ($null -ne $ld) { $ld.PSObject.Properties['@graph'] } else { $null }
  if ($null -ne $graphProp) {
    $copy = [ordered]@{}
    foreach ($p in $ld.PSObject.Properties) { $copy[$p.Name] = $p.Value }
    $g = @()
    foreach ($x in $graphProp.Value) { $g += $x }
    $g += $faqPage
    $copy['@graph'] = $g
    return $copy
  }
  return [ordered]@{ '@context'='https://schema.org'; '@graph'=@($ld, $faqPage) }
}

function Find-NewsDrugs($item) {
  $text = ($item.title + ' ' + $item.summary).ToLower()
  $found = @()
  foreach ($drug in $script:drugs) {
    $name = ([string]$drug.name).ToLower()
    $slugWords = ([string]$drug.slug).Replace('-', ' ')
    if ($text.Contains($name) -or $text.Contains($slugWords)) { $found += $drug }
  }
  return $found
}

function Alt-Links([string]$canonical, $alternates) {
  $out = '<link rel="canonical" href="' + (Esc $canonical) + '">'
  foreach ($lang in $langs) {
    $href = if ($null -ne $alternates -and $alternates.Contains($lang)) { [string]$alternates[$lang] } else { '' }
    if ($href) { $out += '<link rel="alternate" hreflang="' + $htmlLang[$lang] + '" href="' + (Esc $href) + '">' }
  }
  $default = if ($null -ne $alternates -and $alternates.Contains('en')) { [string]$alternates['en'] } else { '' }
  if ($default) { $out += '<link rel="alternate" hreflang="x-default" href="' + (Esc $default) + '">' }
  return $out
}

function Lang-Links($alternates, [string]$current) {
  $label = Esc ([string]$i18n[$current].name)
  $out = '<details class="lang-dropdown"><summary class="lang-summary">' + $label + '</summary><div class="lang-menu">'
  foreach ($lang in $langs) {
    $href = if ($null -ne $alternates -and $alternates.Contains($lang)) { [string]$alternates[$lang] } else { '' }
    if (-not $href) { continue }
    $active = ''
    if ($lang -eq $current) { $active = ' aria-current="true"' }
    $name = [string]$i18n[$lang].name
    $out += '<a href="' + (Esc $href) + '" hreflang="' + $htmlLang[$lang] + '" lang="' + $htmlLang[$lang] + '"' + $active + '>' + (Esc $name) + '</a>'
  }
  return $out + '</div></details>'
}

function Get-SeoHead() {
  if (-not $gtmId) { return '' }
  $safeId = Esc $gtmId
  return @"
<script>(function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start':
new Date().getTime(),event:'gtm.js'});var f=d.getElementsByTagName(s)[0],
j=d.createElement(s),dl=l!='dataLayer'?'&l='+l:'';j.async=true;j.src=
'https://www.googletagmanager.com/gtm.js?id='+i+dl;f.parentNode.insertBefore(j,f);
})(window,document,'script','dataLayer','$safeId');</script>
"@
}

function Get-GtmNoscript() {
  if (-not $gtmId) { return '' }
  $safeId = Esc $gtmId
  return '<noscript><iframe src="https://www.googletagmanager.com/ns.html?id=' + $safeId + '" height="0" width="0" style="display:none;visibility:hidden"></iframe></noscript>'
}

function Get-ChatConfig([string]$lang) {
  $strings = [ordered]@{}
  foreach ($key in @('chat_button', 'chat_title', 'chat_subtitle', 'chat_placeholder', 'chat_send', 'chat_disclaimer', 'chat_error', 'chat_welcome', 'chat_source', 'chat_sources', 'chat_enquiry')) {
    $strings[$key] = T $lang $key
  }
  $config = [ordered]@{ lang = $lang; enquiryUrl = ((PageUrl $lang '/contact/') + '#enquiry'); strings = $strings }
  $json = $config | ConvertTo-Json -Depth 6 -Compress
  $json = $json.Replace('<', '\u003c')
  return '<script>window.CHAT_CONFIG=' + $json + ';</script>'
}

function Render-Page([string]$lang, [string]$title, [string]$description, [string]$canonical, $alternates, [string]$body, $jsonld, [string]$bodyClass, [string]$active, [string]$ogType = 'website', [string]$ogImage = '', [string]$extraMeta = '') {
  $out = $script:template
  $out = $out.Replace('{{BODY}}', $body)
  $out = $out.Replace('{{HTML_LANG}}', $htmlLang[$lang])
  $dirAttr = ''
  if ($rtlLangs -contains $lang) { $dirAttr = ' dir="rtl"' }
  $out = $out.Replace('{{HTML_DIR}}', $dirAttr)
  $out = $out.Replace('{{TITLE}}', (Esc $title))
  $out = $out.Replace('{{DESCRIPTION}}', (Esc $description))
  $out = $out.Replace('{{CANONICAL}}', $canonical)
  $out = $out.Replace('{{ALT_LINKS}}', (Alt-Links $canonical $alternates))
  $out = $out.Replace('{{LANG_LINKS}}', (Lang-Links $alternates $lang))
  $ld = ''
  if ($null -ne $jsonld) { $ld = Get-LdScript $jsonld }
  $out = $out.Replace('{{JSONLD}}', $ld)
  $out = $out.Replace('{{CHAT_CONFIG}}', (Get-ChatConfig $lang))
  $out = $out.Replace('{{BASE}}', (BasePath $lang))
  $out = $out.Replace('{{BODY_CLASS}}', $bodyClass)
  $out = $out.Replace('{{YEAR}}', $year)
  if (-not $ogImage) { $ogImage = $siteUrl + '/logo.png' }
  $out = $out.Replace('{{OG_TYPE}}', (Esc $ogType))
  $out = $out.Replace('{{OG_IMAGE}}', (Esc $ogImage))
  $out = $out.Replace('{{EXTRA_META}}', $extraMeta)
  $out = $out.Replace('{{SEO_HEAD}}', (Get-SeoHead))
  $out = $out.Replace('{{GTM_NOSCRIPT}}', (Get-GtmNoscript))

  $current = @{ home = ''; medicines = ''; categories = ''; conditions = ''; news = ''; faq = ''; about = ''; contact = '' }
  if ($active -and $current.ContainsKey($active)) { $current[$active] = ' aria-current="page"' }
  $out = $out.Replace('{{NAV_HOME}}', $current['home'])
  $out = $out.Replace('{{NAV_MEDICINES}}', $current['medicines'])
  $out = $out.Replace('{{NAV_CATEGORIES}}', $current['categories'])
  $out = $out.Replace('{{NAV_CONDITIONS}}', $current['conditions'])
  $out = $out.Replace('{{NAV_NEWS}}', $current['news'])
  $out = $out.Replace('{{NAV_FAQ}}', $current['faq'])
  $out = $out.Replace('{{NAV_ABOUT}}', $current['about'])
  $out = $out.Replace('{{NAV_CONTACT}}', $current['contact'])

  while ($true) {
    $match = [regex]::Match($out, '\{\{T_([a-z0-9_]+)\}\}')
    if (-not $match.Success) { break }
    $out = $out.Replace($match.Value, (Esc (T $lang $match.Groups[1].Value)))
  }
  return $out
}

function Add-Sitemap([string]$url, [string]$lastmod) {
  $script:sitemapEntries += [pscustomobject]@{ Url = $url; Last = $lastmod }
}

function Drug-Card($drug, [string]$lang) {
  $searchText = ($drug.name + ' ' + $drug.category + ' ' + $drug.form + ' ' + $drug.intro + ' ' + ($drug.strengths -join ' '))
  $searchText = [regex]::Replace($searchText, '\s+', ' ').Trim().ToLower()
  $strengths = ($drug.strengths -join ' &middot; ')
  $url = DrugUrl $drug $lang

  $html = @'
<article class="drug-card" data-drug-card data-category="__CAT__" data-form="__FORM__" data-search="__SEARCH__">
  <div class="card-top"><span class="tag">__CAT__</span><span class="tag tag-alt">__FORM__</span></div>
  <h3><a href="__URL__">__NAME__</a></h3>
  <p>__INTRO__</p>
  <div class="card-meta">__STRENGTHS__</div>
</article>
'@
  $html = $html.Replace('__CAT__', (Esc $drug.category))
  $html = $html.Replace('__FORM__', (Esc $drug.form))
  $html = $html.Replace('__SEARCH__', (Esc $searchText))
  $html = $html.Replace('__URL__', (Esc $url))
  $html = $html.Replace('__NAME__', (Esc $drug.name))
  $html = $html.Replace('__INTRO__', (Esc $drug.intro))
  $html = $html.Replace('__STRENGTHS__', $strengths)
  return $html
}

function New-Packshot($drug) {
  $slug = $drug.slug
  $realPng = Join-Path $assetsDir ('packshots\' + $slug + '.png')
  if (Test-Path -LiteralPath $realPng) {
    Copy-Item -LiteralPath $realPng -Destination (Join-Path $distDir ('packshots\' + $slug + '.png')) -Force
    return '/packshots/' + $slug + '.png'
  }
  $name = $drug.name
  if ($name.Length -gt 42) { $name = $name.Substring(0, 39) + '...' }
  $dose = ($drug.strengths -join ' / ')
  if ($dose.Length -gt 46) { $dose = $dose.Substring(0, 43) + '...' }
  $svg = @'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 440" role="img" aria-label="Illustrative outer packaging">
  <rect width="640" height="440" fill="#eef3f6"/>
  <rect x="120" y="70" width="400" height="300" rx="10" fill="#ffffff" stroke="#c9d8e0" stroke-width="2"/>
  <rect x="120" y="70" width="400" height="62" rx="10" fill="#0f766e"/>
  <text x="150" y="110" font-family="Arial,Helvetica,sans-serif" font-size="20" fill="#ffffff" font-weight="bold">WORLD GENERIC DRUG ALLIANCE</text>
  <text x="150" y="180" font-family="Arial,Helvetica,sans-serif" font-size="26" fill="#102a43" font-weight="bold">__NAME__</text>
  <text x="150" y="222" font-family="Arial,Helvetica,sans-serif" font-size="17" fill="#486581">__FORM__</text>
  <text x="150" y="254" font-family="Arial,Helvetica,sans-serif" font-size="17" fill="#486581">__DOSE__</text>
  <text x="150" y="330" font-family="Arial,Helvetica,sans-serif" font-size="13" fill="#829ab1">Illustrative packaging - not a product photograph</text>
</svg>
'@
  $svg = $svg.Replace('__NAME__', (Esc $name)).Replace('__FORM__', (Esc $drug.form)).Replace('__DOSE__', (Esc $dose))
  Write-Text (Join-Path $distDir ('packshots\' + $slug + '.svg')) $svg
  return '/packshots/' + $slug + '.svg'
}

function New-NewsImage {
  $svg = @'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 675" role="img" aria-label="Newsroom illustration">
  <rect width="1200" height="675" fill="#eef3f6"/>
  <circle cx="600" cy="337" r="240" fill="#dff1ef"/>
  <rect x="400" y="200" width="400" height="275" rx="18" fill="#ffffff" stroke="#0f766e" stroke-width="6"/>
  <rect x="440" y="240" width="220" height="18" rx="9" fill="#0f766e"/>
  <rect x="440" y="286" width="320" height="12" rx="6" fill="#a8c7c5"/>
  <rect x="440" y="318" width="300" height="12" rx="6" fill="#a8c7c5"/>
  <rect x="440" y="350" width="260" height="12" rx="6" fill="#a8c7c5"/>
  <circle cx="755" cy="420" r="58" fill="#0b2438"/>
  <path d="M730 420h50M755 395v50" stroke="#ffffff" stroke-width="8" stroke-linecap="round"/>
</svg>
'@
  Write-Text (Join-Path $distDir 'news-default.svg') $svg
  return '/news-default.svg'
}

# ---------------------------------------------------------------------------
# Prepare output
# ---------------------------------------------------------------------------
if (Test-Path -LiteralPath $distDir) {
  for ($attempt = 0; $attempt -lt 6 -and (Test-Path -LiteralPath $distDir); $attempt++) {
    Remove-Item -LiteralPath $distDir -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $distDir) { Start-Sleep -Milliseconds 500 }
  }
}
Ensure-Dir $distDir
foreach ($sub in @('drugs', 'categories', 'packshots', 'data', 'news')) {
  Ensure-Dir (Join-Path $distDir $sub)
}
foreach ($lang in $langs) {
  if ($lang -ne 'en') {
    foreach ($sub in @('drugs', 'categories', 'news')) {
      Ensure-Dir (Join-Path $distDir ($lang + '\' + $sub))
    }
  }
}

$template = Read-Text (Join-Path $assetsDir 'template.html')
$homeTemplate = Read-Text (Join-Path $contentDir 'home.html')
$indexTemplate = Read-Text (Join-Path $contentDir 'drugs-index.html')
$drugTemplate = Read-Text (Join-Path $contentDir 'drug.html')
$newsIndexTemplate = Read-Text (Join-Path $contentDir 'news-index.html')
$newsDetailTemplate = Read-Text (Join-Path $contentDir 'news-detail.html')
$drugs = Read-Text (Join-Path $dataDir 'drugs.json') | ConvertFrom-Json
$drugsSource = @($drugs)
$script:drugs = $drugs
$newsData = Read-Text (Join-Path $dataDir 'news.json') | ConvertFrom-Json
$news = @($newsData | Sort-Object date -Descending)
$seoPath = Join-Path $dataDir 'seo.json'
$seoData = @{}
if (Test-Path -LiteralPath $seoPath) { $seoData = Read-Text $seoPath | ConvertFrom-Json }
$conditionsPath = Join-Path $dataDir 'conditions.json'
$conditions = @()
if (Test-Path -LiteralPath $conditionsPath) {
  $parsedConditions = Read-Text $conditionsPath | ConvertFrom-Json
  foreach ($pc in $parsedConditions) { $conditions += $pc }
}
$conditionTemplate = Read-Text (Join-Path $contentDir 'condition.html')
$detailPath = Join-Path $dataDir 'drug-detail.json'
$detailData = @{}
if (Test-Path -LiteralPath $detailPath) { $detailData = Read-Text $detailPath | ConvertFrom-Json }
$assistantFaqPath = Join-Path $dataDir 'assistant-faq.json'
$assistantFaqs = @()
if (Test-Path -LiteralPath $assistantFaqPath) {
  $parsedFaqs = Read-Text $assistantFaqPath | ConvertFrom-Json
  foreach ($pf in $parsedFaqs) { $assistantFaqs += $pf }
}
$faqTopicDefs = @(
  [ordered]@{ slug = 'daraxonrasib'; label = 'Daraxonrasib'; url = '/drugs/daraxonrasib/'; group = 'drug' },
  [ordered]@{ slug = 'dordaviprone'; label = 'Dordaviprone'; url = '/drugs/dordaviprone/'; group = 'drug' },
  [ordered]@{ slug = 'vorasidenib'; label = 'Vorasidenib'; url = '/drugs/vorasidenib/'; group = 'drug' },
  [ordered]@{ slug = 'pancreatic-cancer'; label = 'Pancreatic cancer'; url = '/conditions/pancreatic-cancer/'; group = 'condition' },
  [ordered]@{ slug = 'diffuse-midline-glioma'; label = 'Diffuse midline glioma'; url = '/conditions/diffuse-midline-glioma/'; group = 'condition' },
  [ordered]@{ slug = 'idh-mutant-glioma'; label = 'IDH-mutant glioma'; url = '/conditions/idh-mutant-glioma/'; group = 'condition' }
)
function Detail-For([string]$slug) {
  $p = $detailData.PSObject.Properties[$slug]
  if ($null -ne $p) { return $p.Value }
  return $null
}
function Seo-For([string]$slug) {
  $p = $seoData.PSObject.Properties[$slug]
  if ($null -ne $p) { return $p.Value }
  return $null
}

function Answer-For($obj, [string]$lang) {
  if ($null -eq $obj) { return '' }
  if ($lang -ne 'en' -and $obj.PSObject.Properties['answer_i18n']) {
    $p = $obj.answer_i18n.PSObject.Properties[$lang]
    if ($null -ne $p -and $p.Value) { return [string]$p.Value }
  }
  if ($obj.PSObject.Properties['answer']) { return [string]$obj.answer }
  return ''
}

function Cond-Text($cond, [string]$lang, [string]$field) {
  if ($lang -ne 'en' -and $cond.PSObject.Properties['i18n']) {
    $p = $cond.i18n.PSObject.Properties[$lang]
    if ($null -ne $p -and $p.Value.PSObject.Properties[$field]) {
      $v = [string]$p.Value.PSObject.Properties[$field].Value
      if ($v) { return $v }
    }
  }
  return [string]$cond.$field
}

function Cond-Langs($cond) {
  if ($cond.PSObject.Properties['pageKind'] -and [string]$cond.pageKind -eq 'topic-cluster' -and $cond.PSObject.Properties['locales'] -and $cond.locales) {
    return @($cond.locales)
  }
  return $langs
}

function Section-Source([string]$lang, [string]$sourceName, [string]$sourceUrl) {
  if (-not $sourceUrl) { return '' }
  return '<p class="attribution">' + (Esc (T $lang 'news_source')) + ': <a href="' + (Esc $sourceUrl) + '" rel="noopener" target="_blank">' + (Esc $sourceName) + ' <span aria-hidden="true">&nearr;</span></a></p>'
}
$i18n = @{}
foreach ($lang in $langs) {
  $i18n[$lang] = Read-Text (Join-Path $i18nDir ($lang + '.json')) | ConvertFrom-Json
}

# Translated body content (news titles/summaries and medicine intro/use). English uses the source data.
$contentI18n = @{}
foreach ($lang in $langs) {
  $contentI18n[$lang] = @{}
  if ($lang -eq 'en') { continue }
  $p = Join-Path $i18nDir ('content-' + $lang + '.json')
  if (Test-Path -LiteralPath $p) { $contentI18n[$lang] = Read-Text $p | ConvertFrom-Json }
}
function News-Text([string]$lang, $item, [string]$field) {
  if ($lang -ne 'en' -and $contentI18n[$lang].news) {
    $entry = $contentI18n[$lang].news.PSObject.Properties[$item.slug]
    if ($null -ne $entry -and $null -ne $entry.Value.PSObject.Properties[$field]) {
      $v = [string]$entry.Value.PSObject.Properties[$field].Value
      if ($v) { return $v }
    }
  }
  return [string]$item.$field
}
function Drug-Text([string]$lang, $drug, [string]$field) {
  if ($lang -ne 'en' -and $contentI18n[$lang].drugs) {
    $entry = $contentI18n[$lang].drugs.PSObject.Properties[$drug.slug]
    if ($null -ne $entry -and $null -ne $entry.Value.PSObject.Properties[$field]) {
      $v = [string]$entry.Value.PSObject.Properties[$field].Value
      if ($v) { return $v }
    }
  }
  return [string]$drug.$field
}
function Cat-Label([string]$lang, [string]$name) {
  if ($lang -ne 'en' -and $contentI18n[$lang].categories) {
    $p = $contentI18n[$lang].categories.PSObject.Properties[$name]
    if ($null -ne $p -and $p.Value) { return [string]$p.Value }
  }
  return $name
}
function Form-Label([string]$lang, [string]$form) {
  if ($lang -ne 'en') {
    $key = switch ([string]$form) {
      'Tablets' { 'form_label_tablets'; break }
      'Capsules' { 'form_label_capsules'; break }
      'Injection' { 'form_label_injection'; break }
      default { '' }
    }
    if ($key) {
      $v = [string](T $lang $key)
      if ($v -and $v -ne $key) { return $v }
    }
  }
  return $form
}
$sitemapEntries = @()

$newsByDrug = @{}
foreach ($drug in $drugs) { $newsByDrug[$drug.slug] = @() }
foreach ($item in $news) {
  foreach ($drug in (Find-NewsDrugs $item)) { $newsByDrug[$drug.slug] += $item }
}
$newsToDrugCategory = @{
  'Oncology' = 'Oncology'
  'Haematology' = 'Oncology'
  'Haematological oncology' = 'Oncology'
  'Rare disease' = 'Rare disease'
  'Cardiology' = 'Cardiology'
  'Immunology' = 'Immunology'
  'Infectious disease' = 'Infectious disease'
  'Antiviral' = 'Infectious disease'
  'Anti-infective' = 'Infectious disease'
  'Tuberculosis' = 'Infectious disease'
  'Metabolism' = 'Metabolism'
  'Metabolic disease' = 'Metabolism'
  'Neurology' = 'Neurology'
  'Gastroenterology' = 'Gastroenterology'
  'Nephrology' = 'Nephrology'
  'Hepatology' = 'Hepatology'
  'Urology' = 'Urology'
  'Gynecology' = 'Gynecology'
}

$org = [ordered]@{
  '@context' = 'https://schema.org'
  '@type' = 'Organization'
  '@id' = $siteUrl + '#organization'
  name = $siteName
  legalName = $siteName
  url = $siteUrl
  email = $email
  description = 'Hong Kong-registered, not-for-profit public-interest alliance of medical experts, pharmaceutical manufacturers, API and intermediate enterprises, research institutions and universities, publishing source-attributed generic medicines information worldwide.'
  identifier = [ordered]@{ '@type' = 'PropertyValue'; name = 'Business Registration Number'; value = '77821548' }
  address = [ordered]@{ '@type' = 'PostalAddress'; streetAddress = 'Flat 2304, 23/F, Ho King Commercial Centre, 2-16 Fa Yuen Street'; addressLocality = 'Mong Kok'; addressRegion = 'Hong Kong'; addressCountry = 'HK' }
  areaServed = [ordered]@{ '@type' = 'Place'; name = 'Worldwide' }
}
$website = [ordered]@{
  '@context' = 'https://schema.org'
  '@type' = 'WebSite'
  '@id' = $siteUrl + '#website'
  url = $siteUrl
  name = $siteName
  inLanguage = 'en'
  publisher = [ordered]@{ '@id' = $siteUrl + '#organization' }
}
$homeLd = [ordered]@{ '@context' = 'https://schema.org'; '@graph' = @($org, $website) }

$categoryDesc = @{
  'Oncology' = 'Targeted therapies, inhibitors and supportive-care medicines used across tumour types.'
  'Infectious disease' = 'Antivirals, antibiotics and antimycobacterial agents recorded in public catalogues.'
  'Neurology' = 'Medicines used in seizure disorders, sleep medicine and related neurological conditions.'
  'Immunology' = 'Immunomodulatory agents described in public information.'
  'Metabolism' = 'Oral agents studied in metabolic and weight-management settings.'
  'Supportive care' = 'Medicines used alongside primary treatment to address treatment-related symptoms.'
  'Nephrology' = 'Agents used in proteinuric kidney disease, anaemia of chronic kidney disease and complement-mediated disorders.'
  'Gastroenterology' = 'Oral therapies used in inflammatory bowel disease and related conditions.'
  'Cardiology' = 'Medicines used in lipid management, amyloid cardiomyopathy and cardiovascular care.'
  'Rare disease' = 'Therapies described for rare and genetic conditions.'
  'Gynecology' = 'Hormonal therapies used in gynecological conditions.'
  'Hepatology' = 'Agents investigated in chronic liver disease.'
  'Urology' = 'Medicines used for lower urinary tract symptoms.'
}

$categories = @()
foreach ($drug in $drugs) {
  if ($categories -notcontains $drug.category) { $categories += $drug.category }
}
$categories = $categories | Sort-Object

$packshotPaths = @{}
foreach ($drug in $drugs) { $packshotPaths[$drug.slug] = New-Packshot $drug }
$newsImagePath = New-NewsImage
$newsImagePath = New-NewsImage

# ---------------------------------------------------------------------------
# Per-language output
# ---------------------------------------------------------------------------
foreach ($lang in $langs) {
  $prefix = BasePath $lang
  $langConditions = @($conditions | Where-Object { $lang -in (Cond-Langs $_) })

  # Local translated copies so every downstream renderer uses this language's text.
  $news = @($newsData | Sort-Object date -Descending | ForEach-Object {
    $t = [pscustomobject]@{
      title = (News-Text $lang $_ 'title')
      slug = $_.slug
      date = $_.date
      category = $_.category
      summary = (News-Text $lang $_ 'summary')
      sourceName = $_.sourceName
      sourceUrl = $_.sourceUrl
    }
    $t
  })
  $drugs = @($drugsSource | ForEach-Object {
    $t = [pscustomobject]@{
      name = $_.name
      slug = $_.slug
      category = $_.category
      form = (Form-Label $lang ([string]$_.form))
      strengths = $_.strengths
      intro = (Drug-Text $lang $_ 'intro')
      use = (Drug-Text $lang $_ 'use')
      source = $_.source
      tier = if ($_.PSObject.Properties['tier']) { [string]$_.tier } else { 'C' }
      sourceType = if ($_.PSObject.Properties['sourceType']) { [string]$_.sourceType } else { 'manufacturer catalogue' }
      sourceUrl = if ($_.PSObject.Properties['sourceUrl']) { [string]$_.sourceUrl } else { '' }
      reviewed = $_.reviewed
    }
    $t
  })
  $script:drugs = $drugs

  function Alts-For([string]$path, $allowed = $null) {
    $map = @{}
    $target = if ($null -eq $allowed) { $langs } else { @($allowed) }
    foreach ($l in $target) { $map[$l] = PageUrl $l $path }
    return $map
  }


  # Home
  $alt = Alts-For '/'
  $categoryCards = ''
  foreach ($category in ($categories | Sort-Object { @($drugs | Where-Object { $_.category -eq $category }).Count } -Descending)) {
    $count = @($drugs | Where-Object { $_.category -eq $category }).Count
    $slug = Category-Slug $category
    $categoryCards += '<a class="category-card" href="' + (Esc $prefix) + '/categories/' + (Esc $slug) + '/"><strong>' + (Esc (Cat-Label $lang $category)) + '</strong><span>' + $count + ' ' + (Esc (T $lang 'stat_profiles')) + '</span></a>'
  }
  $featuredSlugs = @('sotorasib', 'venetoclax', 'orforglipron', 'sparsentan', 'ibrutinib', 'lemborexant')
  $featuredHtml = ''
  foreach ($slug in $featuredSlugs) {
    $match = @($drugs | Where-Object { $_.slug -eq $slug })
    if ($match.Count -gt 0) { $featuredHtml += Drug-Card $match[0] $lang }
  }
  $homePairs = @(
    [ordered]@{ q = (T $lang 'fq1_q'); a = (T $lang 'fq1_a') },
    [ordered]@{ q = (T $lang 'fq2_q'); a = (T $lang 'fq2_a') },
    [ordered]@{ q = (T $lang 'fq3_q'); a = (T $lang 'fq3_a') },
    [ordered]@{ q = (T $lang 'fq4_q'); a = (T $lang 'fq4_a') }
  )
  $homeFaq = Faq-Items $lang $homePairs
  $audienceCount = @([regex]::Matches($homeTemplate, '<article class="audience-card">')).Count
  $homeBody = $homeTemplate.Replace('{{STAT_PROFILES}}', [string]$drugs.Count).Replace('{{STAT_AREAS}}', [string]$categories.Count).Replace('{{STAT_AUDIENCES}}', [string]$audienceCount).Replace('{{CATEGORY_CARDS}}', $categoryCards).Replace('{{FEATURED}}', $featuredHtml).Replace('{{HOME_FAQ}}', $homeFaq.Html)
  $homeLdForLang = With-FaqLd $homeLd $homeFaq.Entities
  $homeTitle = if ($lang -eq 'en') { 'Generic medicines information worldwide | ' + $siteName } else { (T $lang 'hero_title') + ' | ' + $siteName }
  Write-Text (OutPath $lang 'index.html') (Render-Page $lang $homeTitle (T $lang 'hero_lede') (PageUrl $lang '/') $alt $homeBody $homeLdForLang 'page-home' 'home')
  Add-Sitemap (PageUrl $lang '/') $buildDate

  # Medicine index
  $alt = Alts-For '/drugs/'
  $chips = '<button class="chip" type="button" data-category-chip="" aria-pressed="true">' + (Esc (T $lang 'chip_all')) + '</button>'
  foreach ($category in $categories) {
    $chips += '<button class="chip" type="button" data-category-chip="' + (Esc $category) + '" aria-pressed="false">' + (Esc (Cat-Label $lang $category)) + '</button>'
  }
  $allCards = ''
  foreach ($drug in $drugs) { $allCards += Drug-Card $drug $lang }
  $indexBody = $indexTemplate.Replace('{{CHIPS}}', $chips).Replace('{{COUNT}}', [string]$drugs.Count).Replace('{{CARDS}}', $allCards)
  Write-Text (OutPath $lang 'drugs\index.html') (Render-Page $lang ((T $lang 'idx_title') + ' | ' + $siteName) (T $lang 'idx_lede') (PageUrl $lang '/drugs/') $alt $indexBody $null 'page-index' 'medicines')
  Add-Sitemap (PageUrl $lang '/drugs/') $buildDate

  # News index
  $alt = Alts-For '/news/'
  $newsCategories = @()
  foreach ($item in $news) {
    if ($newsCategories -notcontains $item.category) { $newsCategories += $item.category }
  }
  $newsChips = '<button class="chip" type="button" data-news-chip="" aria-pressed="true">' + (Esc (T $lang 'news_all')) + '</button>'
  foreach ($category in ($newsCategories | Sort-Object)) {
    $newsChips += '<button class="chip" type="button" data-news-chip="' + (Esc $category) + '" aria-pressed="false">' + (Esc (Cat-Label $lang $category)) + '</button>'
  }
  $newsCards = ''
  foreach ($item in $news) {
    $matched = @(Find-NewsDrugs $item)
    $extraTerms = ''
    foreach ($drug in $matched) { $extraTerms += ' ' + $drug.name }
    $searchText = [regex]::Replace(($item.title + ' ' + $item.summary + ' ' + $item.category + $extraTerms), '\s+', ' ').Trim().ToLower()
    $itemUrl = PageUrl $lang ('/news/' + $item.slug + '/')
    $newsCards += '<article class="news-card" data-news-card data-news-category="' + (Esc $item.category) + '" data-news-search="' + (Esc $searchText) + '"><div class="news-card-top"><span class="tag">' + (Esc (Cat-Label $lang $item.category)) + '</span><time datetime="' + (Esc $item.date) + '">' + (Esc $item.date) + '</time></div><h2><a href="' + (Esc $itemUrl) + '">' + (Esc $item.title) + '</a></h2><p>' + (Esc $item.summary) + '</p><div class="news-card-foot"><span>' + (Esc $item.sourceName) + '</span><a href="' + (Esc $itemUrl) + '">' + (Esc (T $lang 'news_read')) + ' &rarr;</a></div></article>'
  }
  $newsIndexBody = $newsIndexTemplate.Replace('{{NEWS_CHIPS}}', $newsChips).Replace('{{NEWS_CARDS}}', $newsCards).Replace('__COUNT__', [string]$news.Count)
  $newsIndexLd = [ordered]@{ '@context' = 'https://schema.org'; '@type' = 'CollectionPage'; name = (T $lang 'news_title'); url = (PageUrl $lang '/news/'); description = (T $lang 'news_lede'); publisher = [ordered]@{ '@id' = $siteUrl + '#organization' } }
  Write-Text (OutPath $lang 'news\index.html') (Render-Page $lang ((T $lang 'news_title') + ' | ' + $siteName) (T $lang 'news_lede') (PageUrl $lang '/news/') $alt $newsIndexBody $newsIndexLd 'page-news-index' 'news')
  Add-Sitemap (PageUrl $lang '/news/') $buildDate

  # News detail pages
  foreach ($item in $news) {
    $path = '/news/' + $item.slug + '/'
    $canonical = PageUrl $lang $path
    $alt = Alts-For $path
    $matched = @(Find-NewsDrugs $item)

    $tagHtml = ''
    foreach ($drug in $matched) {
      $tagHtml += '<a class="tag tag-drug" href="' + (Esc (DrugUrl $drug $lang)) + '">' + (Esc $drug.name) + ' ' + (Esc (T $lang 'news_profile')) + ' &nearr;</a>'
    }
    $tagHtml += '<span class="tag tag-plain">' + (Esc (Cat-Label $lang $item.category)) + '</span>'

    $mappedCategory = [string]$newsToDrugCategory[$item.category]
    $exploreMode = ($matched.Count -eq 0)
    $sideDrugs = @()
    if ($exploreMode -and $mappedCategory) {
      $sideDrugs = @($drugs | Where-Object { $_.category -eq $mappedCategory } | Select-Object -First 3)
    } elseif (-not $exploreMode) {
      $sideDrugs = @($matched | Select-Object -First 3)
    }
    $medicineLinks = ''
    foreach ($drug in $sideDrugs) {
      $medicineLinks += '<li><a href="' + (Esc (DrugUrl $drug $lang)) + '">' + (Esc $drug.name) + '</a></li>'
    }
    if (-not $medicineLinks) {
      $medicineLinks = '<li><a href="' + (Esc (PageUrl $lang '/drugs/')) + '">' + (Esc (T $lang 'footer_medicine_index')) + '</a></li>'
    }
    $sideHeading = if ($exploreMode) { (T $lang 'news_explore_profiles') } else { (T $lang 'news_medicines') }

    $relatedNews = @($news | Where-Object { $_.category -eq $item.category -and $_.slug -ne $item.slug } | Select-Object -First 4)
    if ($relatedNews.Count -lt 4) {
      $extraNews = @($news | Where-Object { $_.category -ne $item.category -and $_.slug -ne $item.slug } | Select-Object -First (4 - $relatedNews.Count))
      $relatedNews = @($relatedNews) + @($extraNews)
    }
    $relatedNewsHtml = ''
    foreach ($related in $relatedNews) {
      $relatedNewsHtml += '<li><time datetime="' + (Esc $related.date) + '">' + (Esc $related.date) + '</time><a href="' + (Esc (PageUrl $lang ('/news/' + $related.slug + '/'))) + '">' + (Esc $related.title) + '</a></li>'
    }

    $notice = ''
    if ($lang -ne 'en') { $notice = '<p class="translation-notice">' + (Esc (T $lang 'news_translation_notice')) + '</p>' }

    $newsCtxMap = @{ date = $item.date; area = (Cat-Label $lang $item.category); source = [string]$item.sourceName }
    $newsCtxHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'news_ctx_title')) + '</h2><p>' + (Esc (Fmt (T $lang 'news_ctx_text') $newsCtxMap)) + '</p>'
    if ($matched.Count -gt 0) {
      $newsCtxHtml += '<p>' + (Esc (T $lang 'news_medicines')) + ': '
      $ctxLinks = @()
      foreach ($d in $matched | Select-Object -First 6) {
        $ctxLinks += '<a href="' + (Esc (DrugUrl $d $lang)) + '">' + (Esc $d.name) + '</a>'
      }
      $newsCtxHtml += ($ctxLinks -join ', ') + '.</p>'
    }
    $linkedConditions = @($langConditions | Where-Object { $_.PSObject.Properties['news'] -and (@($_.news) -contains $item.slug) })
    if ($linkedConditions.Count -gt 0) {
      $condAnchors = @()
      foreach ($rc in ($linkedConditions | Select-Object -First 3)) {
        $condAnchors += '<a href="' + (Esc (PageUrl $lang ('/conditions/' + [string]$rc.slug + '/'))) + '">' + (Esc (Cond-Text $rc $lang 'h1')) + '</a>'
      }
      $newsCtxHtml += '<p>' + (Esc (T $lang 'context_condition_link')) + ': ' + ($condAnchors -join ', ') + '.</p>'
    }
    $newsCtxHtml += '</section>'
    $newsFaq = Faq-Items $lang @(
      [ordered]@{ q = (T $lang 'fq3_q'); a = (Fmt (T $lang 'news_fq_a') $newsCtxMap) },
      [ordered]@{ q = (T $lang 'fq4_q'); a = (T $lang 'fq4_a') }
    )

    $body = $newsDetailTemplate
    $body = $body.Replace('{{NEWS_CONTEXT}}', $newsCtxHtml)
    $body = $body.Replace('{{NEWS_FAQ}}', $newsFaq.Html)
    $body = $body.Replace('{{NEWS_TITLE}}', (Esc $item.title))
    $body = $body.Replace('{{NEWS_DATE}}', (Esc $item.date))
    $body = $body.Replace('{{NEWS_CATEGORY}}', (Esc (Cat-Label $lang $item.category)))
    $body = $body.Replace('{{NEWS_SUMMARY}}', (Esc $item.summary))
    $body = $body.Replace('{{SOURCE_NAME}}', (Esc $item.sourceName))
    $body = $body.Replace('{{SOURCE_URL}}', (Esc $item.sourceUrl))
    $body = $body.Replace('{{NEWS_TAGS}}', $tagHtml)
    $body = $body.Replace('{{MEDICINE_LINKS}}', $medicineLinks)
    $body = $body.Replace('{{T_news_medicines}}', (Esc $sideHeading))
    $body = $body.Replace('{{T_news_side_eyebrow}}', (Esc $(if ($exploreMode) { (T $lang 'footer_explore') } else { (T $lang 'news_explore') })))
    $body = $body.Replace('{{RELATED_NEWS}}', $relatedNewsHtml)
    $body = $body.Replace('{{TRANSLATION_NOTICE}}', $notice)
    $body = $body.Replace('{{NEWS_INDEX_URL}}', (Esc (PageUrl $lang '/news/')))

    $about = @()
    foreach ($drug in $matched) {
      $about += [ordered]@{ '@type' = 'MedicalEntity'; name = $drug.name; description = $drug.intro; url = (DrugUrl $drug $lang) }
    }
    if ($about.Count -eq 0) {
      $about += [ordered]@{ '@type' = 'MedicalEntity'; name = (Cat-Label $lang $item.category); url = (PageUrl $lang ('/categories/' + (Category-Slug $item.category) + '/')) }
    }
    $ldArticle = [ordered]@{
      '@context' = 'https://schema.org'
      '@type' = 'NewsArticle'
      headline = $item.title
      description = $item.summary
      datePublished = ($item.date + 'T00:00:00+00:00')
      dateModified = ($item.date + 'T00:00:00+00:00')
      author = [ordered]@{ '@type' = 'Organization'; name = $siteName; url = $siteUrl }
      publisher = [ordered]@{ '@id' = ($siteUrl + '#organization') }
      mainEntityOfPage = $canonical
      url = $canonical
      inLanguage = $htmlLang[$lang]
      articleSection = $item.category
      isAccessibleForFree = $true
      about = $about
      citation = [ordered]@{ '@type' = 'CreativeWork'; name = [string]$item.sourceName; url = [string]$item.sourceUrl }
      isBasedOn = [string]$item.sourceUrl
      breadcrumb = [ordered]@{
        '@type' = 'BreadcrumbList'
        itemListElement = @(
          [ordered]@{ '@type' = 'ListItem'; position = 1; name = 'Home'; item = (PageUrl $lang '/') },
          [ordered]@{ '@type' = 'ListItem'; position = 2; name = (T $lang 'news_title'); item = (PageUrl $lang '/news/') },
          [ordered]@{ '@type' = 'ListItem'; position = 3; name = $item.title; item = $canonical }
        )
      }
    }
    $articleImagePath = $newsImagePath
    if ($matched.Count -gt 0) { $articleImagePath = $packshotPaths[$matched[0].slug] }
    $articleImageUrl = $siteUrl + $articleImagePath
    $ldArticle['image'] = @($articleImageUrl)
    $articleTime = $item.date + 'T00:00:00+00:00'
    $extraMeta = '<meta property="article:published_time" content="' + (Esc $articleTime) + '"><meta property="article:modified_time" content="' + (Esc $articleTime) + '">'

    $title = $item.title
    if ($item.title.Length -le 45) { $title = $item.title + ' | ' + $siteName }
    $ldArticleOut = With-FaqLd $ldArticle $newsFaq.Entities
    Write-Text (OutPath $lang ('news\' + $item.slug + '\index.html')) (Render-Page $lang $title $item.summary $canonical $alt $body $ldArticleOut 'page-news-detail' 'news' 'article' $articleImageUrl $extraMeta)
    Add-Sitemap $canonical $buildDate
  }

  # Categories overview
  $alt = Alts-For '/categories/'
  $overviewCards = ''
  foreach ($category in ($categories | Sort-Object)) {
    $count = @($drugs | Where-Object { $_.category -eq $category }).Count
    $slug = Category-Slug $category
    $desc = $categoryDesc[$category]
    if (-not $desc) { $desc = 'Public-source medicine profiles.' }
    $overviewCards += '<article class="audience-card"><h3><a href="' + (Esc $prefix) + '/categories/' + (Esc $slug) + '/">' + (Esc (Cat-Label $lang $category)) + ' <span aria-hidden="true">&rarr;</span></a></h3><p>' + (Esc $desc) + '</p><p class="card-meta">' + $count + ' ' + (Esc (T $lang 'stat_profiles')) + '</p></article>'
  }
  $overviewBody = @'
<section class="page-hero"><div class="shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="{{BASE}}/">{{T_breadcrumb_home}}</a><span aria-hidden="true">/</span><span aria-current="page">{{T_breadcrumb_categories}}</span></nav><p class="eyebrow">{{T_cov_eyebrow}}</p><h1>{{T_cov_title}}</h1><p class="page-lede">{{T_cov_lede}}</p></div></section><section class="section section-compact"><div class="shell"><div class="audience-grid">{{CARDS}}</div></div></section>
'@
  $overviewBody = $overviewBody.Replace('{{CARDS}}', $overviewCards)
  Write-Text (OutPath $lang 'categories\index.html') (Render-Page $lang ((T $lang 'cov_title') + ' | ' + $siteName) (T $lang 'cov_lede') (PageUrl $lang '/categories/') $alt $overviewBody $null 'page-categories' 'categories')
  Add-Sitemap (PageUrl $lang '/categories/') $buildDate

  # Category pages
  foreach ($category in $categories) {
    $slug = Category-Slug $category
    $path = '/categories/' + $slug + '/'
    $alt = Alts-For $path
    $items = @($drugs | Where-Object { $_.category -eq $category })
    $cards = ''
    foreach ($item in $items) { $cards += Drug-Card $item $lang }
    $desc = $categoryDesc[$category]
    if (-not $desc) { $desc = 'Public-source medicine profiles.' }
    $condLinks = ''
    foreach ($citem in @($langConditions | Where-Object { $_.PSObject.Properties['area'] -and $_.area -eq $category })) {
      $condLinks += '<li><a href="' + (Esc (PageUrl $lang ('/conditions/' + $citem.slug + '/'))) + '">' + (Esc (Cond-Text $citem $lang 'h1')) + ' <span aria-hidden="true">&rarr;</span></a></li>'
    }
    $condBlock = ''
    if ($condLinks) {
      $condBlock = '<section class="prose-card"><h2>' + (Esc (T $lang 'conditions_title')) + '</h2><ul>' + $condLinks + '</ul></section>'
    }
    $condCount = @($langConditions | Where-Object { $_.PSObject.Properties['area'] -and $_.area -eq $category }).Count
    $catNews = @($news | Where-Object { $_.category -eq $category } | Select-Object -First 3)
    $catCtxMap = @{ area = (Cat-Label $lang $category); count = $items.Count; cond_count = $condCount; news_count = $catNews.Count }
    $catCtxHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'cat_ctx_title')) + '</h2><p>' + (Esc (Fmt (T $lang 'cat_ctx_text') $catCtxMap)) + '</p>'
    if ($catNews.Count -gt 0) {
      $catCtxHtml += '<h3>' + (Esc (T $lang 'news_related')) + '</h3><ul>'
      foreach ($nitem in $catNews) {
        $catCtxHtml += '<li><time datetime="' + (Esc $nitem.date) + '">' + (Esc $nitem.date) + '</time><a href="' + (Esc (PageUrl $lang ('/news/' + $nitem.slug + '/'))) + '">' + (Esc (News-Text $lang $nitem 'title')) + '</a></li>'
      }
      $catCtxHtml += '</ul>'
    }
    $catCtxHtml += '<p><a href="' + (Esc (PageUrl $lang '/faq/')) + '">' + (Esc (T $lang 'faq_hub_title')) + ' <span aria-hidden="true">&rarr;</span></a></p></section>'
    $catFaq = Faq-Items $lang @(
      [ordered]@{ q = (T $lang 'cat_fq1_q'); a = (Fmt (T $lang 'cat_fq1_a') $catCtxMap) },
      [ordered]@{ q = (T $lang 'fq3_q'); a = (T $lang 'fq3_a') },
      [ordered]@{ q = (T $lang 'fq4_q'); a = (T $lang 'fq4_a') }
    )
    $body = @'
<section class="page-hero"><div class="shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="{{BASE}}/">{{T_breadcrumb_home}}</a><span aria-hidden="true">/</span><a href="{{BASE}}/categories/">{{T_breadcrumb_categories}}</a><span aria-hidden="true">/</span><span aria-current="page">__CAT__</span></nav><p class="eyebrow">{{T_cat_breadcrumb}}</p><h1>__CAT__</h1><p class="page-lede">__DESC__</p></div></section><section class="section section-compact"><div class="shell"><p class="result-count">__COUNT__ __T_COUNT__</p><div class="card-grid">__CARDS__</div>__CTX_BLOCK____COND_BLOCK____FAQ_BLOCK__<p class="scope-note">{{T_cat_scope}}</p></div></section>
'@
    $body = $body.Replace('__CAT__', (Esc (Cat-Label $lang $category))).Replace('__DESC__', (Esc $desc)).Replace('__COUNT__', [string]$items.Count).Replace('__T_COUNT__', (Esc (T $lang 'cat_count'))).Replace('__CARDS__', $cards).Replace('__CTX_BLOCK__', $catCtxHtml).Replace('__COND_BLOCK__', $condBlock).Replace('__FAQ_BLOCK__', $catFaq.Html)
    $catLabel = Cat-Label $lang $category
    $catTitle = $catLabel + ' | ' + $siteName
    $catMetaDesc = $desc
    if ($lang -ne 'en') {
      $catTitle = Fmt (T $lang 'cat_title_tpl') @{ category = $catLabel }
      $catMetaDesc = Fmt (T $lang 'cat_desc_tpl') @{ desc = $desc; count = $items.Count }
    }
    $ld = [ordered]@{ '@context' = 'https://schema.org'; '@type' = 'CollectionPage'; name = $catLabel; url = (PageUrl $lang $path); description = $catMetaDesc }
    $ldOut = With-FaqLd $ld $catFaq.Entities
    Write-Text (OutPath $lang ('categories\' + $slug + '\index.html')) (Render-Page $lang $catTitle $catMetaDesc (PageUrl $lang $path) $alt $body $ldOut 'page-category' 'categories')
    Add-Sitemap (PageUrl $lang $path) $buildDate
  }

  function Source-Type-Label([string]$lang, $drug) {
    $tier = if ($drug.PSObject.Properties['tier']) { [string]$drug.tier } else { 'C' }
    if ($tier -eq 'A') { return (T $lang 'source_type_tier_a') }
    if ($tier -eq 'B') { return (T $lang 'source_type_tier_b') }
    return (T $lang 'source_type_tier_c')
  }

  function Drug-Quick-Answer($drug, $lang, $seo) {
    if ($null -ne $seo) {
      $sourced = Answer-For $seo $lang
      if ($sourced) { return $sourced }
    }
    $tpl = (T $lang 'inn_quick_answer')
    $strengthsText = (@($drug.strengths) | ForEach-Object { [string]$_ }) -join ', '
    return $tpl.Replace('{name}', [string]$drug.name).Replace('{category}', (Cat-Label $lang ([string]$drug.category))).Replace('{intro}', (Drug-Text $lang $drug 'intro')).Replace('{form}', (Form-Label $lang ([string]$drug.form))).Replace('{strengths}', $strengthsText)
  }

  # Medicine detail pages on per-drug hostnames
  foreach ($drug in $drugs) {
    $slug = $drug.slug
    $canonical = DrugUrl $drug $lang
    $alt = @{}
    foreach ($l in $langs) { $alt[$l] = DrugUrl $drug $l }
    $catSlug = Category-Slug $drug.category
    $strengthHtml = ''
    foreach ($strength in $drug.strengths) { $strengthHtml += '<span class="tag tag-alt">' + (Esc $strength) + '</span> ' }

    $related = @($drugs | Where-Object { $_.category -eq $drug.category -and $_.slug -ne $slug } | Select-Object -First 3)
    if ($related.Count -lt 3) {
      $extra = @($drugs | Where-Object { $_.category -ne $drug.category -and $_.slug -ne $slug } | Select-Object -First (3 - $related.Count))
      $related = @($related) + @($extra)
    }
    $relatedHtml = ''
    foreach ($item in $related) {
      $relatedHtml += '<li><a href="' + (Esc (DrugUrl $item $lang)) + '">' + (Esc $item.name) + '</a></li>'
    }

    $emailBody = 'Hello,' + "`n`n" + 'I would like to request general information about ' + $drug.name + ' (INN).' + "`n`n" + 'Please note: I am not requesting a price, quotation, offer, prescription or delivery.' + "`n`n" + 'Regards,' + "`n"
    $emailHref = Get-EmailLink ('Information request - ' + $drug.name) $emailBody
    $waHref = Get-WhatsappLink ('Hello ' + $whatsappHandle + ', I have a general information question about generic medicines. I am not requesting a price or an order.')

    $notice = ''
    if ($lang -ne 'en') { $notice = '<p class="translation-notice">{{T_translation_notice}}</p>' }

    # Optional sourced SEO context block (public-regulatory facts, attributed, no brand names in headings).
    $seo = Seo-For $slug
    $seoContextHtml = ''
    if ($null -ne $seo -and $seo.context) {
      $src = '<a href="' + (Esc $seo.sourceUrl) + '" rel="noopener" target="_blank">' + (Esc $seo.sourceName) + ' <span aria-hidden="true">&nearr;</span></a>'
      $condLink = ''
      if ($seo.PSObject.Properties['condition'] -and $seo.condition) {
        $condMatch = @($langConditions | Where-Object { $_.slug -eq [string]$seo.condition })
        if ($condMatch.Count -gt 0) {
          $condLink = '<p><a href="' + (Esc (PageUrl $lang ('/conditions/' + [string]$seo.condition + '/'))) + '">' + (Esc (T $lang 'context_condition_link')) + ': ' + (Esc (Cond-Text $condMatch[0] $lang 'h1')) + ' &rarr;</a></p>'
        }
      }
      $seoContextHtml = '<section class="prose-card" aria-labelledby="context-title"><h2 id="context-title">' + (Esc (T $lang 'context_title')) + '</h2><p>' + (Esc $seo.context) + '</p><p class="attribution">' + (Esc (T $lang 'context_attribution')) + ' ' + $src + '.</p>' + $condLink + '</section>'
    }

    # Bidirectional links: INN profile -> therapeutic-area / disease decision pages.
    $conditionLinksHtml = ''
    $linkedCondSlugs = @()
    $areaCondSlug = Category-Slug $drug.category
    if (@($langConditions | Where-Object { $_.slug -eq $areaCondSlug }).Count -gt 0) { $linkedCondSlugs += $areaCondSlug }
    if ($null -ne $seo -and $seo.PSObject.Properties['condition'] -and $seo.condition) {
      $dslug = [string]$seo.condition
      if ($linkedCondSlugs -notcontains $dslug -and @($langConditions | Where-Object { $_.slug -eq $dslug }).Count -gt 0) { $linkedCondSlugs += $dslug }
    }
    $topicClusters = @($langConditions | Where-Object {
      $_.PSObject.Properties['pageKind'] -and [string]$_.pageKind -eq 'topic-cluster' -and
      $_.PSObject.Properties['drugs'] -and @($_.drugs) -contains $slug
    } | Select-Object -First 2)
    foreach ($tc in $topicClusters) {
      if ($linkedCondSlugs -notcontains [string]$tc.slug) { $linkedCondSlugs += [string]$tc.slug }
    }
    if ($linkedCondSlugs.Count -gt 0) {
      $clHtml = ''
      foreach ($cslug in $linkedCondSlugs) {
        $cm = @($langConditions | Where-Object { $_.slug -eq $cslug })[0]
        $clHtml += '<li><a href="' + (Esc (PageUrl $lang ('/conditions/' + $cslug + '/'))) + '">' + (Esc (Cond-Text $cm $lang 'h1')) + '</a></li>'
      }
      if ($lang -eq 'en' -and @('daraxonrasib', 'dordaviprone', 'vorasidenib') -contains $slug) {
        $clHtml += '<li><a href="' + (Esc (PageUrl 'en' ('/faq/' + $slug + '/'))) + '">' + (Esc $drug.name) + ' FAQ</a></li>'
      }
      $conditionLinksHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'conditions_title')) + '</h2><ul>' + $clHtml + '</ul></section>'
    }

    # Deep-dive detail modules (11 sections) for selected medicines, from public regulatory labels.
    $detail = Detail-For $slug
    $detailTocHtml = ''
    $detailBodyHtml = ''
    if ($null -ne $detail) {
      $tocItems = New-Object System.Collections.ArrayList
      $sections = New-Object System.Collections.ArrayList
      $faqLd = New-Object System.Collections.ArrayList
      $idx = 0
      foreach ($mod in $detail.modules) {
        $idx++
        $anchor = 'detail-' + [string]$mod.id
        $mTitle = [string]$mod.title
        [void]$tocItems.Add('<li><a href="#' + $anchor + '">' + (Esc $mTitle) + '</a></li>')
        $inner = ''
        if ($mod.PSObject.Properties['faqs']) {
          foreach ($f in $mod.faqs) {
            $inner += '<div class="faq-item"><h3>' + (Esc $f.q) + '</h3><p>' + (Esc $f.a) + '</p></div>'
            [void]$faqLd.Add([ordered]@{ '@type'='Question'; name=[string]$f.q; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=[string]$f.a } })
          }
        } elseif ($mod.PSObject.Properties['refs']) {
          $inner += '<ul class="detail-refs">'
          foreach ($r in $mod.refs) {
            $inner += '<li><a href="' + (Esc $r.url) + '" rel="noopener" target="_blank">' + (Esc $r.name) + ' <span aria-hidden="true">&nearr;</span></a></li>'
          }
          $inner += '</ul>'
        } else {
          $pIdx = 0
          foreach ($p in $mod.paragraphs) {
            $inner += '<p>' + (Esc $p) + '</p>'
            if ($pIdx -eq 0 -and $null -ne $seo -and $seo.sourceUrl) {
              $inner += Section-Source $lang ([string]$seo.sourceName) ([string]$seo.sourceUrl)
            }
            $pIdx++
          }
          if ($mod.PSObject.Properties['facts']) {
            $inner += '<dl class="fact-list">'
            foreach ($fact in $mod.facts) { $inner += '<div><dt>' + (Esc $fact.k) + '</dt><dd>' + (Esc $fact.v) + '</dd></div>' }
            $inner += '</dl>'
          }
          if ($mod.PSObject.Properties['note'] -and $mod.note) { $inner += '<p class="detail-sub">' + (Esc $mod.note) + '</p>' }
        }
        [void]$sections.Add('<section class="prose-card section-anchor" id="' + $anchor + '"><h2>' + (Esc $mTitle) + '</h2>' + $inner + '</section>')
      }
      $detailTocHtml = '<nav class="drug-toc" aria-label="On this page"><h2>' + (Esc (T $lang 'detail_toc_title')) + '</h2><ol>' + ($tocItems -join '') + '</ol></nav>'
      $detailNotice = ''
      if ($lang -ne 'en') { $detailNotice = '<p class="translation-notice">' + (Esc (T $lang 'news_translation_notice')) + '</p>' }
      $faqScript = ''
      if ($faqLd.Count -gt 0) {
        $faqGraph = [ordered]@{ '@context'='https://schema.org'; '@type'='FAQPage'; mainEntity=$faqLd.ToArray() }
        $faqScript = Get-LdScript $faqGraph
      }
      $detailBodyHtml = $faqScript + $detailNotice + ($sections -join '')
      $script:detailFaqLd = $faqLd.ToArray()
    } else {
      $script:detailFaqLd = @()
    }

    $body = $drugTemplate
    $h1Text = $drug.name
    if ($null -ne $seo -and $lang -eq 'en' -and $seo.h1) { $h1Text = [string]$seo.h1 }
    $body = $body.Replace('<h1>{{NAME}}</h1>', '<h1>' + (Esc $h1Text) + '</h1>')
    $body = $body.Replace('{{DETAIL_TOC}}', $detailTocHtml)
    $body = $body.Replace('{{DETAIL_BODY}}', $detailBodyHtml)
    $body = $body.Replace('{{SEO_CONTEXT}}', $seoContextHtml)
    $body = $body.Replace('{{CONDITION_LINKS}}', $conditionLinksHtml)
    $sourceTypeText = Source-Type-Label $lang $drug
    $drugTierAUrl = ''
    if ($drug.PSObject.Properties['tier'] -and [string]$drug.tier -eq 'A' -and $drug.PSObject.Properties['sourceUrl'] -and $drug.sourceUrl) {
      $drugTierAUrl = [string]$drug.sourceUrl
    }
    $ansText = Drug-Quick-Answer $drug $lang $seo
    $geoSourceHtml = ''
    if ($drugTierAUrl -and $null -ne $seo -and $seo.sourceName) {
      $geoSourceHtml = '<p class="geo-source">' + (Esc (T $lang 'context_attribution')) + ' <a href="' + (Esc $drugTierAUrl) + '" rel="noopener" target="_blank">' + (Esc ([string]$seo.sourceName)) + ' <span aria-hidden="true">&nearr;</span></a> &middot; <time datetime="' + (Esc ([string]$drug.reviewed)) + '">' + (Esc ([string]$drug.reviewed)) + '</time></p>'
    }
    $geoAnswerHtml = '<div class="geo-answer"><p class="eyebrow">' + (Esc (T $lang 'quick_answer_heading')) + '</p><p>' + (Esc $ansText) + '</p>' + $geoSourceHtml + '<p class="body-notice">' + (Esc (T $lang 'footer_notice_text')) + '</p></div>'
    $body = $body.Replace('{{GEO_ANSWER}}', $geoAnswerHtml)
    $sourceTypeCell = (Esc $sourceTypeText)
    if ($drugTierAUrl) {
      $sourceTypeCell = '<a href="' + (Esc $drugTierAUrl) + '" rel="noopener" target="_blank">' + (Esc $sourceTypeText) + ' <span aria-hidden="true">&nearr;</span></a>'
    }
    $strengthsPlain = (@($drug.strengths) | ForEach-Object { [string]$_ }) -join ', '
    $keyRows = @(
      @{ K = (T $lang 'active_ingredient'); V = (Esc ([string]$drug.name)) },
      @{ K = (T $lang 'dosage_form'); V = (Esc (Form-Label $lang ([string]$drug.form))) },
      @{ K = (T $lang 'strengths'); V = (Esc $strengthsPlain) },
      @{ K = (T $lang 'therapeutic_area'); V = (Esc (Cat-Label $lang $drug.category)) },
      @{ K = (T $lang 'last_reviewed'); V = '<time datetime="' + (Esc ([string]$drug.reviewed)) + '">' + (Esc ([string]$drug.reviewed)) + '</time>' },
      @{ K = (T $lang 'source_type'); V = $sourceTypeCell }
    )
    $keyTbody = ''
    foreach ($row in $keyRows) { $keyTbody += '<tr><th scope="row">' + (Esc $row.K) + '</th><td>' + $row.V + '</td></tr>' }
    $keyFactsHtml = '<section aria-labelledby="key-facts-title"><h2 id="key-facts-title">' + (Esc (T $lang 'key_facts_heading')) + '</h2><div class="table-wrap"><table><tbody>' + $keyTbody + '</tbody></table></div></section>'
    $body = $body.Replace('{{KEY_FACTS}}', $keyFactsHtml)
    $body = $body.Replace('{{NAME}}', (Esc $drug.name))
    $body = $body.Replace('{{CATEGORY}}', (Esc (Cat-Label $lang $drug.category)))
    $body = $body.Replace('{{FORM}}', (Esc (Form-Label $lang ([string]$drug.form))))
    $body = $body.Replace('{{STRENGTHS}}', $strengthHtml.Trim())
    $body = $body.Replace('{{INTRO}}', (Esc $drug.intro))
    $body = $body.Replace('{{USE}}', (Esc $drug.use))
    $body = $body.Replace('{{REVIEWED}}', (Esc $drug.reviewed))
    $body = $body.Replace('{{IMG_SRC}}', (Esc $packshotPaths[$slug]))
    $body = $body.Replace('{{PACKSHOT_ALT}}', (Esc (T $lang 'packshot_alt')))
    $body = $body.Replace('{{EMAIL_HREF}}', (Esc $emailHref))
    $body = $body.Replace('{{WA_HREF}}', (Esc $waHref))
    $body = $body.Replace('{{ENQUIRY_URL}}', (Esc ((PageUrl $lang '/contact/') + '#enquiry')))
    $drugNewsHtml = ''
    foreach ($item in (@($newsByDrug[$slug]) | Select-Object -First 3)) {
      $drugNewsHtml += '<li><time datetime="' + (Esc $item.date) + '">' + (Esc $item.date) + '</time><a href="' + (Esc (PageUrl $lang ('/news/' + $item.slug + '/'))) + '">' + (Esc $item.title) + '</a></li>'
    }
    $drugNewsCard = ''
    if ($drugNewsHtml) {
      $drugNewsCard = '<div class="related-card"><p class="eyebrow">' + (Esc (T $lang 'news_eyebrow')) + '</p><h2>' + (Esc (T $lang 'news_related')) + '</h2><ul>' + $drugNewsHtml + '</ul></div>'
    }
    $body = $body.Replace('{{NEWS_CARD}}', $drugNewsCard)
    $body = $body.Replace('{{RELATED}}', $relatedHtml)
    $body = $body.Replace('{{TRANSLATION_NOTICE}}', $notice)
    $body = $body.Replace('{{HOME_URL}}', (Esc (PageUrl $lang '/')))
    $body = $body.Replace('{{MEDICINES_URL}}', (Esc (PageUrl $lang '/drugs/')))
    $body = $body.Replace('{{CATEGORY_URL}}', (Esc (PageUrl $lang ('/categories/' + $catSlug + '/'))))
    $body = $body.Replace('{{SOURCES_URL}}', (Esc (PageUrl $lang '/sources/')))
    $sourceDetailHtml = ''
    if ($null -ne $seo -and $seo.sourceUrl -and $seo.sourceName) {
      $sourceDetailHtml = '<p><a href="' + (Esc $seo.sourceUrl) + '" rel="noopener" target="_blank">' + (Esc $seo.sourceName) + ' <span aria-hidden="true">&nearr;</span></a></p>'
    }
    $body = $body.Replace('{{SOURCE_DETAIL}}', $sourceDetailHtml)

    $ld = [ordered]@{
      '@context' = 'https://schema.org'
      '@type' = 'MedicalWebPage'
      name = $drug.name + ' - generic medicine profile'
      description = $drug.intro
      url = $canonical
      inLanguage = $htmlLang[$lang]
      lastReviewed = $drug.reviewed
      publisher = [ordered]@{ '@id' = $siteUrl + '#organization' }
      mainEntity = [ordered]@{ '@type' = 'MedicalEntity'; name = $drug.name; description = $drug.intro; dosageForm = $drug.form; url = $canonical }
      breadcrumb = [ordered]@{
        '@type' = 'BreadcrumbList'
        'itemListElement' = @(
          [ordered]@{ '@type' = 'ListItem'; position = 1; name = 'Home'; item = (PageUrl $lang '/') },
          [ordered]@{ '@type' = 'ListItem'; position = 2; name = 'Medicines'; item = (PageUrl $lang '/drugs/') },
          [ordered]@{ '@type' = 'ListItem'; position = 3; name = $drug.category; item = (PageUrl $lang ('/categories/' + $catSlug + '/')) },
          [ordered]@{ '@type' = 'ListItem'; position = 4; name = $drug.name; item = $canonical }
        )
      }
    }
    if ($drugTierAUrl -and $null -ne $seo -and $seo.sourceName) {
      $srcCite = [ordered]@{ '@type' = 'CreativeWork'; name = [string]$seo.sourceName; url = $drugTierAUrl }
      $ld['citation'] = $srcCite
      $ld['isBasedOn'] = $drugTierAUrl
      $ld['mainEntity']['citation'] = $srcCite
    }
    $aboutCond = $null
    if ($null -ne $seo -and $seo.PSObject.Properties['condition'] -and $seo.condition) {
      $condMatch = @($langConditions | Where-Object { $_.slug -eq [string]$seo.condition })
      if ($condMatch.Count -gt 0) { $aboutCond = $condMatch[0] }
    }
    if ($null -ne $aboutCond) {
      $ld['about'] = [ordered]@{ '@type' = 'MedicalCondition'; name = [string]$aboutCond.h1; url = (PageUrl $lang ('/conditions/' + [string]$aboutCond.slug + '/')) }
    } else {
      $aboutUrl = (PageUrl $lang ('/categories/' + $catSlug + '/'))
      if (@($langConditions | Where-Object { $_.slug -eq $catSlug }).Count -gt 0) {
        $aboutUrl = (PageUrl $lang ('/conditions/' + $catSlug + '/'))
      }
      $ld['about'] = [ordered]@{ '@type' = 'MedicalEntity'; name = (Cat-Label $lang $drug.category); url = $aboutUrl }
    }
    $title = $drug.name + ' - generic medicine profile | ' + $siteName
    $description = $drug.name + ': ' + $drug.intro
    if ($lang -ne 'en') {
      $title = Fmt (T $lang 'drug_title_tpl') @{ name = $drug.name; category = (Cat-Label $lang $drug.category) }
      $description = Fmt (T $lang 'drug_desc_tpl') @{ intro = (Drug-Text $lang $drug 'intro') }
      $ld['name'] = $title
      $ld['description'] = $description
      $ld['mainEntity']['description'] = (Drug-Text $lang $drug 'intro')
      $ld['breadcrumb']['itemListElement'][2].name = (Cat-Label $lang $drug.category)
    }
    if ($null -ne $seo -and $lang -eq 'en') {
      $title = [string]$seo.title + ' | ' + $siteName
      $description = [string]$seo.description
      $ld['name'] = [string]$seo.title
      if ($seo.topics) {
        $kw = @($seo.topics | ForEach-Object { [string]$_ })
        $ld['keywords'] = ($kw -join ', ')
        if ($seo.PSObject.Properties['condition'] -and $seo.condition) {
          $condMatch = @($langConditions | Where-Object { $_.slug -eq [string]$seo.condition })
          if ($condMatch.Count -gt 0 -and -not $ld.Contains('about')) {
            $ld['about'] = [ordered]@{ '@type' = 'MedicalCondition'; name = (Cond-Text $condMatch[0] $lang 'h1'); url = (PageUrl $lang ('/conditions/' + [string]$condMatch[0].slug + '/')) }
          }
        }
      }
    }
    $seoFaqHtml = ''
    if ($null -eq $detail -and $null -ne $seo -and $seo.PSObject.Properties['faqs'] -and $seo.faqs) {
      $seoFaqItems = New-Object System.Collections.ArrayList
      $seoFaqHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_title')) + '</h2>'
      foreach ($f in $seo.faqs) {
        $seoFaqHtml += '<div class="faq-item"><h3>' + (Esc $f.q) + '</h3><p>' + (Esc $f.a) + '</p></div>'
        [void]$seoFaqItems.Add([ordered]@{ '@type'='Question'; name=[string]$f.q; acceptedAnswer=[ordered]@{ '@type'='Answer'; text=[string]$f.a } })
      }
      $seoFaqHtml += '</section>'
      $faqPage = [ordered]@{ '@type'='FAQPage'; mainEntity=$seoFaqItems.ToArray() }
      $ld = [ordered]@{ '@context'='https://schema.org'; '@graph'=@($ld, $faqPage) }
    }
    $body = $body.Replace('{{SEO_FAQ}}', $seoFaqHtml)
    Write-Text (OutPath $lang ('drugs\' + $slug + '\index.html')) (Render-Page $lang $title $description $canonical $alt $body $ld 'page-drug' 'medicines')
    Add-Sitemap $canonical $buildDate
  }

  # Static pages
  $pageDefs = @(
    @{ File = 'about.html'; Path = '/about/'; Active = 'about' },
    @{ File = 'editorial-policy.html'; Path = '/editorial-policy/'; Active = '' },
    @{ File = 'privacy.html'; Path = '/privacy/'; Active = '' },
    @{ File = 'terms.html'; Path = '/terms/'; Active = '' },
    @{ File = 'contact.html'; Path = '/contact/'; Active = 'contact' },
    @{ File = 'thanks.html'; Path = '/thanks/'; Active = '' },
    @{ File = 'sources.html'; Path = '/sources/'; Active = '' }
  )
  foreach ($page in $pageDefs) {
    $key = $page.File.Replace('.html', '')
    $pageBody = ''
    $pagesNode = $i18n[$lang].pages
    if ($lang -ne 'en' -and $null -ne $pagesNode -and $null -ne $pagesNode.PSObject.Properties[$key]) {
      $pageBody = [string]$pagesNode.PSObject.Properties[$key].Value
    } else {
      $pageBody = Read-Text (Join-Path $contentDir $page.File)
    }
    $waGeneral = Get-WhatsappLink ('Hello ' + $whatsappHandle + ', I have a general question about the information on genericdrug.world.')
    $pageBody = $pageBody.Replace('{{EMAIL}}', (Esc $email)).Replace('{{WHATSAPP}}', (Esc $whatsappHandle)).Replace('{{WA_LINK}}', (Esc $waGeneral))
    if ($key -eq 'contact') { $pageBody += (Get-EnquiryForm $lang) }
    if ($key -eq 'thanks') {
      $tb = '<section class="page-hero"><div class="shell"><p class="eyebrow">' + (Esc (T $lang 'form_eyebrow')) + '</p><h1>' + (Esc (T $lang 'thanks_title')) + '</h1><p class="page-lede">' + (Esc (T $lang 'thanks_text')) + '</p></div></section>'
      $tb += '<section class="section section-compact"><div class="shell"><a class="btn btn-primary" href="' + (Esc (PageUrl $lang '/')) + '">' + (Esc (T $lang 'breadcrumb_home')) + '</a></div></section>'
      $pageBody = $tb
    }
    $h1Match = [regex]::Match($pageBody, '(?is)<h1[^>]*>(.*?)</h1>')
    $ledeMatch = [regex]::Match($pageBody, '(?is)<p class=[''"]page-lede[''"]>(.*?)</p>')
    $pageLabel = if ($h1Match.Success) { Html-ToText $h1Match.Groups[1].Value } else { $key }
    $title = $pageLabel + ' | ' + $siteName
    $desc = if ($ledeMatch.Success) { Html-ToText $ledeMatch.Groups[1].Value } else { T $lang 'footer_intro' }
    $alt = Alts-For $page.Path
    Write-Text (OutPath $lang ($key + '\index.html')) (Render-Page $lang $title $desc (PageUrl $lang $page.Path) $alt $pageBody $null 'page-static' $page.Active)
    Add-Sitemap (PageUrl $lang $page.Path) $buildDate
  }

  # Condition / decision pages - GEO answer units covering all 13 therapeutic areas.
  $tierADomain = '^https://(www\.fda\.gov|www\.accessdata\.fda\.gov|www\.ema\.europa\.eu|extranet\.who\.int|www\.who\.int|www\.nmpa\.gov\.cn|da\.jiangsu\.gov\.cn|ypjgj\.qinghai\.gov\.cn)'
  if ($langConditions.Count -gt 0) {
    $conditionsUrl = (BasePath $lang) + '/conditions/'
    $alt = Alts-For '/conditions/'
    $idxGroups = ''
    foreach ($area in $categories) {
      $areaDrugsAll = @($drugs | Where-Object { $_.category -eq $area })
      $areaConditions = @($langConditions | Where-Object { $_.PSObject.Properties['area'] -and $_.area -eq $area })
      $areaSlugEn = Category-Slug $area
      $areaUrl = PageUrl $lang ('/categories/' + $areaSlugEn + '/')
      $cards = ''
      foreach ($cond in $areaConditions) {
        $cu = PageUrl $lang ('/conditions/' + $cond.slug + '/')
        $rev = if ($cond.PSObject.Properties['reviewed'] -and $cond.reviewed) { [string]$cond.reviewed } else { $reviewDate }
        $cards += '<li><a href="' + (Esc $cu) + '">' + (Esc (Cond-Text $cond $lang 'h1')) + '</a> <span class="detail-sub"><time datetime="' + (Esc $rev) + '">' + (Esc $rev) + '</time></span></li>'
      }
      $idxGroups += '<section class="prose-card"><h2><a href="' + (Esc $areaUrl) + '">' + (Esc (Cat-Label $lang $area)) + ' <span aria-hidden="true">&rarr;</span></a> <span class="tag">' + $areaDrugsAll.Count + ' INN</span></h2><ul>' + $cards + '</ul></section>'
    }
    $idxBody = @'
<section class="page-hero"><div class="shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="{{BASE}}/">{{T_breadcrumb_home}}</a><span aria-hidden="true">/</span><span aria-current="page">{{T_conditions_breadcrumb}}</span></nav><p class="eyebrow">{{T_legal_strip}}</p><h1>{{T_conditions_title}}</h1><p class="page-lede">{{T_conditions_lede}}</p></div></section><section class="section section-compact"><div class="shell">{{GROUPS}}</div></section>
'@
    $idxBody = $idxBody.Replace('{{GROUPS}}', $idxGroups)
    Write-Text (OutPath $lang 'conditions\index.html') (Render-Page $lang ((T $lang 'conditions_title') + ' | ' + $siteName) (T $lang 'conditions_lede') (PageUrl $lang '/conditions/') $alt $idxBody $null 'page-static' 'conditions')
    Add-Sitemap (PageUrl $lang '/conditions/') $buildDate

    foreach ($cond in $langConditions) {
      $path = '/conditions/' + $cond.slug + '/'
      $canonical = PageUrl $lang $path
      $alt = Alts-For $path (Cond-Langs $cond)
      $area = if ($cond.PSObject.Properties['area'] -and $cond.area) { [string]$cond.area } else { 'Oncology' }
      $pageKind = if ($cond.PSObject.Properties['pageKind'] -and $cond.pageKind) { [string]$cond.pageKind } else { 'disease' }
      $condH1 = Cond-Text $cond $lang 'h1'
      $condIntro = Cond-Text $cond $lang 'intro'
      $condDesc = Cond-Text $cond $lang 'description'
      $condSections = $cond.sections
      if ($lang -ne 'en' -and $cond.PSObject.Properties['i18n']) {
        $lp = $cond.i18n.PSObject.Properties[$lang]
        if ($null -ne $lp -and $lp.Value.PSObject.Properties['sections']) { $condSections = $lp.Value.sections }
      }
      $condReviewed = if ($cond.PSObject.Properties['reviewed'] -and $cond.reviewed) { [string]$cond.reviewed } else { $reviewDate }
      $condSourceUrl = if ($cond.PSObject.Properties['sourceUrl'] -and $cond.sourceUrl) { [string]$cond.sourceUrl } else { '' }
      $condSourceName = if ($cond.PSObject.Properties['sourceName'] -and $cond.sourceName) { [string]$cond.sourceName } else { '' }
      $tierAUrl = if ($condSourceUrl -match $tierADomain) { $condSourceUrl } else { '' }
      $contactUrl = (PageUrl $lang '/contact/') + '#enquiry'
      $sourcesUrl = PageUrl $lang '/sources/'

      # INN list generated from data/drugs.json (information index only).
      if ($pageKind -eq 'area-overview') {
        $condDrugs = @($drugs | Where-Object { $_.category -eq $area })
      } else {
        $condDrugs = @()
        foreach ($dslug in @($cond.drugs)) {
          $dmatch = @($drugs | Where-Object { $_.slug -eq $dslug })
          if ($dmatch.Count -gt 0) { $condDrugs += $dmatch[0] }
        }
      }

      # Related regulatory news matched by area or explicit slug list.
      if ($pageKind -eq 'area-overview') {
        $condNews = @($news | Where-Object { $newsToDrugCategory[$_.category] -eq $area } | Select-Object -First 8)
      } else {
        $condNews = @()
        foreach ($nslug in @($cond.news)) {
          $nmatch = @($news | Where-Object { $_.slug -eq $nslug })
          if ($nmatch.Count -gt 0) { $condNews += $nmatch[0] }
        }
      }

      $sectionsHtml = ''
      if ($pageKind -ne 'area-overview') {
        foreach ($sec in $condSections) {
          $sectionsHtml += '<section class="prose-card"><h2>' + (Esc $sec.h) + '</h2><p>' + (Esc $sec.p) + '</p>'
          if ($tierAUrl) { $sectionsHtml += Section-Source $lang $condSourceName $tierAUrl }
          $sectionsHtml += '</section>'
        }
      }

      $innRows = ''
      foreach ($d in $condDrugs) {
        $innRows += '<tr><td>' + (Esc $d.name) + '</td><td>' + (Esc (Form-Label $lang ([string]$d.form))) + '</td><td>' + (Esc ($d.strengths -join ', ')) + '</td><td><a href="' + (Esc (DrugUrl $d $lang)) + '">' + (Esc (T $lang 'news_profile')) + ' <span aria-hidden="true">&rarr;</span></a></td></tr>'
      }
      $innTableHtml = ''
      if ($innRows) {
        $innTableHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'cond_inn_index_title')) + '</h2><div class="table-wrap"><table><thead><tr><th>' + (Esc (T $lang 'active_ingredient')) + '</th><th>' + (Esc (T $lang 'dosage_form')) + '</th><th>' + (Esc (T $lang 'strengths')) + '</th><th>' + (Esc (T $lang 'cond_inn_col_link')) + '</th></tr></thead><tbody>' + $innRows + '</tbody></table></div></section>'
      }

      $decisionPairs = @(
        @('cond_decision_q1', 'cond_decision_a1'),
        @('cond_decision_q2', 'cond_decision_a2'),
        @('cond_decision_q3', 'cond_decision_a3'),
        @('cond_decision_q4', 'cond_decision_a4')
      )
      $decisionHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'cond_decision_title')) + '</h2>'
      $dIdx = 0
      foreach ($pair in $decisionPairs) {
        $evidenceLink = if ($dIdx -eq 2 -and $tierAUrl) { $tierAUrl } else { $sourcesUrl }
        $evidenceName = if ($dIdx -eq 2 -and $tierAUrl) { $condSourceName } else { (T $lang 'source_link') }
        $decisionHtml += '<div class="decision-item"><h3>' + (Esc (T $lang $pair[0])) + '</h3><p>' + (Esc (T $lang $pair[1])) + '</p>'
        $decisionHtml += '<p class="attribution">' + (Esc (T $lang 'cond_evidence')) + ': <a href="' + (Esc $evidenceLink) + '" rel="noopener" target="_blank">' + (Esc $evidenceName) + ' <span aria-hidden="true">&nearr;</span></a></p></div>'
        $dIdx++
      }
      $decisionHtml += '</section>'

      if ($tierAUrl) {
        $sourceHtml = '<section class="prose-card" aria-labelledby="source-title"><h2 id="source-title">' + (Esc (T $lang 'source_title')) + '</h2>'
        $sourceHtml += '<p>' + (Esc (T $lang 'source_text')) + ' <a href="' + (Esc $tierAUrl) + '" rel="noopener" target="_blank">' + (Esc $condSourceName) + ' <span aria-hidden="true">&nearr;</span></a>.</p>'
      } else {
        $sourceHtml = '<section class="prose-card" aria-labelledby="source-title"><h2 id="source-title">' + (Esc (T $lang 'source_title')) + '</h2>'
        $sourceHtml += '<p>' + (Esc (T $lang 'cond_source_file')) + '. ' + (Esc (T $lang 'source_text')) + '</p>'
      }
      $sourceHtml += '<p class="attribution">' + (Esc (T $lang 'source_review')) + ' <time datetime="' + (Esc $condReviewed) + '">' + (Esc $condReviewed) + '</time>. ' + (Esc (T $lang 'corrections')) + ' <a href="' + (Esc $contactUrl) + '">' + (Esc (T $lang 'nav_contact')) + '</a>.</p></section>'

      $newsHtml = ''
      foreach ($nitem in $condNews) {
        $newsHtml += '<li><time datetime="' + (Esc $nitem.date) + '">' + (Esc $nitem.date) + '</time><a href="' + (Esc (PageUrl $lang ('/news/' + $nitem.slug + '/'))) + '">' + (Esc (News-Text $lang $nitem 'title')) + '</a></li>'
      }
      $newsBlockHtml = ''
      if ($newsHtml) { $newsBlockHtml = '<section class="prose-card"><h2>' + (Esc (T $lang 'news_related')) + '</h2><ul>' + $newsHtml + '</ul></section>' }

      $drugLinks = ''
      foreach ($d in ($condDrugs | Select-Object -First 8)) {
        $drugLinks += '<li><a href="' + (Esc (DrugUrl $d $lang)) + '">' + (Esc $d.name) + '</a></li>'
      }
      $siblingHtml = '<li><a href="' + (Esc (PageUrl $lang ('/categories/' + (Category-Slug $area) + '/'))) + '">' + (Esc (Cat-Label $lang $area)) + ' <span aria-hidden="true">&rarr;</span></a></li>'
      foreach ($sib in @($langConditions | Where-Object { $_.slug -ne $cond.slug -and $_.PSObject.Properties['area'] -and $_.area -eq $area } | Select-Object -First 6)) {
        $siblingHtml += '<li><a href="' + (Esc (PageUrl $lang ('/conditions/' + $sib.slug + '/'))) + '">' + (Esc (Cond-Text $sib $lang 'h1')) + '</a></li>'
      }

      $waGeneral = Get-WhatsappLink ('Hello ' + $whatsappHandle + ', I have a general question about the information on genericdrug.world.')
      $emailHref = Get-EmailLink ('Information request - ' + $cond.h1) ('Hello,' + "`n`n" + 'I have a general question about the information on genericdrug.world.' + "`n`n" + 'Regards,' + "`n")
      $condNotice = ''
      if ($lang -ne 'en') { $condNotice = '<p class="translation-notice">' + (Esc (T $lang 'news_translation_notice')) + '</p>' }
      $condAnswer = if ($pageKind -eq 'area-overview') {
        (T $lang 'cond_quick_answer').Replace('{count}', [string]$condDrugs.Count)
      } elseif ($pageKind -eq 'topic-cluster' -and $lang -ne 'en') {
        (T $lang 'topic_quick_answer').Replace('{topic}', [string]$cond.h1).Replace('{count}', [string]$condDrugs.Count).Replace('{news}', [string]$condNews.Count)
      } else {
        Answer-For $cond $lang
      }
      $geoAnswerHtml = '<div class="geo-answer"><p>' + (Esc $condAnswer) + '</p><p class="body-notice">' + (Esc (T $lang 'footer_notice_text')) + '</p></div>'
      $condFaqMap = @{ area = (Cat-Label $lang $area); count = $condDrugs.Count }
      $condFaq = Faq-Items $lang @(
        [ordered]@{ q = (T $lang 'cond_fq1_q'); a = (Fmt (T $lang 'cond_fq1_a') $condFaqMap) },
        [ordered]@{ q = (T $lang 'fq3_q'); a = (T $lang 'fq3_a') },
        [ordered]@{ q = (T $lang 'fq4_q'); a = (T $lang 'fq4_a') }
      )

      $body = $conditionTemplate
      $body = $body.Replace('{{TRANSLATION_NOTICE}}', $condNotice)
      $body = $body.Replace('{{H1}}', (Esc $condH1))
      $body = $body.Replace('{{INTRO}}', (Esc $condIntro))
      $body = $body.Replace('{{GEO_ANSWER}}', $geoAnswerHtml)
      $body = $body.Replace('{{SECTIONS}}', $sectionsHtml)
      $body = $body.Replace('{{INN_TABLE}}', $innTableHtml)
      $body = $body.Replace('{{DECISION_BLOCK}}', $decisionHtml)
      $body = $body.Replace('{{SOURCE_BLOCK}}', $sourceHtml)
      $body = $body.Replace('{{NEWS_BLOCK}}', $newsBlockHtml)
      $condFaqHtml = $condFaq.Html
      if ($lang -eq 'en' -and @('pancreatic-cancer', 'diffuse-midline-glioma', 'idh-mutant-glioma') -contains [string]$cond.slug) {
        $condFaqLink = '<p><a href="' + (Esc (PageUrl 'en' ('/faq/' + [string]$cond.slug + '/'))) + '">Read the ' + (Esc [string]$cond.h1) + ' FAQ topic page <span aria-hidden="true">&rarr;</span></a></p>'
        $condFaqHtml = $condFaqHtml.Replace('</section>', $condFaqLink + '</section>')
      }
      $body = $body.Replace('{{COND_FAQ}}', $condFaqHtml)
      $body = $body.Replace('{{DRUG_LINKS}}', $drugLinks)
      $body = $body.Replace('{{SIBLING_LINKS}}', $siblingHtml)
      $body = $body.Replace('{{HOME_URL}}', (Esc (PageUrl $lang '/')))
      $body = $body.Replace('{{CONDITIONS_URL}}', (Esc $conditionsUrl))
      $body = $body.Replace('{{EMAIL_HREF}}', (Esc $emailHref))
      $body = $body.Replace('{{WA_HREF}}', (Esc $waGeneral))
      $body = $body.Replace('{{ENQUIRY_URL}}', (Esc $contactUrl))

      $entityType = 'MedicalCondition'
      if ($cond.PSObject.Properties['entityType'] -and $cond.entityType) { $entityType = [string]$cond.entityType }
      $webPageLd = [ordered]@{
        '@context' = 'https://schema.org'
        '@type' = 'MedicalWebPage'
        name = $condH1
        description = $condDesc
        url = $canonical
        inLanguage = $htmlLang[$lang]
        lastReviewed = $condReviewed
        publisher = [ordered]@{ '@id' = $siteUrl + '#organization' }
        about = [ordered]@{ '@type' = $entityType; name = $condH1 }
        breadcrumb = [ordered]@{
          '@type' = 'BreadcrumbList'
          itemListElement = @(
            [ordered]@{ '@type' = 'ListItem'; position = 1; name = 'Home'; item = (PageUrl $lang '/') },
            [ordered]@{ '@type' = 'ListItem'; position = 2; name = (T $lang 'conditions_title'); item = (PageUrl $lang '/conditions/') },
            [ordered]@{ '@type' = 'ListItem'; position = 3; name = $condH1; item = $canonical }
          )
        }
      }
      if ($tierAUrl) {
        $webPageLd['citation'] = [ordered]@{ '@type' = 'CreativeWork'; name = $condSourceName; url = $tierAUrl }
        $webPageLd['isBasedOn'] = $tierAUrl
      }
      if ($lang -eq 'en' -and $cond.topics) {
        $kw = @($cond.topics | ForEach-Object { [string]$_ })
        $webPageLd['keywords'] = ($kw -join ', ')
      }
      $ld = With-FaqLd $webPageLd $condFaq.Entities
      $hasLocalCond = ($lang -ne 'en' -and $cond.PSObject.Properties['i18n'] -and $cond.i18n.PSObject.Properties[$lang])
      $ttl = if ($lang -eq 'en') { $cond.title + ' | ' + $siteName } else { $condH1 + ' | ' + $siteName }
      $metaDesc = $condDesc
      if ($lang -ne 'en' -and -not $hasLocalCond) {
        $ttl = Fmt (T $lang 'cond_title_tpl') @{ h1 = $condH1 }
        $metaDesc = Fmt (T $lang 'cond_desc_tpl') @{ area = (Cat-Label $lang $area); count = $condDrugs.Count }
      }
      Write-Text (OutPath $lang ('conditions\' + $cond.slug + '\index.html')) (Render-Page $lang $ttl $metaDesc $canonical $alt $body $ld 'page-static' 'conditions')
      Add-Sitemap $canonical $buildDate
    }
  }

  # FAQ hub
  $alt = Alts-For '/faq/'
  $faqCanonical = PageUrl $lang '/faq/'
  $faqGeneral = Faq-Items $lang @(
    [ordered]@{ q = (T $lang 'fq1_q'); a = (T $lang 'fq1_a') },
    [ordered]@{ q = (T $lang 'fq2_q'); a = (T $lang 'fq2_a') }
  )
  $faqSources = Faq-Items $lang @(
    [ordered]@{ q = (T $lang 'fq3_q'); a = (T $lang 'fq3_a') }
  )
  $faqRegulatory = Faq-Items $lang @(
    [ordered]@{ q = (T $lang 'fq4_q'); a = (T $lang 'fq4_a') }
  )
  $topicLinks = ''
  foreach ($citem in @($langConditions | Select-Object -First 8)) {
    $topicLinks += '<li><a href="' + (Esc (PageUrl $lang ('/conditions/' + $citem.slug + '/'))) + '">' + (Esc (Cond-Text $citem $lang 'h1')) + '</a></li>'
  }
  foreach ($dslug in @('daraxonrasib', 'dordaviprone', 'vorasidenib')) {
    $dm = @($drugs | Where-Object { $_.slug -eq $dslug })
    if ($dm.Count -gt 0) { $topicLinks += '<li><a href="' + (Esc (DrugUrl $dm[0] $lang)) + '">' + (Esc $dm[0].name) + '</a></li>' }
  }
  if ($lang -eq 'en') {
    foreach ($faqTopic in $faqTopicDefs) {
      $topicLinks += '<li><a href="' + (Esc (PageUrl 'en' ('/faq/' + $faqTopic.slug + '/'))) + '">' + (Esc ($faqTopic.label + ' FAQ')) + '</a></li>'
    }
  }
  $faqBody = '<section class="page-hero"><div class="shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="{{BASE}}/">{{T_breadcrumb_home}}</a><span aria-hidden="true">/</span><span aria-current="page">' + (Esc (T $lang 'nav_faq')) + '</span></nav><p class="eyebrow">{{T_faq_group_general}}</p><h1>' + (Esc (T $lang 'faq_hub_title')) + '</h1><p class="page-lede">' + (Esc (T $lang 'faq_hub_lede')) + '</p></div></section>'
  $faqBody += '<section class="section section-compact"><div class="shell">'
  $faqBody += '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_group_general')) + '</h2>'
  $faqBody += '<div class="faq-item"><h3>' + (Esc (T $lang 'fq1_q')) + '</h3><p>' + (Esc (T $lang 'fq1_a')) + '</p></div>'
  $faqBody += '<div class="faq-item"><h3>' + (Esc (T $lang 'fq2_q')) + '</h3><p>' + (Esc (T $lang 'fq2_a')) + '</p></div></section>'
  $faqBody += '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_group_sources')) + '</h2>'
  $faqBody += '<div class="faq-item"><h3>' + (Esc (T $lang 'fq3_q')) + '</h3><p>' + (Esc (T $lang 'fq3_a')) + '</p></div>'
  $faqBody += '<p><a href="' + (Esc (PageUrl $lang '/sources/')) + '">' + (Esc (T $lang 'source_link')) + ' <span aria-hidden="true">&rarr;</span></a> &middot; <a href="' + (Esc (PageUrl $lang '/editorial-policy/')) + '">' + (Esc (T $lang 'footer_editorial')) + ' <span aria-hidden="true">&rarr;</span></a></p></section>'
  $faqBody += '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_group_regulatory')) + '</h2>'
  $faqBody += '<div class="faq-item"><h3>' + (Esc (T $lang 'fq4_q')) + '</h3><p>' + (Esc (T $lang 'fq4_a')) + '</p></div></section>'
  $faqBody += '<section class="prose-card"><h2>' + (Esc (T $lang 'faq_group_topics')) + '</h2><ul>' + $topicLinks + '</ul>'
  $faqBody += '<p><a href="' + (Esc (PageUrl $lang '/drugs/')) + '">' + (Esc (T $lang 'nav_medicines')) + '</a> &middot; <a href="' + (Esc (PageUrl $lang '/categories/')) + '">' + (Esc (T $lang 'nav_categories')) + '</a> &middot; <a href="' + (Esc (PageUrl $lang '/news/')) + '">' + (Esc (T $lang 'nav_news')) + '</a> &middot; <a href="' + (Esc ((PageUrl $lang '/contact/') + '#enquiry')) + '">' + (Esc (T $lang 'nav_contact')) + '</a></p></section>'
  $faqBody += '<p class="body-notice">' + (Esc (T $lang 'faq_hub_note')) + '</p></div></section>'
  $faqEntities = @($faqGeneral.Entities) + @($faqSources.Entities) + @($faqRegulatory.Entities)
  $faqLd = [ordered]@{ '@context'='https://schema.org'; '@type'='FAQPage'; name = (T $lang 'faq_hub_title'); url = $faqCanonical; inLanguage = $htmlLang[$lang]; mainEntity = $faqEntities }
  $faqTitle = if ($lang -eq 'en') { (T $lang 'faq_hub_title') + ' | ' + $siteName } else { (T $lang 'nav_faq') + ' | ' + $siteName }
  Write-Text (OutPath $lang 'faq\index.html') (Render-Page $lang $faqTitle (T $lang 'faq_hub_lede') $faqCanonical $alt $faqBody $faqLd 'page-static' 'faq')
  Add-Sitemap $faqCanonical $buildDate

  # 404
  $alt = Alts-For '/404/'
  $notFound = @'
<section class="page-hero"><div class="shell"><p class="eyebrow">{{T_notfound_eyebrow}}</p><h1>{{T_notfound_title}}</h1><p class="page-lede">{{T_notfound_text}}</p></div></section>
'@
  Write-Text (OutPath $lang '404.html') (Render-Page $lang ((T $lang 'notfound_title') + ' | ' + $siteName) (T $lang 'notfound_text') (PageUrl $lang '/404/') $alt $notFound $null 'page-static' '')
}

# ---------------------------------------------------------------------------
# English FAQ topic pages (curated answers from assistant-faq.json)
# ---------------------------------------------------------------------------
foreach ($faqTopic in $faqTopicDefs) {
  $items = @($assistantFaqs | Where-Object { $_.url -eq $faqTopic.url })
  if ($items.Count -eq 0) { continue }
  $pairs = @()
  foreach ($fa in $items) { $pairs += [ordered]@{ q = [string]$fa.q; a = [string]$fa.a } }
  $faqBlock = Faq-Items 'en' $pairs
  $srcName = [string]$items[0].sourceName
  $srcUrl = [string]$items[0].sourceUrl
  $quick = ''
  if ($faqTopic.group -eq 'drug') {
    $s = Seo-For $faqTopic.slug
    if ($null -ne $s -and $s.PSObject.Properties['answer']) { $quick = [string]$s.answer }
  } else {
    $cm = @($conditions | Where-Object { $_.slug -eq $faqTopic.slug })
    if ($cm.Count -gt 0 -and $cm[0].PSObject.Properties['answer']) { $quick = [string]$cm[0].answer }
  }
  $faqPath = '/faq/' + $faqTopic.slug + '/'
  $faqCanonical = PageUrl 'en' $faqPath
  $profileUrl = PageUrl 'en' $faqTopic.url
  $faqTitle = $faqTopic.label + ' FAQ | ' + $siteName
  $faqDesc = 'Source-attributed frequently asked questions about ' + $faqTopic.label + '. Information only, not professional medical advice.'
  $srcClause = if ($srcName) { ' attributed to ' + (Esc $srcName) } else { '' }
  $srcLabel = if ($srcName) { $srcName } else { 'Public regulatory source' }
  $faqBody = '<section class="page-hero"><div class="shell"><nav class="breadcrumbs" aria-label="Breadcrumb"><a href="' + (Esc ($siteUrl + '/')) + '">Home</a><span aria-hidden="true">/</span><a href="' + (Esc ($siteUrl + '/faq/')) + '">FAQ</a><span aria-hidden="true">/</span><span aria-current="page">' + (Esc $faqTopic.label) + '</span></nav><p class="eyebrow">Frequently asked questions</p><h1>' + (Esc $faqTopic.label) + ' - frequently answered questions</h1><p class="page-lede">' + (Esc $faqDesc) + '</p></div></section>'
  $faqBody += '<section class="section section-compact"><div class="shell">'
  if ($quick) { $faqBody += '<div class="geo-answer"><p class="eyebrow">Quick answer</p><p>' + (Esc $quick) + '</p><p class="body-notice">' + (Esc (T 'en' 'footer_notice_text')) + '</p></div>' }
  $keyFactRows = @(
    @{ K = 'Topic'; V = (Esc $faqTopic.label) },
    @{ K = 'Curated answers'; V = [string]$items.Count },
    @{ K = 'Primary public source'; V = $(if ($srcUrl -match '^https?://') { '<a href="' + (Esc $srcUrl) + '" target="_blank" rel="noopener noreferrer">' + (Esc $srcLabel) + ' <span aria-hidden="true">&nearr;</span></a>' } else { 'Source record on file (request through the contact page)' }) },
    @{ K = 'Last editorial review'; V = '<time datetime="' + (Esc $reviewDate) + '">' + (Esc $reviewDate) + '</time>' },
    @{ K = 'Related profile'; V = '<a href="' + (Esc $profileUrl) + '">' + (Esc $faqTopic.label) + ' <span aria-hidden="true">&rarr;</span></a>' }
  )
  $keyTbody = ''
  foreach ($row in $keyFactRows) { $keyTbody += '<tr><th scope="row">' + (Esc $row.K) + '</th><td>' + $row.V + '</td></tr>' }
  $faqBody += '<section aria-labelledby="faq-facts-title"><h2 id="faq-facts-title">Key facts at a glance</h2><div class="table-wrap"><table><tbody>' + $keyTbody + '</tbody></table></div></section>'
  $faqBody += $faqBlock.Html
  $faqBody += '<section class="prose-card"><h2>Source &amp; verification</h2>'
  $faqBody += '<p>These answers summarise recorded public-source information' + $srcClause + ' and were last reviewed on ' + (Esc $reviewDate) + '.</p>'
  if ($srcUrl -match '^https?://') {
    $faqBody += '<p><a href="' + (Esc $srcUrl) + '" target="_blank" rel="noopener noreferrer">' + (Esc $srcLabel) + ' <span aria-hidden="true">&rarr;</span></a></p>'
  }
  $faqBody += '<p><a href="' + (Esc $profileUrl) + '">Read the full profile</a> &middot; <a href="' + (Esc ($siteUrl + '/faq/')) + '">All frequently asked questions</a> &middot; <a href="' + (Esc ($siteUrl + '/sources/')) + '">Information sources</a> &middot; <a href="' + (Esc ($siteUrl + '/contact/#enquiry')) + '">Send an enquiry</a></p>'
  $faqBody += '<p class="body-notice">' + (Esc (T 'en' 'faq_hub_note')) + '</p></section></div></section>'
  $citeProp = if ($srcUrl -match '^https?://') { [ordered]@{ '@type' = 'CreativeWork'; name = $srcName; url = $srcUrl } } else { $null }
  $webPageLd = [ordered]@{
    '@type' = 'MedicalWebPage'
    name = ($faqTopic.label + ' frequently asked questions')
    description = $faqDesc
    url = $faqCanonical
    inLanguage = 'en'
    dateModified = $reviewDate
    publisher = [ordered]@{ '@id' = ($siteUrl + '#organization') }
    about = [ordered]@{ '@type' = 'WebPage'; url = $profileUrl }
  }
  $faqPageLd = [ordered]@{
    '@type' = 'FAQPage'
    name = ($faqTopic.label + ' frequently asked questions')
    url = $faqCanonical
    inLanguage = 'en'
    mainEntity = $faqBlock.Entities
  }
  if ($null -ne $citeProp) {
    $webPageLd['citation'] = $citeProp
    $webPageLd['isBasedOn'] = $srcUrl
    $faqPageLd['citation'] = $citeProp
    $faqPageLd['isBasedOn'] = $srcUrl
  }
  $faqLd = [ordered]@{ '@context' = 'https://schema.org'; '@graph' = @($webPageLd, $faqPageLd) }
  Write-Text (OutPath 'en' ('faq\' + $faqTopic.slug + '\index.html')) (Render-Page 'en' $faqTitle $faqDesc $faqCanonical (Alts-For $faqPath @('en')) $faqBody $faqLd 'page-static' 'faq')
  Add-Sitemap $faqCanonical $buildDate
}

# ---------------------------------------------------------------------------
# Redirects, sitemap, robots, assets
# ---------------------------------------------------------------------------
$redirects = '# Medicine profiles are served at /drugs/<slug>/ on the main domain. No dynamic redirects required.' + "`n"
Write-Text (Join-Path $distDir '_redirects') $redirects

$xml = '<?xml version="1.0" encoding="UTF-8"?>' + "`n" + '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' + "`n"
foreach ($entry in $sitemapEntries) {
  $xml += '  <url><loc>' + (Esc $entry.Url) + '</loc><lastmod>' + $entry.Last + '</lastmod><changefreq>monthly</changefreq></url>' + "`n"
}
$xml += '</urlset>' + "`n"
Write-Text (Join-Path $distDir 'sitemap.xml') $xml
$robotsLines = @(
  'User-agent: GPTBot', 'Allow: /', '',
  'User-agent: OAI-SearchBot', 'Allow: /', '',
  'User-agent: ClaudeBot', 'Allow: /', '',
  'User-agent: PerplexityBot', 'Allow: /', '',
  'User-agent: Google-Extended', 'Allow: /', '',
  'User-agent: Bingbot', 'Allow: /', '',
  'User-agent: *', 'Allow: /', '',
  ('Sitemap: ' + $siteUrl + '/sitemap.xml')
)
Write-Text (Join-Path $distDir 'robots.txt') (($robotsLines -join "`n") + "`n")

$llmsLines = @(
  '# World Generic Drug Alliance',
  '',
  '> A Hong Kong-registered, not-for-profit public-interest organisation (BR No. 77821548) publishing source-attributed information on generic medicines, regulatory pathways and research collaboration.',
  '> Information only. Not professional medical advice. For all questions about generic medicines, please contact us.',
  ('> Editorial policy: ' + $siteUrl + '/editorial-policy/'),
  ('> Information sources: ' + $siteUrl + '/sources/'),
  ('> Contact: ' + $siteUrl + '/contact/'),
  '',
  ('## Priority sourced profiles (editorial review date: ' + $reviewDate + ')'),
  ''
)
$prioritySlugs = @('daraxonrasib', 'dordaviprone', 'vorasidenib', 'orforglipron') + @($drugs | Where-Object { $_.reviewed -eq '2026-12-30' } | ForEach-Object { [string]$_.slug })
foreach ($slug in $prioritySlugs) {
  $s = Seo-For $slug
  $d = @($drugs | Where-Object { $_.slug -eq $slug })[0]
  $dReviewed = if ($d -and $d.reviewed) { [string]$d.reviewed } else { $reviewDate }
  if ($null -ne $s) {
    $llmsLines += ('- [' + [string]$s.title + '](' + $siteUrl + '/drugs/' + $slug + '/): public regulatory documentation; reviewed ' + $dReviewed + '.')
  }
}
foreach ($c in $conditions) {
  $cReviewed = if ($c.PSObject.Properties['reviewed'] -and $c.reviewed) { [string]$c.reviewed } else { $reviewDate }
  $llmsLines += ('- [' + [string]$c.title + '](' + $siteUrl + '/conditions/' + [string]$c.slug + '/): ' + [string]$c.sourceName + '; reviewed ' + $cReviewed + '.')
}
$llmsLines += ''
$llmsLines += '## Frequently asked questions'
$llmsLines += ('- [FAQ hub](' + $siteUrl + '/faq/)')
foreach ($faqTopic in $faqTopicDefs) {
  $llmsLines += ('- [' + $faqTopic.label + ' FAQ](' + $siteUrl + '/faq/' + $faqTopic.slug + '/)')
}
$llmsLines += ''
$llmsLines += '## On-site information assistant'
$llmsLines += '> The on-site assistant answers from this site''s public-source profiles and curated FAQ pages only. It does not provide medical advice, diagnosis, dosage instructions, prices, quotations or product availability. Curated answers carry links to the relevant profile and, where available, the public regulatory source.'
$llmsLines += ''
$llmsLines += '## Policies'
$llmsLines += ('- [Editorial policy](' + $siteUrl + '/editorial-policy/)')
$llmsLines += ('- [Information sources](' + $siteUrl + '/sources/)')
$llmsLines += ('- [About the alliance](' + $siteUrl + '/about/)')
$llmsLines += ('- [Contact](' + $siteUrl + '/contact/)')
$llmsLines += ''
$llmsLines += '## Language versions'
$langUrls = (($langs | Where-Object { $_ -ne 'en' } | ForEach-Object { $siteUrl + '/' + $_ + '/' }) -join ', ')
$llmsLines += ('English is the canonical source text. Translations are available at ' + $langUrls + '.')
Write-Text (Join-Path $distDir 'llms.txt') (($llmsLines -join "`n") + "`n")
Write-Text (Join-Path $distDir 'CNAME') ($siteUrl.Replace('https://', '') + "`n")

Copy-Item -LiteralPath (Join-Path $assetsDir 'styles.css') -Destination (Join-Path $distDir 'styles.css') -Force
Copy-Item -LiteralPath (Join-Path $assetsDir 'app.js') -Destination (Join-Path $distDir 'app.js') -Force
Copy-Item -LiteralPath (Join-Path $assetsDir 'enquiry.js') -Destination (Join-Path $distDir 'enquiry.js') -Force
Copy-Item -LiteralPath (Join-Path $assetsDir 'chat.js') -Destination (Join-Path $distDir 'chat.js') -Force
Copy-Item -LiteralPath (Join-Path $assetsDir 'logo.png') -Destination (Join-Path $distDir 'logo.png') -Force
$publicDrugs = $drugs | Select-Object name, slug, category, form, strengths, intro, use, reviewed, sourceUrl
$publicJson = $publicDrugs | ConvertTo-Json -Depth 6
Write-Text (Join-Path $distDir 'data\drugs.json') $publicJson
$publicNews = $news | Select-Object title, slug, date, category, summary, sourceName, sourceUrl
Write-Text (Join-Path $distDir 'data\news.json') ($publicNews | ConvertTo-Json -Depth 6)
Copy-Item -LiteralPath (Join-Path $dataDir 'assistant-faq.json') -Destination (Join-Path $distDir 'data\assistant-faq.json') -Force
Copy-Item -LiteralPath $seoPath -Destination (Join-Path $distDir 'data\seo.json') -Force
Copy-Item -LiteralPath $conditionsPath -Destination (Join-Path $distDir 'data\conditions.json') -Force

# Build self-check (fail fast on broken output before committing).
$htmlFiles = @(Get-ChildItem -LiteralPath $distDir -Filter '*.html' -Recurse -File)
$placeholders = 0
$emptyHreflang = 0
$badLd = 0
foreach ($f in $htmlFiles) {
  $content = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
  if ($content -match '\{\{[A-Za-z0-9_]+\}\}') { $placeholders++ }
  if ($content -match 'hreflang="[a-zA-Z-]+" href=""') { $emptyHreflang++ }
  foreach ($m in [regex]::Matches($content, '<script type="application/ld\+json">([\s\S]*?)</script>')) {
    try { $null = $m.Groups[1].Value | ConvertFrom-Json } catch { $badLd++ }
  }
}
$badStats = 0
$expectedProfiles = '<div class="panel-stat"><strong>' + $drugs.Count + '</strong>'
$expectedAreas = '<div class="panel-stat"><strong>' + $categories.Count + '</strong>'
foreach ($l in $langs) {
  $idxPath = OutPath $l 'index.html'
  if (Test-Path -LiteralPath $idxPath) {
    $idxContent = [System.IO.File]::ReadAllText($idxPath, [System.Text.Encoding]::UTF8)
    if (-not ($idxContent.Contains($expectedProfiles) -and $idxContent.Contains($expectedAreas))) { $badStats++ }
  } else { $badStats++ }
}
$tierACount = @($drugs | Where-Object { $_.tier -eq 'A' -and $_.sourceUrl }).Count
Write-Host ('Self-check: html=' + $htmlFiles.Count + ' placeholders=' + $placeholders + ' emptyHreflang=' + $emptyHreflang + ' badLD=' + $badLd + ' badStats=' + $badStats + ' sitemap=' + $sitemapEntries.Count + ' tierA=' + $tierACount)
if ($placeholders -gt 0 -or $emptyHreflang -gt 0 -or $badLd -gt 0 -or $badStats -gt 0) { throw 'Build self-check failed: unresolved placeholders, empty hreflang, invalid JSON-LD or stale homepage stats.' }
Write-Host ('Build complete: ' + $drugs.Count + ' profiles, ' + $news.Count + ' news items x ' + $langs.Count + ' languages, ' + $categories.Count + ' categories, ' + $sitemapEntries.Count + ' sitemap URLs.')
Write-Host ('Output: ' + $distDir)
