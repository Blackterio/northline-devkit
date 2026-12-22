# Optional offline cache for the Northline Workshop addon.
# Public badge pages only. No account login, cookies or API key.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^7656119[0-9]{10}$')][string]$SteamId,
    [Parameter(Mandatory)][string]$DataDirectory
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $DataDirectory).ProviderPath
if (!(Test-Path -LiteralPath $root -PathType Container)) { throw 'Pass the host data directory.' }
$directory = Join-Path $root 'nlw'
$null = [IO.Directory]::CreateDirectory($directory)
$encoding = [Text.UTF8Encoding]::new($false)
for ($page = 1; $page -le 10000; $page++) {
    $uri = "https://steamcommunity.com/profiles/$SteamId/badges/?l=english&sort=c&p=$page"
    $html = (Invoke-WebRequest -UseBasicParsing -Uri $uri -TimeoutSec 30).Content
    $start = $html.IndexOf('class="badges_sheet"')
    if ($start -lt 0) { throw "No public badge list on page $page. Check the profile and try again later." }
    $end = $html.LastIndexOf('class="pageLinks"')
    if ($end -le $start) { $end = $html.IndexOf('<!-- footer', $start) }
    if ($end -le $start) { $end = $html.Length }
    $data = $html.Substring($start, $end - $start)
    $next = 'p=' + ($page + 1) + '"'
    $more = $html.Contains($next)
    if ($more) { $data += ' ' + $next }
    $file = Join-Path $directory "badges-$SteamId-$page.txt"
    [IO.File]::WriteAllText($file, $data, $encoding)
    Write-Output "Cached public page $page"
    if (!$more) { break }
    Start-Sleep -Seconds 2
}
