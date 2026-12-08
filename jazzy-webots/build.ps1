[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Position = 0)]
    [ValidateSet('external', 'embedded')]
    [string]$WebotsVariant = 'external',
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$BuildArguments
)

$ErrorActionPreference = "Stop"
$WebotsVariant = $WebotsVariant.ToLowerInvariant()

$Backend = 'external'
$PlatformArguments = @()
if ($WebotsVariant -eq 'embedded') {
    $Backend = 'bundled'
    $PlatformArguments = @('--platform', 'linux/amd64')
}

& docker build `
    @BuildArguments `
    @PlatformArguments `
    --build-arg "WEBOTS_BACKEND=$Backend" `
    -t "sylvarg/ros2-desktop-vnc:jazzy-webots-$WebotsVariant" `
    $PSScriptRoot
exit $LASTEXITCODE
