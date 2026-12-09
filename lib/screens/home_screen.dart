import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/settings_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const addButtonKey = Key('add_book_button');

  Future<void> _delete(BuildContext context, Book b) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await context.read<BookProvider>().deleteBook(b.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.bookDeleted)));
  }

  Widget _drawer(BuildContext context, AppLocalizations l10n) {
    final settings = context.watch<SettingsProvider>();
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ListTile(
                leading: Icon(Icons.person), title: Text(AppConfig.studentName)),
            const ListTile(
                leading: Icon(Icons.badge), title: Text('NIM: ${AppConfig.nim}')),
            const ListTile(
                leading: Icon(Icons.class_), title: Text(AppConfig.studentClass)),
            const Divider(height: 32),
            Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'id', label: Text('ID')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {settings.locale.languageCode},
              onSelectionChanged: (s) =>
                  context.read<SettingsProvider>().setLocale(s.first),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<BookProvider>();
    final settings = context.watch<SettingsProvider>();

    Widget list;
    if (provider.loading) {
      list = const Center(child: CircularProgressIndicator());
    } else if (provider.books.isEmpty) {
      list = Center(child: Text(provider.error ?? l10n.noBooks));
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: provider.books.length,
        itemBuilder: (context, i) {
          final b = provider.books[i];
          return Card(
            child: ListTile(
              title: Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${b.author}\n${l10n.readingStatus}: '
                '${b.isRead ? l10n.read : l10n.notRead}',
              ),
              isThreeLine: true,
              onTap: () => Navigator.pushNamed(context, '/detail', arguments: b.id),
              trailing: IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete),
                onPressed: () => _delete(context, b),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppConfig.nim} - ${l10n.bookCatalog}'),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            icon: Icon(settings.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: settings.toggleTheme,
          ),
        ],
      ),
      drawer: _drawer(context, l10n),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${l10n.read}: ${provider.readCount}   |   '
              '${l10n.notRead}: ${provider.unreadCount}',
            ),
          ),
          Expanded(child: list),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: addButtonKey,
        tooltip: l10n.addBook,
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
