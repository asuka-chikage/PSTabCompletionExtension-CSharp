[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param (
    [ValidateSet('Windows', 'CurrentSession')]
    [string]$DefaultAbbrs = 'CurrentSession',

    [ValidateNotNullOrEmpty()]
    [string]$TargetLiteralPath = (Join-Path $PSScriptRoot 'build')
)

$ErrorActionPreference = 'Stop'

$projectPath = Join-Path $PSScriptRoot 'PSTabCompletionExtension-CSharp.csproj'
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($TargetLiteralPath)
$interfacePath = Join-Path $PSScriptRoot 'src/PowershellInterface/Enable-AbbreviationCompletion.ps1'

if (Test-Path -LiteralPath $outputPath) {
    $outputDirectory = Get-Item -LiteralPath $outputPath -Force
    if (-not $outputDirectory.PSIsContainer -or
        ($outputDirectory.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
        throw "Output path must be a regular directory: $outputPath"
    }

}

Write-Host 'Warning: You are responsible for removing old versions. This script does not delete old files. Building and copying may overwrite files with the same names in the output directory, and obsolete files may remain.' -ForegroundColor Yellow
if (-not $PSCmdlet.ShouldProcess($outputPath, 'Generate the abbreviation constructor, build the project, and copy the interface script (existing files may be overwritten)')) {
    return
}

$constructorPath = Join-Path $PSScriptRoot 'src/AbbrMarcher/constructor.cs'
$generatorPath = Join-Path $PSScriptRoot 'src/AbbrMarcher/GenearateConstructor.cs.ps1'
& $generatorPath -DefaultAbbrs $DefaultAbbrs | Set-Content -LiteralPath $constructorPath -Encoding utf8

dotnet build $projectPath --configuration Release --output $outputPath
if ($LASTEXITCODE -ne 0) {
    throw "Compile Failed: $LASTEXITCODE"
}

Copy-Item -LiteralPath $interfacePath -Destination $outputPath -Force
