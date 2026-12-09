import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/book.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const String _base = 'https://jsonplaceholder.typicode.com';

  Future<List<Book>> fetchBooks() async {
    final res = await _client.get(Uri.parse('$_base/posts?_limit=5'));
    if (res.statusCode != 200) {
      throw Exception('GET gagal (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List;
    return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> postBook(Book book) async {
    final payload = {
      'title': book.title,
      'author': book.author,
      'latitude': book.latitude,
      'longitude': book.longitude,
      'body': 'Catatan: data uji milik NIM ${AppConfig.nim}',
      'userId': 1,
    };
    final res = await _client.post(
      Uri.parse('$_base/posts'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 201) {
      throw Exception('POST gagal (${res.statusCode})');
    }
  }

  Future<void> deleteBook(int id) async {
    final res = await _client.delete(Uri.parse('$_base/posts/$id'));
    if (res.statusCode != 200) {
      throw Exception('DELETE gagal (${res.statusCode})');
    }
  }
}
