import 'package:flutter_test/flutter_test.dart';
import 'package:ujian_praktikum/models/book.dart';

void main() {
  group('Book.fromJson', () {
    test('data API posts memakai nilai default', () {
      final b = Book.fromJson({
        'userId': 3,
        'id': 1,
        'title': 'Judul API',
        'body': 'isi',
      });
      expect(b.id, 1);
      expect(b.title, 'Judul API');
      expect(b.author, 'Penulis Demo 3');
      expect(b.isRead, false);
      expect(b.latitude, 0.0);
      expect(b.longitude, 0.0);
    });

    test('toJson -> fromJson round trip (books.json)', () {
      const original = Book(
        id: 7,
        title: 'Laskar Pelangi',
        author: 'Andrea Hirata',
        isRead: true,
        latitude: -6.1754,
        longitude: 106.8272,
      );
      final copy = Book.fromJson(original.toJson());
      expect(copy.id, 7);
      expect(copy.author, 'Andrea Hirata');
      expect(copy.isRead, true);
      expect(copy.latitude, -6.1754);
      expect(copy.longitude, 106.8272);
    });
  });
}
