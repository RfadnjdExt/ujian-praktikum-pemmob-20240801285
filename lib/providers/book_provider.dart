import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class BookProvider extends ChangeNotifier {
  BookProvider({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? StorageService();

  final ApiService _api;
  final StorageService _storage;

  List<Book> _books = [];
  bool _loading = false;
  String? _error;

  List<Book> get books => List.unmodifiable(_books);
  bool get loading => _loading;
  String? get error => _error;
  int get readCount => countRead(_books);
  int get unreadCount => countUnread(_books);

  Book? byId(int id) {
    for (final b in _books) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> init() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _books = await _storage.load();
      if (_books.isEmpty) {
        _books = await _api.fetchBooks();
        await _storage.save(_books);
      }
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> addBook({
    required String title,
    required String author,
    required double latitude,
    required double longitude,
  }) async {
    _loading = true;
    notifyListeners();
    final nextId =
        _books.isEmpty ? 1 : _books.map((b) => b.id).reduce(max) + 1;
    final book = Book(
      id: nextId,
      title: title,
      author: author,
      latitude: latitude,
      longitude: longitude,
    );
    try {
      await _api.postBook(book);
    } catch (_) {
    }
    _books = [..._books, book];
    await _storage.save(_books);
    _loading = false;
    notifyListeners();
  }

  Future<void> toggleRead(int id) async {
    _books = _books.map((b) => b.id == id ? b.toggleRead() : b).toList();
    await _storage.save(_books);
    notifyListeners();
  }

  Future<void> deleteBook(int id) async {
    _books = _books.where((b) => b.id != id).toList();
    notifyListeners();
    await _storage.save(_books);
    try {
      await _api.deleteBook(id);
    } catch (_) {}
  }
}
