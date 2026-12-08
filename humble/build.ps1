param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$BuildArguments
)

$ErrorActionPreference = "Stop"

& docker build `
    -t sylvarg/ros2-desktop-vnc:humble `
    @BuildArguments `
    $PSScriptRoot
exit $LASTEXITCODE
