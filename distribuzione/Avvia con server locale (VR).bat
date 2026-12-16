@echo off
rem Apre il simulatore da http://localhost (serve per l'emulatore VR e per le estensioni del browser).
rem Non installa niente: usa PowerShell di Windows. Per chiudere il server chiudi questa finestra.
title Tornio 3D - server locale
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t = Get-Content -LiteralPath '%~f0' -Raw; $m = '#' + 'PS' + '#'; Invoke-Expression ($t.Substring($t.IndexOf($m) + $m.Length))"
exit /b
#PS#
$root = (Get-Location).Path
$port = 8080
$l = $null
foreach ($p in 8080..8090) {
  try { $l = New-Object System.Net.HttpListener; $l.Prefixes.Add("http://localhost:$p/"); $l.Start(); $port = $p; break } catch { $l = $null }
}
if (-not $l) { Write-Host 'Non riesco ad avviare il server (porte 8080-8090 occupate).'; Read-Host 'Premi Invio per chiudere'; exit }
# il simulatore è il file .html di questa cartella, qualunque nome abbia (se ce ne sono più di uno: quello del tornio più recente)
$htmls = @(Get-ChildItem -LiteralPath $root -Filter *.html -File)
$sim = $htmls | Where-Object { (Get-Content -LiteralPath $_.FullName -TotalCount 40 -Encoding UTF8) -match 'Tornio parallelo' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $sim) { $sim = $htmls | Sort-Object LastWriteTime -Descending | Select-Object -First 1 }
if (-not $sim) { Write-Host 'In questa cartella non trovo il file .html del simulatore: metti il .bat nella stessa cartella del file .html.'; Read-Host 'Premi Invio per chiudere'; exit }
$page = $sim.Name
$url = "http://localhost:$port/" + [Uri]::EscapeDataString($page)
Write-Host ''
Write-Host "  File del simulatore: $page"
Write-Host "  Simulatore disponibile su: $url"
Write-Host '  Lascia aperta questa finestra mentre usi il simulatore; chiudila per spegnere il server.'
Write-Host ''
if (-not $env:TORNIO_NO_BROWSER) { Start-Process $url }
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.mjs'='text/javascript'; '.css'='text/css'; '.png'='image/png'; '.ico'='image/x-icon'; '.svg'='image/svg+xml'; '.json'='application/json'; '.txt'='text/plain; charset=utf-8' }
while ($l.IsListening) {
  try { $c = $l.GetContext() } catch { break }
  $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
  if ($rel -eq '') { $rel = $page }
  $f = [IO.Path]::GetFullPath((Join-Path $root $rel))
  if ($f.StartsWith($root) -and (Test-Path -LiteralPath $f -PathType Leaf)) {
    $b = [IO.File]::ReadAllBytes($f)
    $ext = [IO.Path]::GetExtension($f).ToLower()
    $c.Response.ContentType = $(if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' })
    $c.Response.ContentLength64 = $b.Length
    $c.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
