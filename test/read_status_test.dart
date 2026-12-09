import 'package:flutter_test/flutter_test.dart';
import 'package:ujian_praktikum/models/book.dart';

void main() {
  group('Logika status baca', () {
    test('toggleRead mengubah false -> true', () {
      const b = Book(id: 1, title: 'A', author: 'X');
      expect(b.isRead, false);
      expect(b.toggleRead().isRead, true);
      expect(b.toggleRead().toggleRead().isRead, false);
    });

    test('hitung jumlah buku sudah dibaca', () {
      final books = [
        const Book(id: 1, title: 'A', author: 'X'),
        const Book(id: 2, title: 'B', author: 'X', isRead: true),
        const Book(id: 3, title: 'C', author: 'X'),
      ];
      expect(countRead(books), 1);
      expect(countUnread(books), 2);

      final updated = [books[0].toggleRead(), books[1], books[2]];
      expect(countRead(updated), 2);
      expect(countUnread(updated), 1);
    });
  });
}
