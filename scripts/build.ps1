param(
    [Parameter(Mandatory=$true)][string]$SdkPath,
    [Parameter(Mandatory=$true)][string]$DeveloperKey
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$SdkPath = (Resolve-Path -LiteralPath $SdkPath).Path
$compiler = Join-Path $SdkPath 'bin\monkeyc.bat'
if (!(Test-Path -LiteralPath $compiler -PathType Leaf)) { throw "Connect IQ compiler not found: $compiler" }
if (!(Test-Path -LiteralPath $DeveloperKey -PathType Leaf)) { throw "Developer key not found" }
$key = (Resolve-Path -LiteralPath $DeveloperKey).Path
$out = Join-Path $root 'build'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$prg = Join-Path $out 'TraSon_FR165.prg'
if (Test-Path -LiteralPath $prg) { Remove-Item -LiteralPath $prg }
Push-Location $root
try {
    & $compiler -f monkey.jungle -d fr165 -y $key -o $prg
    if ($LASTEXITCODE -ne 0) { throw "Monkey C compilation failed: $LASTEXITCODE" }
    if (!(Test-Path -LiteralPath $prg -PathType Leaf) -or (Get-Item -LiteralPath $prg).Length -eq 0) { throw "No valid output file produced" }
    Get-FileHash -Algorithm SHA256 -LiteralPath $prg
} finally { Pop-Location }
