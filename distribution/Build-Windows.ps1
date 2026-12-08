param(
    [string] $GodotConsole,
    [string] $WindowsTemplate,
    [string] $EngineNotices
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$output = Join-Path $project 'build/public-preview/windows'
$work = (New-Item -ItemType Directory -Path (Join-Path $output 'work') -Force).FullName
$package = (New-Item -ItemType Directory -Path (Join-Path $output 'package') -Force).FullName
New-Item -ItemType File -Path (Join-Path $project 'build/.gdignore') -Force | Out-Null
$release = 'https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable'
$noticesUrl = 'https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/COPYRIGHT.txt'
$noticesHash = 'CB1980C88089573BCACD7221D777C689BB8BBD778799F24C27FCA0FE5F774D6D'

function Get-VerifiedDownload([string] $Url, [string] $File, [string] $Sha256) {
    if (-not (Test-Path -LiteralPath $File) -or (Get-FileHash -LiteralPath $File).Hash -ne $Sha256) {
        Invoke-WebRequest -Uri $Url -OutFile $File -TimeoutSec 480
    }
    if ((Get-FileHash -LiteralPath $File).Hash -ne $Sha256) {
        throw "SHA-256 mismatch for $Url"
    }
}

if (-not $GodotConsole) {
    $editorArchive = 'Godot_v4.7.2-stable_win64.exe.zip'
    $download = Join-Path $work $editorArchive
    Get-VerifiedDownload "$release/$editorArchive" $download '731980F9608D61333E5BAF54A2EF17210ACC7A538446C0CB9969F002ACA1E953'
    Expand-Archive -LiteralPath $download -DestinationPath (Join-Path $work 'editor') -Force
    $GodotConsole = Join-Path $work 'editor/Godot_v4.7.2-stable_win64_console.exe'
}
$GodotConsole = (Resolve-Path -LiteralPath $GodotConsole).Path
$version = & $GodotConsole --version
if ($LASTEXITCODE -ne 0 -or $version -notmatch '^4\.7\.2\.stable\.official\.ed1daf0bf') {
    throw "Expected the official Godot 4.7.2 editor, got $version"
}

$profile = (New-Item -ItemType Directory -Force -Path (Join-Path $output ('profile-' + [guid]::NewGuid()))).FullName
$templates = (New-Item -ItemType Directory -Force -Path (Join-Path $profile 'Godot/export_templates/4.7.2.stable')).FullName
$templateName = 'windows_release_x86_64.exe'
$templatePath = Join-Path $templates $templateName
if ($WindowsTemplate) {
    Copy-Item -LiteralPath $WindowsTemplate -Destination $templatePath
} else {
    $templateArchive = 'Godot_v4.7.2-stable_export_templates.tpz'
    $download = Join-Path $work $templateArchive
    Get-VerifiedDownload "$release/$templateArchive" $download 'F298490B8D44D934BE425A5A65A51BF15F422428B229A06A6E11D9FFEA248011'
    $archive = [IO.Compression.ZipFile]::OpenRead($download)
    try {
        $entry = $archive.GetEntry("templates/$templateName")
        if (-not $entry) { throw "Missing $templateName in the official archive" }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $templatePath)
    } finally {
        $archive.Dispose()
    }
}

if (-not $EngineNotices) {
    $EngineNotices = Join-Path $work 'Godot-COPYRIGHT.txt'
    Get-VerifiedDownload $noticesUrl $EngineNotices $noticesHash
}
if ((Get-FileHash -LiteralPath $EngineNotices).Hash -ne $noticesHash) {
    throw 'The Godot license notices must match the official 4.7.2 notices'
}

$oldAppData = $env:APPDATA
$oldLocalAppData = $env:LOCALAPPDATA
try {
    $env:APPDATA = $profile
    $env:LOCALAPPDATA = $profile
    & $GodotConsole --headless --path $project --editor --import
    if ($LASTEXITCODE -ne 0) { throw 'Godot import failed' }

    foreach ($test in @('main_menu', 'gym_memory')) {
        $log = Join-Path $work "$test.log"
        & $GodotConsole --headless --path $project --script "res://tests/${test}_regression.gd" --quit-after 12000 *> $log
        $exitCode = $LASTEXITCODE
        Get-Content -LiteralPath $log
        if ($exitCode -ne 0 -or -not (Select-String -LiteralPath $log -SimpleMatch "$($test.ToUpperInvariant())_REGRESSION: 0 failure(s)")) {
            throw "Regression failed or timed out: $test"
        }
    }

    $binary = Join-Path $package 'NDeCe-Windows.exe'
    $log = Join-Path $work 'export.log'
    & $GodotConsole --headless --path $project --export-release 'NDeCê' $binary *> $log
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0 -or -not (Test-Path -LiteralPath $binary)) {
        Get-Content -LiteralPath $log -Tail 40
        throw 'Godot Windows export failed'
    }
    $privateResources = Select-String -LiteralPath $log -Pattern 'res://(?:private|tmp|tests|mobile|distribution|build)/|arcade_history(?:_v\d+)?\.cfg|combat_fighters(?:_v\d+)?\.cfg|\.(?:p12|pfx|keystore|jks|xlsx)\s*$'
    if ($privateResources) { throw 'Non-distribution resources appeared in the export log' }
} finally {
    $env:APPDATA = $oldAppData
    $env:LOCALAPPDATA = $oldLocalAppData
}

Copy-Item -LiteralPath (Join-Path $project 'LICENSE') -Destination (Join-Path $package 'LICENSE.txt') -Force
Copy-Item -LiteralPath (Join-Path $project 'docs/LICENCAS.md') -Destination $package -Force
Copy-Item -LiteralPath $EngineNotices -Destination (Join-Path $package 'Godot-COPYRIGHT.txt') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LEIA-ME.txt') -Destination $package -Force
Get-FileHash -LiteralPath $binary -Algorithm SHA256
