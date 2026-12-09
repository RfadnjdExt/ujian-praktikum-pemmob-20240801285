param([string]$Device = '')

$ErrorActionPreference = 'Stop'

function Save-Text($path, $text) {
    $dir = Split-Path $path -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $full = Join-Path (Get-Location) $path
    [System.IO.File]::WriteAllText($full, $text, (New-Object System.Text.UTF8Encoding($false)))
}

if (-not (Test-Path 'pubspec.yaml')) {
    Write-Host 'Jalankan script ini dari folder project (yang berisi pubspec.yaml).'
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

$driver = @'
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
      final file = File('screenshots/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}
'@

$test = @'
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ujian_praktikum/main.dart' as app;
import 'package:ujian_praktikum/screens/home_screen.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final bookTile =
      find.byWidgetPredicate((w) => w is ListTile && w.isThreeLine == true);

  Future<void> settle(WidgetTester t) async {
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
  }

  Future<void> waitFor(WidgetTester t, bool Function() done,
      {int seconds = 20}) async {
    for (var i = 0; i < seconds * 2 && !done(); i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    await settle(t);
  }

  Future<void> shot(WidgetTester t, String name) async {
    await settle(t);
    await binding.takeScreenshot(name);
  }

  BuildContext ctx(WidgetTester t) => t.element(find.byType(Scaffold).first);
  ScaffoldState scaffold(WidgetTester t) =>
      t.state<ScaffoldState>(find.byType(Scaffold).first);

  Future<void> openDrawer(WidgetTester t) async {
    scaffold(t).openDrawer();
    await settle(t);
  }

  Future<void> closeDrawer(WidgetTester t) async {
    scaffold(t).closeDrawer();
    await settle(t);
  }

  Future<void> setLang(WidgetTester t, String code) async {
    if (Localizations.localeOf(ctx(t)).languageCode == code) return;
    await openDrawer(t);
    await t.tap(find.text(code.toUpperCase()));
    await settle(t);
    await closeDrawer(t);
  }

  Future<void> setDark(WidgetTester t, bool dark) async {
    if ((Theme.of(ctx(t)).brightness == Brightness.dark) == dark) return;
    await t.tap(find.byIcon(dark ? Icons.dark_mode : Icons.light_mode));
    await settle(t);
  }

  Future<void> goBack(WidgetTester t) async {
    await t.tap(find.byType(BackButton));
    await settle(t);
  }

  testWidgets('ambil screenshot', (t) async {
    app.main();
    await waitFor(t, () => bookTile.evaluate().isNotEmpty);
    await binding.convertFlutterSurfaceToImage();
    await settle(t);

    for (final lang in ['en', 'id']) {
      for (final dark in [false, true]) {
        await setLang(t, lang);
        await setDark(t, dark);
        final tag = '${dark ? 'dark' : 'light'}_$lang';

        await shot(t, 'katalog_$tag');

        await openDrawer(t);
        await shot(t, 'drawer_$tag');
        await closeDrawer(t);

        await t.tap(find.byKey(HomeScreen.addButtonKey));
        await settle(t);
        await t.enterText(find.byType(TextFormField).at(0), 'Laskar Pelangi');
        await t.enterText(find.byType(TextFormField).at(1), 'Andrea Hirata');
        await t.tap(find.byIcon(Icons.my_location));
        await waitFor(
          t,
          () => find
              .byWidgetPredicate((w) =>
                  w is Text && RegExp(r'\d+\.\d{5}, ').hasMatch(w.data ?? ''))
              .evaluate()
              .isNotEmpty,
        );
        await shot(t, 'tambah_$tag');
        await goBack(t);
        ScaffoldMessenger.of(ctx(t)).clearSnackBars();
        await settle(t);

        await t.tap(bookTile.first);
        await settle(t);
        await shot(t, 'detail_$tag');
        await goBack(t);
      }
    }
  });
}
'@

Save-Text 'test_driver\integration_test.dart' $driver
Save-Text 'integration_test\screenshots_test.dart' $test

$pub = Get-Content 'pubspec.yaml' -Raw
if ($pub -notmatch 'integration_test') {
    $pub = $pub -replace '(dev_dependencies:\r?\n\s+flutter_test:\r?\n\s+sdk: flutter\r?\n)', "`$1  integration_test:`n    sdk: flutter`n"
    Save-Text 'pubspec.yaml' $pub
}
if ((Get-Content 'pubspec.yaml' -Raw) -notmatch 'integration_test') {
    Write-Host 'Gagal menambah integration_test ke pubspec.yaml. Tambahkan manual di bawah dev_dependencies:'
    Write-Host '  integration_test:'
    Write-Host '    sdk: flutter'
    exit 1
}

flutter pub get
if ($LASTEXITCODE -ne 0) { exit 1 }

flutter build apk --debug
if ($LASTEXITCODE -ne 0) { exit 1 }

$adbArgs = @()
if ($Device) { $adbArgs = @('-s', $Device) }

& $adb @adbArgs install -r 'build\app\outputs\flutter-apk\app-debug.apk'
if ($LASTEXITCODE -ne 0) { Write-Host 'Gagal memasang APK. Pastikan HP terhubung dan USB debugging aktif.'; exit 1 }
& $adb @adbArgs shell pm grant $pkg android.permission.ACCESS_FINE_LOCATION
& $adb @adbArgs shell pm grant $pkg android.permission.ACCESS_COARSE_LOCATION

if (Test-Path 'screenshots') { Remove-Item 'screenshots' -Recurse -Force }

$drive = @('drive', '--driver=test_driver/integration_test.dart', '--target=integration_test/screenshots_test.dart')
if ($Device) { $drive += @('-d', $Device) }
flutter @drive

if (Test-Path 'screenshots') {
    Write-Host ''
    Write-Host 'Selesai. Screenshot ada di folder screenshots:'
    Get-ChildItem 'screenshots' | Select-Object -ExpandProperty Name
}
