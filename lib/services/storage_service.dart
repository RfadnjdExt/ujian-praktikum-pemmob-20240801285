import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';

class StorageService {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/books.json');
  }

  Future<List<Book>> load() async {
    final f = await _file();
    if (!await f.exists()) return [];
    final text = await f.readAsString();
    if (text.trim().isEmpty) return [];
    final list = jsonDecode(text) as List;
    return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> save(List<Book> books) async {
    final f = await _file();
    await f.writeAsString(jsonEncode(books.map((b) => b.toJson()).toList()));
  }
}
