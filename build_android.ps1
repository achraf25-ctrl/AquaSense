param([Parameter(Mandatory=$true)][string]$Sdk)
$ErrorActionPreference = 'Stop'
$Sdk = (Resolve-Path $Sdk).Path.Replace('\','/')
if (!(Test-Path "$Sdk/build-tools/36.0.0")) { throw 'Build Tools 36.0.0 manquant' }
$env:ANDROID_HOME = $Sdk
$env:ANDROID_SDK_ROOT = $Sdk
if (Test-Path "$PSScriptRoot/tmp/maven") { $env:AQUASENSE_MAVEN = "$PSScriptRoot/tmp/maven" }
$env:GRADLE_USER_HOME = "$PSScriptRoot/tmp/gradle"
$env:TEMP = (New-Item -ItemType Directory -Force "$PSScriptRoot/tmp").FullName
$env:TMP = $env:TEMP
Push-Location "$PSScriptRoot/frontend/android"
try {
    if (!(Test-Path local.properties)) { throw 'Exécutez flutter pub get dans frontend.' }
    $original = [IO.File]::ReadAllBytes("$PWD/local.properties")
    try {
        $properties = (Get-Content local.properties) -replace '^sdk.dir=.*', "sdk.dir=$Sdk"
        if (!($properties -match '^sdk.dir=')) { $properties = @($properties) + "sdk.dir=$Sdk" }
        Set-Content local.properties $properties -Encoding ascii
        .\gradlew.bat --offline --max-workers=2 :app:assembleDebug
        if ($LASTEXITCODE) { throw 'Échec de la compilation Android' }
    } finally {
        [IO.File]::WriteAllBytes("$PWD/local.properties", $original)
    }
} finally {
    Pop-Location
}
