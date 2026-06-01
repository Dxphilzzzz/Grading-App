# Run after completing Firebase Console steps 1–4 in FIREBASE_SETUP.md
# Usage (from project root):
#   .\scripts\complete_firebase_setup.ps1 -ProjectId "your-firebase-project-id"

param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectId,

    [string[]]$Platforms = @("android", "web")
)

$ErrorActionPreference = "Stop"

$pubBin = Join-Path $env:LOCALAPPDATA "Pub\Cache\bin"
if (Test-Path $pubBin) {
    $env:Path = "$pubBin;$env:Path"
}

Write-Host "Checking FlutterFire CLI..."
flutterfire --version

Write-Host "Checking Firebase CLI..."
firebase --version

Write-Host ""
Write-Host "If you are not logged in, run: firebase login"
Write-Host "Then re-run this script."
Write-Host ""

$platformArg = ($Platforms -join ",")
flutterfire configure --yes `
    --project=$ProjectId `
    --platforms=$platformArg `
    --android-package-name=com.example.banzon_gradeapp `
    --overwrite-firebase-options

Write-Host ""
Write-Host "Deploying Firestore security rules..."
firebase deploy --only firestore:rules --project $ProjectId

Write-Host ""
Write-Host "Done. Run: flutter run"
