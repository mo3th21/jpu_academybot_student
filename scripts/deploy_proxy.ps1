<#
deploy_proxy.ps1
Interactive helper to configure and deploy the proxy Cloud Function.

USAGE: run this locally in PowerShell. You must be logged in with `firebase login`.
This script will ask for your Firebase project id and Deepseek key, set the Functions
config values, install dependencies in `functions/` (if needed) and deploy the proxy.

Security: the script does NOT store secrets in the repository. It only writes a local
.env file (contains only the `CORS_PROXY_URL`) after deployment.
#>

param()

function Read-Secret($prompt) {
    # Avoid PowerShell parsing issue with $prompt: inside double quotes
    Write-Host -NoNewline ($prompt + ': ') -ForegroundColor Yellow
    $sec = Read-Host -AsSecureString
    return [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
}

Write-Host "== Proxy deploy helper ==" -ForegroundColor Cyan

# 1) project id
$project = Read-Host "Firebase project id (example: jpuacademybot)"
if ([string]::IsNullOrWhiteSpace($project)) {
    Write-Error "Project id is required. Aborting."
    exit 1
}

# 2) deepseek key (secure)
$key = Read-Secret "Enter Deepseek secret key (sk-...)"
if ([string]::IsNullOrWhiteSpace($key)) {
    Write-Error "Deepseek key required. Aborting."
    exit 1
}

# 3) allowed origin (optional)
$allowed = Read-Host "Allowed origin for CORS (press Enter for http://localhost:8080)"
if ([string]::IsNullOrWhiteSpace($allowed)) { $allowed = 'http://localhost:8080' }

Write-Host "Setting Functions config..." -ForegroundColor Green
firebase functions:config:set deepseek.key="$key" --project $project
firebase functions:config:set cors.allowed_origin="$allowed" --project $project

Write-Host "Installing functions dependencies (npm install)..." -ForegroundColor Green
# Ensure we run npm install inside the repository's functions folder
$functionsPath = Join-Path -Path (Get-Location).Path -ChildPath 'functions'
if (-Not (Test-Path $functionsPath)) {
    Write-Error "Could not find functions folder at $functionsPath"
    exit 1
}
Push-Location -Path $functionsPath
npm install
Pop-Location

Write-Host "Deploying proxy function..." -ForegroundColor Green
firebase deploy --only functions:proxyDeepseek --project $project

Write-Host "\nWhen deploy finishes, copy the proxy function URL from the deploy output." -ForegroundColor Cyan
$url = Read-Host "Paste the full function URL here (or press Enter to skip)"
if (-not [string]::IsNullOrWhiteSpace($url)) {
    Write-Host "Writing local .env with CORS_PROXY_URL..." -ForegroundColor Green
    $envPath = Join-Path -Path (Resolve-Path ..).Path -ChildPath '.env'
    Set-Content -Path $envPath -Value "CORS_PROXY_URL=$url" -Encoding UTF8
    Write-Host ".env updated at $envPath" -ForegroundColor Green
}

Write-Host "Done. Restart your Flutter web app (flutter run -d chrome) and test the chat." -ForegroundColor Cyan
