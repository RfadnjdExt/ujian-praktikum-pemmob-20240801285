import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/book_provider.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = ModalRoute.of(context)!.settings.arguments as int;
    final book = context.watch<BookProvider>().byId(id);

    if (book == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.bookDetail)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookDetail)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _row(l10n.author, book.author),
          _row(l10n.readingStatus, book.isRead ? l10n.read : l10n.notRead),
          _row(l10n.location,
              '${book.latitude.toStringAsFixed(5)}, ${book.longitude.toStringAsFixed(5)}'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.read<BookProvider>().toggleRead(book.id),
            icon: Icon(book.isRead ? Icons.undo : Icons.check),
            label: Text(book.isRead ? l10n.markAsUnread : l10n.markAsRead),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 130,
                child: Text(label,
                    style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
