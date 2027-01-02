# Creates the Play UPLOAD key on this PC (run once, by the owner).
# keytool asks for the password itself: nobody else sees it. Keep the .jks
# file and the password safe (password manager + a backup copy of the file).
# Losing them means asking Google to reset the upload key.
$jdk = "C:\Program Files\Java\jdk-23\bin\keytool.exe"
$store = Join-Path $env:USERPROFILE "chakirisathi-upload.jks"
if (Test-Path $store) { Write-Host "Already exists: $store"; exit 1 }
& $jdk -genkeypair -v -keystore $store -alias upload -keyalg RSA -keysize 2048 -validity 10000 `
  -dname "CN=Chakiri Sathi, O=Chakiri Sathi, C=IN"
if ($LASTEXITCODE -ne 0) { exit 1 }
$props = Join-Path $PSScriptRoot "..\android\key.properties"
# Passwords are NOT written here; release builds read them from env vars:
#   $env:UPLOAD_STORE_PASSWORD / $env:UPLOAD_KEY_PASSWORD (set in the same window before building).
"storeFile=$($store -replace '\\','/')`nkeyAlias=upload" | Set-Content -Encoding ascii $props
Write-Host "Created $store and android/key.properties (no passwords stored)."
Write-Host "SHA-1 for Firebase (add it to the Android app in Firebase console):"
# Never pipe this: keytool shows the typed password when its output is piped.
& $jdk -list -v -keystore $store -alias upload
