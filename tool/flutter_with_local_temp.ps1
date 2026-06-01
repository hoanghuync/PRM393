param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]] $FlutterArguments
)

$projectRoot = Split-Path -Parent $PSScriptRoot
$localTemp = Join-Path $projectRoot '.flutter_tmp'

New-Item -ItemType Directory -Force -Path $localTemp | Out-Null
$env:TEMP = $localTemp
$env:TMP = $localTemp

Write-Host "Flutter temporary directory: $localTemp"
& flutter @FlutterArguments
exit $LASTEXITCODE
