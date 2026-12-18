$ErrorActionPreference = 'Stop'
$repo = 'c:\Users\zhang\CodeBuddy\20261211103416-wltvjdb0'
$baseSha = '29ee87adec1ee7417691d21f9dccc64b228d4c46'
$tree = New-Object System.Collections.ArrayList
$statusLines = git -C $repo status --short 2>$null
$count = 0
foreach ($line in $statusLines) {
  $path = $line.Substring(3)
  if ($line.StartsWith('??')) { $path = $line.Substring(3) }
  $full = Join-Path $repo $path
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
  $text = [IO.File]::ReadAllText($full, [Text.Encoding]::UTF8)
  [void]$tree.Add(@{ path=$path; mode='100644'; type='blob'; content=$text })
  $count++
}
"entries: $count"
$body = @{ base_tree=$baseSha; tree=$tree.ToArray() } | ConvertTo-Json -Depth 10 -Compress
[IO.File]::WriteAllBytes((Join-Path $repo '_tree_payload.json'), [Text.Encoding]::UTF8.GetBytes($body))
"payload bytes: $([Text.Encoding]::UTF8.GetByteCount($body))"
