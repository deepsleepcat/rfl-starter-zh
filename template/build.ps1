param(
    [Parameter(Mandatory = $true)][string]$RflDir,
    [string]$JdkHome = $env:JAVA_HOME
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Require-File([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "Required file not found: $Path"
    }
    return (Get-Item -LiteralPath $Path).FullName
}

if (-not (Test-Path -LiteralPath $RflDir -PathType Container)) {
    throw "RFL installation directory not found: $RflDir"
}
$root = (Get-Item -LiteralPath $RflDir).FullName
$null = Require-File (Join-Path $root 'rusted-fabric-loader/rusted-fabric-loader-0.5.5.jar')
$loader = Require-File (Join-Path $root 'fabric-libs/fabric-loader-0.18.1.jar')
$api = Require-File (Join-Path $root 'javamods/rusted-fabric-api-0.3.28.jar')

if ($JdkHome) {
    $javac = Require-File (Join-Path $JdkHome 'bin/javac.exe')
    $jar = Require-File (Join-Path $JdkHome 'bin/jar.exe')
} else {
    $javac = (Get-Command javac.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
    $jar = Require-File (Join-Path (Split-Path -Parent $javac) 'jar.exe')
}

$manifestPath = Require-File (Join-Path $PSScriptRoot 'fabric.mod.json')
$sourceRoot = Join-Path $PSScriptRoot 'src'
$sources = @(Get-ChildItem -LiteralPath $sourceRoot -Filter '*.java' -Recurse -File | Sort-Object FullName | ForEach-Object FullName)
if ($sources.Count -eq 0) { throw "No Java source found: $sourceRoot" }

$metadata = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($metadata.id -cnotmatch '^[a-z][a-z0-9_-]{1,63}$') { throw 'Invalid mod id in fabric.mod.json.' }
$out = Join-Path $PSScriptRoot 'build'
$target = Join-Path $out ($metadata.id + '.jar')
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('rfl-template-' + [Guid]::NewGuid().ToString('N'))
$classes = Join-Path $scratch 'classes'
$packed = Join-Path $scratch 'mod.jar'

try {
    $null = New-Item -ItemType Directory -Path $classes -Force
    $classpath = $api + [IO.Path]::PathSeparator + $loader
    & $javac -proc:none -encoding UTF-8 --release 13 -classpath $classpath -d $classes @sources
    if ($LASTEXITCODE -ne 0) { throw "javac failed with exit code $LASTEXITCODE." }

    & $jar --create --file $packed -C $classes . -C $PSScriptRoot 'fabric.mod.json'
    if ($LASTEXITCODE -ne 0) { throw "jar failed with exit code $LASTEXITCODE." }

    $null = New-Item -ItemType Directory -Path $out -Force
    Copy-Item -LiteralPath $packed -Destination $target -Force
    Write-Output "Built: $target"
} finally {
    if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force }
}
