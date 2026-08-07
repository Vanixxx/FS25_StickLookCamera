# build.ps1 - baut das Release-ZIP von StickLook Camera aus einer Positivliste.
# Nur ModHub-erlaubte Dateien landen im ZIP (kein docs/, kein Wurzelordner).
# Ergebnis: ..\builds\FS25_StickLookCamera.zip  (builds/ liegt AUSSERHALB des Repos)
#
# Aufruf (in PowerShell, im Ordner repo/):   .\build.ps1

$ErrorActionPreference = "Stop"

$repo   = Split-Path -Parent $MyInvocation.MyCommand.Path      # ...\repo
$src    = Join-Path $repo "src"
$outDir = Join-Path (Split-Path -Parent $repo) "builds"        # ...\builds
$zip    = Join-Path $outDir "FS25_StickLookCamera.zip"

# Positivliste (relativ zu src) - genau diese Dateien duerfen ins ZIP
$files = @(
    "modDesc.xml",
    "icon_stickLook.dds",
    "scripts/JoystickCamera.lua",
    "scripts/JoystickCameraRegister.lua"
)

New-Item -ItemType Directory -Path $outDir -Force | Out-Null
if (Test-Path $zip) { Remove-Item $zip -Force }

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $files) {
        $full = Join-Path $src $f
        if (-not (Test-Path $full)) { throw "Datei fehlt: $full" }
        $entry = $f -replace '\\', '/'   # ZIP-Eintraege mit Forward-Slash
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $full, $entry) | Out-Null
    }
}
finally {
    $archive.Dispose()
}

Write-Host "Erstellt: $zip"
Write-Host "Inhalt:"
$files | ForEach-Object { Write-Host "  $_" }
