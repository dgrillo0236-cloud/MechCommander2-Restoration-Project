param([string]$BuildDir = "build64", [string]$OutputDir = "mc2-experimental")
$ErrorActionPreference = "Stop"
$release = Join-Path $BuildDir "Release"
$exe = Join-Path $release "mc2.exe"
if (!(Test-Path $exe -PathType Leaf)) { throw "Missing compiled mc2.exe" }
if (Test-Path $OutputDir) { throw "Output directory must be new" }
New-Item -ItemType Directory -Path $OutputDir | Out-Null
Copy-Item $exe $OutputDir
$pdb = Join-Path $release "mc2.pdb"
if (!(Test-Path $pdb -PathType Leaf)) { throw "Missing matching debug symbols" }
Copy-Item $pdb $OutputDir
Get-ChildItem $release -Filter *.dll -File | Copy-Item -Destination $OutputDir
$resource = Join-Path $BuildDir "out/res/Release/mc2res_64.dll"
if (!(Test-Path $resource -PathType Leaf)) { throw "Missing required mc2res_64.dll" }
$r = [IO.File]::ReadAllBytes((Resolve-Path $resource).Path)
$rp = [BitConverter]::ToInt32($r,60)
if ([BitConverter]::ToUInt32($r,$rp) -ne 0x4550 -or [BitConverter]::ToUInt16($r,$rp+4) -ne 0x8664 -or [BitConverter]::ToUInt16($r,$rp+24) -ne 0x20b) { throw "Invalid x64 resource DLL" }
Copy-Item $resource $OutputDir
$pkg = (Resolve-Path $OutputDir).Path
# Inspect PE headers directly, without executing the game.
$b = [IO.File]::ReadAllBytes((Join-Path $pkg "mc2.exe"))
$p = [BitConverter]::ToInt32($b, 60)
if ([BitConverter]::ToUInt32($b,$p) -ne 0x4550) { throw "Invalid PE signature" }
if ([BitConverter]::ToUInt16($b,$p+4) -ne 0x8664) { throw "Not AMD64" }
if ([BitConverter]::ToUInt16($b,$p+24) -ne 0x20b) { throw "Not PE32+" }
$flags = [BitConverter]::ToUInt16($b,$p+24+70)
if (($flags -band 0x160) -ne 0x160) { throw "Missing ASLR, high entropy VA or NX flags" }
"AMD64 PE32+; ASLR, high entropy VA and NX present" | Set-Content (Join-Path $pkg "PE-security.txt")
# Record dependency licenses and installed package metadata.
$installed = Join-Path $BuildDir "vcpkg_installed"
$share = Join-Path $installed "x64-windows/share"
if (!(Test-Path $share)) { throw "Missing vcpkg license directory" }
Get-ChildItem $share -Directory | ForEach-Object {
    $copyright = Join-Path $_.FullName "copyright"
    if (Test-Path $copyright) {
        $dest = Join-Path $pkg ("licenses/" + $_.Name)
        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item $copyright $dest
    }
}
Copy-Item (Join-Path $installed "vcpkg/status") (Join-Path $pkg "vcpkg-status.txt")
Copy-Item "WINDOWS10-TESTING.md" $pkg
git rev-parse HEAD | Set-Content (Join-Path $pkg "source-commit.txt")
# Fail closed if Defender cannot scan; never disable or bypass it.
$status = Get-MpComputerStatus
if (!$status.AntivirusEnabled -or !$status.AMServiceEnabled) { throw "Defender unavailable" }
$start = Get-Date
Start-MpScan -ScanType CustomScan -ScanPath $pkg
$hits = @(Get-MpThreatDetection | Where-Object { $_.InitialDetectionTime -ge $start -or ($_.Resources -join " ") -like "*$pkg*" })
if ($hits.Count) { throw "Defender reported detections; inspect runner logs" }
$status | Select-Object AntivirusEnabled, AMServiceEnabled, AntivirusSignatureVersion, AntivirusSignatureLastUpdated | ConvertTo-Json | Set-Content (Join-Path $pkg "Defender-status.json")
Get-ChildItem $pkg -Recurse -File | Sort-Object FullName | ForEach-Object {
    $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
    "$hash  $($_.FullName.Substring($pkg.Length+1).Replace('\','/'))"
} | Set-Content (Join-Path $pkg "SHA256SUMS.txt")
