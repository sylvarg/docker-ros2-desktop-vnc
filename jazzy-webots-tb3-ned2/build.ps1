param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$BuildArguments
)

$ErrorActionPreference = "Stop"

$ParentArguments = @($BuildArguments | Where-Object { $_ -eq '--no-cache' -or $_ -like '--no-cache=*' })
& (Join-Path $PSScriptRoot '../jazzy-webots-tb3/build.ps1') @ParentArguments
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

& docker build `
    -t sylvarg/ros2-desktop-vnc:jazzy-webots-tb3-ned2 `
    @BuildArguments `
    $PSScriptRoot
exit $LASTEXITCODE
