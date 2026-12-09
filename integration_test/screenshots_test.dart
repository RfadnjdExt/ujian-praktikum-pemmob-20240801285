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