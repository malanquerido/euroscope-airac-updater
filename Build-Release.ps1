param([Parameter(Mandatory)][string]$Tag)
$ErrorActionPreference = 'Stop'
if ($Tag -cnotmatch '^v[0-9]{8}-[0-9]+\z') { throw 'Expected vYYYYMMDD-revision.' }
$src = Join-Path $PSScriptRoot 'src/powershell'
$names = 'update.ps1', 'custom-sample.ps1', 'run.bat'
$files = foreach ($name in $names) { Join-Path $src $name }
foreach ($file in $files) {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing $file" }
    if ($file -like '*.ps1') {
        $errors = $null
        $null = [Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$errors)
        if ($errors) { throw ($errors | Out-String) }
    }
}
$scriptText = Get-Content -LiteralPath $files[0] -Raw
if ($scriptText -cnotmatch '(?m)^\$scriptversion\s*=\s*"([^"]+)"' -or $Matches[1] -cne $Tag) {
    throw 'The tag must match $scriptversion in update.ps1.'
}
$dist = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$zip = Join-Path $dist 'euroscope-airac-updater.zip'
Compress-Archive -LiteralPath $files -DestinationPath $zip -Force
$archive = [IO.Compression.ZipFile]::OpenRead($zip)
try {
    if (Compare-Object $names $archive.Entries.FullName -CaseSensitive) { throw 'Unexpected ZIP layout.' }
} finally { $archive.Dispose() }
$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
Set-Content "$zip.sha256" "$hash  euroscope-airac-updater.zip" -Encoding ASCII
# Legacy website only. The GitHub updater reads the release tag.
Set-Content (Join-Path $dist 'euroscope-airac-updater.version') $Tag -Encoding ASCII -NoNewline
