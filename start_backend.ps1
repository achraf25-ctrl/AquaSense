$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/backend"
try {
    & ./.venv/Scripts/python.exe -m app.run
} finally {
    Pop-Location
}
