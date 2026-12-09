import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config.dart';
import 'l10n/app_localizations.dart';
import 'providers/book_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/add_book_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';

void main() => runApp(const BookCatalogApp());

class BookCatalogApp extends StatelessWidget {
  const BookCatalogApp({super.key});

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppConfig.seedColor,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => BookProvider()..init()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Book Catalog',
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: settings.themeMode,
          locale: settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: '/',
          routes: {
            '/': (_) => const HomeScreen(),
            '/add': (_) => const AddBookScreen(),
            '/detail': (_) => const DetailScreen(),
          },
        ),
      ),
    );
  }
}
