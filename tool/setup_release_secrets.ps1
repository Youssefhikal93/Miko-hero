# Sets up everything a release from main needs, once, on the owner's computer.
#
#   powershell -ExecutionPolicy Bypass -File tool\setup_release_secrets.ps1
#
# It makes the Android signing key (or reuses the one already made), asks for a
# Cloudflare token, and saves both as secrets of the GitHub repository. Nothing
# is printed and nothing is written into the repository. The key and its
# password stay in the folder below: keep a copy of it somewhere safe.
$ErrorActionPreference = 'Stop'
$repo = 'Youssefhikal93/Miko-hero'
$folder = Join-Path $HOME 'iam-hero-release-key'
$keystore = Join-Path $folder 'iam-hero.p12'
$passwordFile = Join-Path $folder 'password.txt'

function Save-Secret([string]$Name, [string]$Value) {
    $Value | gh secret set $Name --repo $repo
    if ($LASTEXITCODE -ne 0) { throw "GitHub did not accept $Name. Run 'gh auth login' and try again." }
}

$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool -and $env:JAVA_HOME) { $keytool = Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
if (-not $keytool -or -not (Test-Path $keytool)) { throw 'keytool was not found. Install a Java JDK first.' }

if (-not (Test-Path $keystore)) {
    New-Item -ItemType Directory -Force $folder | Out-Null
    $bytes = New-Object byte[] 24
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $password = [BitConverter]::ToString($bytes).Replace('-', '').ToLower()
    Set-Content -Path $passwordFile -Value $password -Encoding ascii -NoNewline
    # Read from a file, so the password is not visible in the process list.
    & $keytool -genkeypair -keystore $keystore -storetype PKCS12 -alias iam-hero `
        -keyalg RSA -keysize 4096 -validity 10950 -dname 'CN=Iam hero' `
        -storepass:file $passwordFile
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $keystore)) { throw 'The signing key could not be made.' }
    Write-Host "Made the Android signing key in $folder"
} else {
    Write-Host "Using the Android signing key in $folder"
}
Save-Secret 'ANDROID_KEYSTORE_BASE64' ([Convert]::ToBase64String([IO.File]::ReadAllBytes($keystore)))
Save-Secret 'ANDROID_KEYSTORE_PASSWORD' ([IO.File]::ReadAllText($passwordFile).Trim())

Write-Host ''
Write-Host 'Now the website. In the page that opens, choose Create Token, then the'
Write-Host 'template "Edit Cloudflare Workers", then your account, and copy the token.'
Start-Process 'https://dash.cloudflare.com/profile/api-tokens'
$secure = Read-Host 'Paste the Cloudflare token (it stays hidden)' -AsSecureString
$token = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)).Trim()
$account = (Read-Host 'Paste the Account ID (on the right of the Workers page in Cloudflare)').Trim()
if ($account -notmatch '^[0-9a-f]{32}$') { throw 'That is not an Account ID: it has 32 letters and digits.' }
Save-Secret 'CLOUDFLARE_API_TOKEN' $token
Save-Secret 'CLOUDFLARE_ACCOUNT_ID' $account

Write-Host ''
Write-Host "Done. Keep a copy of $folder somewhere safe:"
Write-Host 'without it, the Android app cannot be updated.'
