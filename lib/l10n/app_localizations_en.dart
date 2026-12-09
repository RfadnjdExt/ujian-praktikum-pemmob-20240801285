// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get bookCatalog => 'Book Catalog';

  @override
  String get addBook => 'Add Book';

  @override
  String get delete => 'Delete';

  @override
  String get title => 'Title';

  @override
  String get author => 'Author';

  @override
  String get readingStatus => 'Reading Status';

  @override
  String get notRead => 'Not Read';

  @override
  String get read => 'Read';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterBookTitle => 'Enter book title';

  @override
  String get enterAuthorName => 'Enter author name';

  @override
  String get enterApp => 'Enter App';

  @override
  String get save => 'Save';

  @override
  String get getLocation => 'Get Current Location';

  @override
  String get fieldRequired => 'This field cannot be empty';

  @override
  String get summary => 'Summary & Settings';

  @override
  String get language => 'Language';

  @override
  String get profile => 'Student Profile';

  @override
  String get bookAdded => 'Book added';

  @override
  String get bookDeleted => 'Book deleted';

  @override
  String get locationFallback =>
      'Location unavailable, using campus fallback coordinates';

  @override
  String get locationSuccess => 'Location captured';

  @override
  String get markAsRead => 'Mark as Read';

  @override
  String get markAsUnread => 'Mark as Unread';

  @override
  String get noBooks => 'No books yet';

  @override
  String get bookDetail => 'Book Detail';

  @override
  String get totalBooks => 'Total Books';

  @override
  String get statistics => 'Statistics';

  @override
  String get retry => 'Retry';
}
