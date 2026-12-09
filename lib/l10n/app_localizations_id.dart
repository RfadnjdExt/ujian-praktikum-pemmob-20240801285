// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get bookCatalog => 'Katalog Buku';

  @override
  String get addBook => 'Tambah Buku';

  @override
  String get delete => 'Hapus';

  @override
  String get title => 'Judul';

  @override
  String get author => 'Penulis';

  @override
  String get readingStatus => 'Status Baca';

  @override
  String get notRead => 'Belum Dibaca';

  @override
  String get read => 'Sudah Dibaca';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterBookTitle => 'Masukkan judul buku';

  @override
  String get enterAuthorName => 'Masukkan nama penulis';

  @override
  String get enterApp => 'Masuk Aplikasi';

  @override
  String get save => 'Simpan';

  @override
  String get getLocation => 'Ambil Lokasi Saat Ini';

  @override
  String get fieldRequired => 'Kolom ini tidak boleh kosong';

  @override
  String get summary => 'Ringkasan & Pengaturan';

  @override
  String get language => 'Bahasa';

  @override
  String get profile => 'Profil Mahasiswa';

  @override
  String get bookAdded => 'Buku ditambahkan';

  @override
  String get bookDeleted => 'Buku dihapus';

  @override
  String get locationFallback =>
      'Lokasi tidak tersedia, memakai koordinat kampus (fallback)';

  @override
  String get locationSuccess => 'Lokasi berhasil diambil';

  @override
  String get markAsRead => 'Tandai Sudah Dibaca';

  @override
  String get markAsUnread => 'Tandai Belum Dibaca';

  @override
  String get noBooks => 'Belum ada buku';

  @override
  String get bookDetail => 'Detail Buku';

  @override
  String get totalBooks => 'Total Buku';

  @override
  String get statistics => 'Statistik';

  @override
  String get retry => 'Coba Lagi';
}
