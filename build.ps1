# Builds the flashable module zip with forward-slash entry paths
# (Compress-Archive produces backslash separators that Magisk cannot flash).
# Run from repo root: ./build.ps1
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$version = (Get-Content "module\module.prop" | Where-Object { $_ -like "version=*" }) -replace "^version=", ""
$out = Join-Path $PWD "Green-Screen-Fix-$version.zip"

if (Test-Path $out) { Remove-Item $out }

$zip = [IO.Compression.ZipFile]::Open($out, [IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem -Recurse -File "module" | ForEach-Object {
        $rel = $_.FullName.Substring((Resolve-Path "module").Path.Length + 1) -replace "\\", "/"
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $rel, [IO.Compression.CompressionLevel]::Optimal)
        Write-Host "  + $rel"
    }
}
finally { $zip.Dispose() }

Write-Host "Built $out" -ForegroundColor Green
