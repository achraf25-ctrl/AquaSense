param([string]$Device='chrome', [string]$ApiBaseUrl='')
$ErrorActionPreference = 'Stop'
$env:TEMP = (New-Item -ItemType Directory -Force "$PSScriptRoot/tmp").FullName
$env:TMP = $env:TEMP
Push-Location "$PSScriptRoot/frontend"
try {
    $options = @('run','-d',$Device)
    if ($Device -in 'chrome','edge','web-server') {
        $options += @('--web-port=5173','--web-hostname=127.0.0.1')
    }
    if ($ApiBaseUrl) { $options += "--dart-define=API_BASE_URL=$ApiBaseUrl" }
    flutter @options
} finally {
    Pop-Location
}
