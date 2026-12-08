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

# Forward platform and cache options to the parent build.
$ParentArguments = @()
$NextIsPlatform = $false
foreach ($Argument in $BuildArguments) {
    if ($NextIsPlatform) {
        $ParentArguments += @('--platform', $Argument)
        $NextIsPlatform = $false
    } elseif ($Argument -eq '--platform') {
        $NextIsPlatform = $true
    } elseif ($Argument.StartsWith('--platform=') -or $Argument -eq '--no-cache' -or $Argument.StartsWith('--no-cache=')) {
        $ParentArguments += $Argument
    }
}
if ($NextIsPlatform) {
    throw '--platform requires a value.'
}

& (Join-Path $PSScriptRoot '../jazzy-webots/build.ps1') `
    -WebotsVariant $WebotsVariant @ParentArguments
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$PlatformArguments = @()
if ($WebotsVariant -eq 'embedded') {
    $PlatformArguments = @('--platform', 'linux/amd64')
}

& docker build `
    @BuildArguments `
    @PlatformArguments `
    --build-arg BASE_IMAGE_REPOSITORY=sylvarg/ros2-desktop-vnc `
    --build-arg "WEBOTS_BACKEND=$WebotsVariant" `
    -t sylvarg/ros2-desktop-vnc:jazzy-webots-rosconfr `
    $PSScriptRoot
exit $LASTEXITCODE
