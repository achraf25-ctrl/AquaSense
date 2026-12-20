$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
$env:AQUASENSE_MAVEN="$PWD/tmp/maven"
$base = Join-Path $env:GRADLE_RO_DEP_CACHE 'modules-2/files-2.1'
Get-ChildItem $base -File -Recurse | Where-Object Extension -in '.jar','.aar','.pom','.module' | ForEach-Object {
    $version=$_.Directory.Parent
    $module=$version.Parent
    $group=$module.Parent.Name.Replace('.','/')
    $dest="$env:AQUASENSE_MAVEN/$group/$($module.Name)/$($version.Name)"
    if (!(Test-Path "$dest/$($_.Name)")) {
        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item -LiteralPath $_.FullName -Destination $dest
    }
}

} finally {
    Pop-Location
}
$env:AQUASENSE_MAVEN="$PSScriptRoot/tmp/maven"
foreach ($path in @('org/jetbrains/kotlin/kotlin-stdlib/2.4.0/kotlin-stdlib-2.4.0.pom','org/jetbrains/annotations/23.0.0/annotations-23.0.0.pom')) {
    if (Test-Path "$env:AQUASENSE_MAVEN/$path") { continue }
    curl.exe -fsSL --max-time 25 "https://repo.maven.apache.org/maven2/$path" -o "$env:AQUASENSE_MAVEN/$path"
    if ($LASTEXITCODE) { throw 'Maven inaccessible' }
}
$env:AQUASENSE_MAVEN="$PSScriptRoot/tmp/maven"
foreach ($path in @('org/jetbrains/kotlin/kotlin-stdlib/2.4.0/kotlin-stdlib-2.4.0.module','org/jetbrains/kotlin/kotlin-stdlib-common/1.8.20/kotlin-stdlib-common-1.8.20.pom','org/jetbrains/kotlin/kotlin-stdlib-common/1.8.20/kotlin-stdlib-common-1.8.20.jar')) {
    if (Test-Path "$env:AQUASENSE_MAVEN/$path") { continue }
    curl.exe --create-dirs -fsSL --max-time 25 "https://repo.maven.apache.org/maven2/$path" -o "$env:AQUASENSE_MAVEN/$path"
    if ($LASTEXITCODE) { throw 'Maven inaccessible' }
}

