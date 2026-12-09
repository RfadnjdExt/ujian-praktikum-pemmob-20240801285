param([string]$Device = '')

if (-not (Test-Path 'pubspec.yaml')) {
    Write-Host 'Jalankan script ini dari folder project (yang berisi pubspec.yaml).'
    exit 1
}

$apk = 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path $apk)) {
    Write-Host "APK tidak ditemukan: $apk. Jalankan 'flutter build apk --release' dulu."
    exit 1
}

$adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
if (-not $adb) { $adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe' }
if (-not (Test-Path $adb)) {
    Write-Host 'adb tidak ditemukan. Pasang Android SDK platform-tools atau tambahkan adb ke PATH.'
    exit 1
}

$pkg = 'com.example.ujian_praktikum'
$gradle = Get-ChildItem 'android\app' -Filter 'build.gradle*' | Select-Object -First 1
if ($gradle) {
    $m = [regex]::Match((Get-Content $gradle.FullName -Raw), 'applicationId\s*=?\s*["'']([^"'']+)["'']')
    if ($m.Success) { $pkg = $m.Groups[1].Value }
}

$a = @()
if ($Device) { $a = @('-s', $Device) }

$script:fail = 0

function Check($ok, $msg) {
    if ($ok) {
        Write-Host "[OK]      $msg" -ForegroundColor Green
    } else {
        Write-Host "[GAGAL]   $msg" -ForegroundColor Red
        $script:fail++
    }
}

function Soft($ok, $msg, $hint) {
    if ($ok) {
        Write-Host "[OK]      $msg" -ForegroundColor Green
    } else {
        Write-Host "[PERIKSA] $msg ($hint)" -ForegroundColor Yellow
    }
}

$devices = @((& $adb @a devices) | Select-String -Pattern "`tdevice$")
Check ($devices.Count -ge 1) 'HP terhubung'
if ($devices.Count -lt 1) { exit 1 }

& $adb @a install -r $apk | Out-Null
$installed = ($LASTEXITCODE -eq 0)
Check $installed 'APK release terpasang'
if (-not $installed) { exit 1 }

$info = (& $adb @a shell dumpsys package $pkg) | Out-String
Check ($info -match 'android.permission.INTERNET') 'Izin INTERNET ada di APK release'
Check ($info -match 'android.permission.ACCESS_FINE_LOCATION') 'Izin lokasi (FINE) ada di APK release'
Check ($info -match 'android.permission.ACCESS_COARSE_LOCATION') 'Izin lokasi (COARSE) ada di APK release'

& $adb @a shell pm clear $pkg | Out-Null
& $adb @a shell pm grant $pkg android.permission.ACCESS_FINE_LOCATION
& $adb @a shell pm grant $pkg android.permission.ACCESS_COARSE_LOCATION
& $adb @a logcat -c
& $adb @a shell input keyevent KEYCODE_WAKEUP
& $adb @a shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 | Out-Null

Write-Host 'Menunggu aplikasi dibuka dan data dimuat (sekitar 12 detik)...'
Start-Sleep -Seconds 12

$procId = ((& $adb @a shell pidof $pkg) | Out-String).Trim()
Check ($procId -ne '') 'Aplikasi berjalan (tidak langsung tertutup)'

$log = (& $adb @a logcat -d -s AndroidRuntime:E) | Out-String
Check (-not ($log -match 'FATAL EXCEPTION')) 'Tidak ada crash (FATAL EXCEPTION) di logcat'

$uiFile = Join-Path $env:TEMP 'ui_check.xml'
if (Test-Path $uiFile) { Remove-Item $uiFile -Force }
$ui = ''
for ($i = 0; $i -lt 3 -and ($ui -notmatch 'Penulis Demo'); $i++) {
    & $adb @a shell uiautomator dump /sdcard/ui_check.xml 2>$null | Out-Null
    & $adb @a pull /sdcard/ui_check.xml $uiFile 2>$null | Out-Null
    if (Test-Path $uiFile) { $ui = Get-Content $uiFile -Raw }
    Start-Sleep -Seconds 3
}

Soft ($ui -match '20240801285 - Book Catalog') 'Judul AppBar memuat NIM' 'tidak terbaca otomatis, lihat screenshots\release_check.png'
Soft ($ui -match 'Penulis Demo') 'Data awal dari API (GET) tampil di daftar' 'tidak terbaca otomatis, lihat screenshots\release_check.png'

New-Item -ItemType Directory -Force -Path 'screenshots' | Out-Null
& $adb @a shell screencap -p /sdcard/release_check.png
& $adb @a pull /sdcard/release_check.png 'screenshots\release_check.png' 2>$null | Out-Null
if (Test-Path 'screenshots\release_check.png') {
    Write-Host 'Screenshot tersimpan: screenshots\release_check.png'
}

Write-Host ''
if ($script:fail -eq 0) {
    Write-Host 'Semua pemeriksaan wajib lolos.' -ForegroundColor Green
    exit 0
} else {
    Write-Host "$($script:fail) pemeriksaan gagal." -ForegroundColor Red
    exit 1
}
