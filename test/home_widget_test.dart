import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ujian_praktikum/l10n/app_localizations.dart';
import 'package:ujian_praktikum/models/book.dart';
import 'package:ujian_praktikum/providers/book_provider.dart';
import 'package:ujian_praktikum/providers/settings_provider.dart';
import 'package:ujian_praktikum/screens/home_screen.dart';
import 'package:ujian_praktikum/services/api_service.dart';
import 'package:ujian_praktikum/services/storage_service.dart';

class FakeApi extends ApiService {
  @override
  Future<List<Book>> fetchBooks() async =>
      [const Book(id: 1, title: 'Buku A', author: 'Penulis Demo 1')];
}

class FakeStorage extends StorageService {
  List<Book> saved = [];
  @override
  Future<List<Book>> load() async => saved;
  @override
  Future<void> save(List<Book> books) async => saved = books;
}

void main() {
  testWidgets('AppBar memuat NIM dan tombol tambah buku tersedia',
      (tester) async {
    final provider = BookProvider(api: FakeApi(), storage: FakeStorage());
    await provider.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('20240801285 - Book Catalog'), findsOneWidget);
    expect(find.byKey(HomeScreen.addButtonKey), findsOneWidget);
    expect(find.text('Buku A'), findsOneWidget);
  });
}
