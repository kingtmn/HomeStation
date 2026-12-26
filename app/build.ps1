$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutDir = Join-Path $Root "build"
$AppId = "dev.homestation.dashboard"
$VersionCode = 5
$VersionName = "1.4.0"
$MinSdk = 34
$TargetSdk = 36

function Find-Sdk {
    foreach ($c in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk", "$env:USERPROFILE\AppData\Local\Android\Sdk")) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    throw "Android SDK not found. Set ANDROID_HOME."
}
function Find-Java {
    if ($env:JAVA_HOME -and (Test-Path "$env:JAVA_HOME\bin\javac.exe")) { return $env:JAVA_HOME }
    $javac = Get-Command javac -ErrorAction SilentlyContinue
    if ($javac) { return (Split-Path -Parent (Split-Path -Parent $javac.Source)) }
    throw "JDK not found. Set JAVA_HOME."
}

$Sdk = Find-Sdk
$JavaHome = Find-Java
$Bt = Get-ChildItem "$Sdk\build-tools" | Sort-Object Name | Select-Object -Last 1
$AJar = Join-Path $Sdk "platforms\android-$TargetSdk\android.jar"
if (-not $Bt) { throw "build-tools missing" }
if (-not (Test-Path $AJar)) { throw "missing $AJar" }

Write-Host "== clean =="
if (Test-Path $OutDir) { Remove-Item $OutDir -Recurse -Force }
New-Item -ItemType Directory -Path "$OutDir\classes", "$OutDir\dex" -Force | Out-Null

Write-Host "== 1/7 aapt2 compile =="
& "$($Bt.FullName)\aapt2.exe" compile --dir "$Root\res" -o "$OutDir\res.zip"
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile failed" }

Write-Host "== 2/7 aapt2 link =="
& "$($Bt.FullName)\aapt2.exe" link -o "$OutDir\base.apk" -I $AJar --manifest "$Root\AndroidManifest.xml" `
    -A "$Root\assets" -R "$OutDir\res.zip" --min-sdk-version $MinSdk --target-sdk-version $TargetSdk `
    --version-code $VersionCode --version-name $VersionName --auto-add-overlay
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed" }

Write-Host "== 3/7 javac =="
$srcs = Get-ChildItem "$Root\src" -Recurse -Filter *.java | ForEach-Object { $_.FullName }
& "$JavaHome\bin\javac.exe" -encoding UTF-8 -source 17 -target 17 -nowarn -classpath $AJar -d "$OutDir\classes" $srcs
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Write-Host "== 4/7 d8 =="
& "$JavaHome\bin\jar.exe" cf "$OutDir\classes.jar" -C "$OutDir\classes" .
& "$($Bt.FullName)\d8.bat" --release --lib $AJar --min-api $MinSdk --output "$OutDir\dex" "$OutDir\classes.jar"
if ($LASTEXITCODE -ne 0) { throw "d8 failed" }

Write-Host "== 5/7 pack dex =="
Copy-Item "$OutDir\base.apk" "$OutDir\withdex.apk" -Force
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open("$OutDir\withdex.apk", "Update")
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$OutDir\dex\classes.dex", "classes.dex") | Out-Null
$zip.Dispose()

Write-Host "== 6/7 zipalign =="
& "$($Bt.FullName)\zipalign.exe" -f -p 4 "$OutDir\withdex.apk" "$OutDir\aligned.apk"
if ($LASTEXITCODE -ne 0) { throw "zipalign failed" }

Write-Host "== 7/7 sign =="
$Ks = $env:HOMESTATION_KEYSTORE
$KsPass = $env:HOMESTATION_KEYSTORE_PASS
$Alias = if ($env:HOMESTATION_KEY_ALIAS) { $env:HOMESTATION_KEY_ALIAS } else { "hs-public" }
if ($Ks -and (Test-Path $Ks) -and $KsPass) {
    $Apk = "$OutDir\HomeStation-$VersionName.apk"
    & "$($Bt.FullName)\apksigner.bat" sign --ks $Ks --ks-pass "pass:$KsPass" --key-pass "pass:$KsPass" --ks-key-alias $Alias --out $Apk "$OutDir\aligned.apk"
    $SignLabel = "keystore"
} else {
    $TestDir = if ($env:HOMESTATION_TEST_KEY_DIR) { $env:HOMESTATION_TEST_KEY_DIR } else { Join-Path $env:LOCALAPPDATA "homestation\signing" }
    New-Item -ItemType Directory -Path $TestDir -Force | Out-Null
    $TestKs = Join-Path $TestDir "homestation-public-test.jks"
    $TestPass = if ($env:HOMESTATION_TEST_PASS) { $env:HOMESTATION_TEST_PASS } else { "homestation-test" }
    if (-not (Test-Path $TestKs)) {
        & "$JavaHome\bin\keytool.exe" -genkeypair -keystore $TestKs -storepass $TestPass -keypass $TestPass `
            -alias $Alias -keyalg RSA -keysize 2048 -validity 3650 `
            -dname "CN=HomeStation Public Test, OU=DIY, O=HomeStation Contributors, C=US"
    }
    $Apk = "$OutDir\HomeStation-$VersionName-TESTSIGNED.apk"
    & "$($Bt.FullName)\apksigner.bat" sign --ks $TestKs --ks-pass "pass:$TestPass" --key-pass "pass:$TestPass" --ks-key-alias $Alias --out $Apk "$OutDir\aligned.apk"
    $SignLabel = "TEST signature, not a release key"
}
if ($LASTEXITCODE -ne 0) { throw "apksigner failed" }
& "$($Bt.FullName)\apksigner.bat" verify --print-certs $Apk | Select-Object -First 6
Write-Host "Built: $Apk"
Write-Host "Sign:  $SignLabel"
Write-Host "Package: $AppId"
