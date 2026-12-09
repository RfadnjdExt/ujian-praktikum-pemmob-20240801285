import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/book_provider.dart';
import '../services/location_service.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  double? _lat;
  double? _lng;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    final r = await LocationService.getCurrent();
    if (!mounted) return;
    setState(() {
      _lat = r.latitude;
      _lng = r.longitude;
      _locating = false;
    });
    messenger.showSnackBar(SnackBar(
      content: Text(r.isFallback ? l10n.locationFallback : l10n.locationSuccess),
    ));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_lat == null) await _getLocation();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    await context.read<BookProvider>().addBook(
          title: _titleCtrl.text.trim(),
          author: _authorCtrl.text.trim(),
          latitude: _lat ?? 0.0,
          longitude: _lng ?? 0.0,
        );
    messenger.showSnackBar(SnackBar(content: Text(l10n.bookAdded)));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addBook)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.title,
                  hintText: l10n.enterBookTitle,
                  border: const OutlineInputBorder(),
                ),
                validator: required,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorCtrl,
                decoration: InputDecoration(
                  labelText: l10n.author,
                  hintText: l10n.enterAuthorName,
                  border: const OutlineInputBorder(),
                ),
                validator: required,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _locating ? null : _getLocation,
                icon: _locating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: Text(l10n.getLocation),
              ),
              if (_lat != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${l10n.location}: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
