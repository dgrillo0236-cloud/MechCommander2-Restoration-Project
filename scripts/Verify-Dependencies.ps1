param([switch]$Build)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$expected = 'c8a9425bad3eb8adba4461f3dbea98a1f925b8c1590feea81aa47fd11dc971aa'
$archive = Get-Item -LiteralPath '3rdparty.zip'
if ($archive.Length -ne 23562864) { throw 'Dependency archive missing or wrong size; fetch Git LFS object.' }
if ((Get-FileHash -LiteralPath $archive.FullName -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected) { throw 'Dependency archive SHA256 mismatch.' }
Write-Host 'Archive matches upstream LFS pointer; provenance and safety are NOT established.'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($archive.FullName)
try {
  $zip.Entries | Select-Object FullName, Length | ConvertTo-Json -Depth 3 | Set-Content -Encoding UTF8 dependency-inventory.json
  foreach ($entry in $zip.Entries) {
    $name = $entry.FullName.Replace('\','/')
    if ($name -match '(^/|:|(^|/)\.\.(/|$))') { throw "Unsafe archive path: $name" }
  }
} finally { $zip.Dispose() }
$required = @('3rdparty/lib/x64/SDL2.lib','3rdparty/lib/x64/SDL2_mixer.lib','3rdparty/lib/x64/SDL2_ttf.lib','3rdparty/lib/x64/glew32.lib','3rdparty/lib/x64/zlib.lib','3rdparty/ffmpeg/lib/avcodec.lib','3rdparty/ffmpeg/lib/avformat.lib','3rdparty/ffmpeg/lib/avutil.lib','3rdparty/ffmpeg/lib/swscale.lib','3rdparty/ffmpeg/lib/swresample.lib')
$inventory = Get-Content dependency-inventory.json -Raw | ConvertFrom-Json
$missing = @($required | Where-Object { $_ -notin $inventory.FullName })
Write-Host "Archive entries: $($inventory.Count)"
foreach ($item in $missing) { Write-Warning "Missing required library: $item" }
if ($Build -and $missing.Count -gt 0) { throw "Build blocked: $($missing.Count) required libraries missing." }
if ($Build) {
  throw 'Build blocked: dependency provenance and versions have not been approved. Do not execute bundled CMake or binaries yet.'
}
