$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$adminFile = Join-Path $PSScriptRoot 'index.html'
$drugsFile = Join-Path $root 'data\drugs.json'
$newsFile = Join-Path $root 'data\news.json'
$buildScript = Join-Path $root 'scripts\build.ps1'
$port = 8770
$prefix = 'http://localhost:' + $port + '/'

$adminUser = $env:WGDA_ADMIN_USER
if (-not $adminUser) { $adminUser = 'admin' }
$adminPass = $env:WGDA_ADMIN_PASS
if (-not $adminPass) { $adminPass = 'wgda-demo-2026' }

function Send-Text($ctx, [string]$text, [string]$contentType, [int]$status) {
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
  $ctx.Response.StatusCode = $status
  $ctx.Response.ContentType = $contentType
  $ctx.Response.ContentLength64 = $bytes.Length
  $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
}

function Send-Json($ctx, $obj, [int]$status) {
  $json = $obj | ConvertTo-Json -Depth 12 -Compress
  Send-Text $ctx $json 'application/json; charset=utf-8' $status
}

function Send-Unauthorized($ctx) {
  $ctx.Response.StatusCode = 401
  $ctx.Response.AddHeader('WWW-Authenticate', 'Basic realm="WGDA Admin"')
  Send-Text $ctx 'Authentication required.' 'text/plain; charset=utf-8' 401
}

function Test-Auth($ctx) {
  $header = $ctx.Request.Headers['Authorization']
  if (-not $header -or -not $header.StartsWith('Basic ')) { return $false }
  try {
    $decoded = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($header.Substring(6)))
  } catch { return $false }
  $idx = $decoded.IndexOf(':')
  if ($idx -lt 0) { return $false }
  $u = $decoded.Substring(0, $idx)
  $p = $decoded.Substring($idx + 1)
  return (($u -eq $adminUser) -and ($p -eq $adminPass))
}

function Read-Body($ctx) {
  $len = $ctx.Request.ContentLength64
  if ($len -le 0) { return '' }
  $buffer = New-Object byte[] $len
  [void]$ctx.Request.InputStream.Read($buffer, 0, $len)
  return [System.Text.Encoding]::UTF8.GetString($buffer)
}

function Test-Slug([string]$value) {
  return ($value -match '^[a-z0-9-]+$')
}

function Validate-Content($data) {
  if ($null -eq $data) { return 'Empty request body.' }
  if ($null -eq $data.drugs -or $data.drugs -isnot [array]) { return 'drugs must be an array.' }
  if ($null -eq $data.news -or $data.news -isnot [array]) { return 'news must be an array.' }

  $drugSlugs = @{}
  foreach ($d in $data.drugs) {
    foreach ($f in @('name', 'slug', 'category', 'form', 'intro', 'use', 'reviewed')) {
      if (-not $d.PSObject.Properties[$f] -or [string]::IsNullOrWhiteSpace([string]$d.$f)) { return ('Drug field missing: ' + $f) }
    }
    if (-not (Test-Slug ([string]$d.slug))) { return ('Invalid drug slug: ' + $d.slug) }
    if ($drugSlugs.ContainsKey([string]$d.slug)) { return ('Duplicate drug slug: ' + $d.slug) }
    $drugSlugs[[string]$d.slug] = $true
    if ($null -eq $d.strengths -or $d.strengths -isnot [array]) { return ('Drug strengths must be an array: ' + $d.slug) }
  }

  $newsSlugs = @{}
  foreach ($n in $data.news) {
    foreach ($f in @('title', 'slug', 'date', 'category', 'summary', 'sourceName', 'sourceUrl')) {
      if (-not $n.PSObject.Properties[$f] -or [string]::IsNullOrWhiteSpace([string]$n.$f)) { return ('News field missing: ' + $f) }
    }
    if (-not (Test-Slug ([string]$n.slug))) { return ('Invalid news slug: ' + $n.slug) }
    if ($newsSlugs.ContainsKey([string]$n.slug)) { return ('Duplicate news slug: ' + $n.slug) }
    $newsSlugs[[string]$n.slug] = $true
    if ([string]$n.date -notmatch '^\d{4}-\d{2}-\d{2}$') { return ('Invalid news date: ' + $n.date) }
    if ([string]$n.sourceUrl -notmatch '^https?://') { return ('Invalid source URL: ' + $n.sourceUrl) }
  }
  return $null
}

function Save-JsonFile([string]$path, $obj) {
  $json = $obj | ConvertTo-Json -Depth 12
  $tmp = $path + '.tmp'
  [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding($false)))
  Move-Item -LiteralPath $tmp -Destination $path -Force
}

function Invoke-SiteBuild {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = 'powershell.exe'
  $psi.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $buildScript + '"'
  $psi.WorkingDirectory = $root
  $psi.UseShellExecute = $false
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $process = New-Object System.Diagnostics.Process
  $process.StartInfo = $psi
  [void]$process.Start()
  $out = $process.StandardOutput.ReadToEnd()
  $err = $process.StandardError.ReadToEnd()
  $process.WaitForExit()
  if ($process.ExitCode -ne 0) { throw ('Build failed: ' + $err + $out) }
  return ($out + $err).Trim()
}

$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add($prefix)
$listener.Start()
Write-Host ('WGDA admin running at ' + $prefix)
Write-Host ('Default login: ' + $adminUser + ' / ' + $adminPass)

while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $path = $ctx.Request.Url.AbsolutePath
    $method = $ctx.Request.HttpMethod

    if (-not (Test-Auth $ctx)) { Send-Unauthorized $ctx; continue }

    if ($method -eq 'GET' -and ($path -eq '/' -or $path -eq '/admin/' -or $path -eq '/index.html')) {
      $html = [System.IO.File]::ReadAllText($adminFile, [System.Text.Encoding]::UTF8)
      Send-Text $ctx $html 'text/html; charset=utf-8' 200
      continue
    }

    if ($method -eq 'GET' -and $path -eq '/api/content') {
      $drugsJson = Get-Content -LiteralPath $drugsFile -Raw -Encoding UTF8 | ConvertFrom-Json
      $newsJson = Get-Content -LiteralPath $newsFile -Raw -Encoding UTF8 | ConvertFrom-Json
      $drugs = @($drugsJson)
      $news = @($newsJson)
      $payload = [ordered]@{
        drugs = $drugs
        news = $news
        counts = [ordered]@{ drugs = $drugs.Count; news = $news.Count }
      }
      Send-Json $ctx $payload 200
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/api/content') {
      $body = Read-Body $ctx
      $data = $body | ConvertFrom-Json
      $error = Validate-Content $data
      if ($error) { Send-Json $ctx ([ordered]@{ ok = $false; error = $error }) 400; continue }
      Save-JsonFile $drugsFile $data.drugs
      Save-JsonFile $newsFile $data.news
      Send-Json $ctx ([ordered]@{ ok = $true; counts = [ordered]@{ drugs = @($data.drugs).Count; news = @($data.news).Count } }) 200
      continue
    }

    if ($method -eq 'POST' -and $path -eq '/api/rebuild') {
      $output = Invoke-SiteBuild
      Send-Json $ctx ([ordered]@{ ok = $true; output = $output }) 200
      continue
    }

    Send-Text $ctx 'Not found.' 'text/plain; charset=utf-8' 404
  } catch {
    $message = $_.Exception.Message
    Send-Json $ctx ([ordered]@{ ok = $false; error = $message }) 500
  } finally {
    $ctx.Response.Close()
  }
}
