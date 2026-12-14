$proj = "c:\Users\李想\Documents\骰子软件"
$counterPath = Join-Path $proj "build_counter.json"
$gradlePath  = Join-Path $proj "android\app\build.gradle"

$counter = Get-Content $counterPath -Raw | ConvertFrom-Json
$nextVer = [int]$counter.version + 1

# 1. 改 build.gradle 里的 versionCode / versionName
$gradle = Get-Content $gradlePath -Raw
$gradle = $gradle -replace 'versionCode \d+', "versionCode $nextVer"
$gradle = $gradle -replace 'versionName "[^"]+"', "versionName `"$nextVer.0`""
Set-Content -Path $gradlePath -Value $gradle -Encoding UTF8
Write-Output "versionCode -> $nextVer"

# 2. 同步 www 资源
Copy-Item "$proj\index.html","$proj\manifest.json" "$proj\www\" -Force

# 3. cap sync
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot"
$env:ANDROID_HOME = "C:\Android\Sdk"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
Push-Location $proj
npx cap sync android 2>&1 | Select-Object -Last 1

# 4. gradle build
Push-Location (Join-Path $proj "android")
.\gradlew.bat assembleDebug --no-daemon 2>&1 | Select-Object -Last 1
Pop-Location

# 5. 复制 APK + 更新 counter
$apkSrc = Join-Path $proj "android\app\build\outputs\apk\debug\app-debug.apk"
$apkDst = Join-Path $proj "抽取_v$nextVer.apk"
Copy-Item $apkSrc $apkDst -Force

$counter = @{ version = $nextVer; updated_at = (Get-Date).ToString("yyyy/MM/dd HH:mm:ss") }
$counter | ConvertTo-Json | Set-Content $counterPath -Encoding UTF8

Pop-Location
Write-Output "OK -> $apkDst"
