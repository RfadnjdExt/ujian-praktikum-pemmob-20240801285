class Book {
  final int id;
  final String title;
  final String author;
  final bool isRead;
  final double latitude;
  final double longitude;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.isRead = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['id'] as int,
        title: (json['title'] as String?) ?? '',
        author:
            (json['author'] as String?) ?? 'Penulis Demo ${json['userId'] ?? 0}',
        isRead: (json['isRead'] as bool?) ?? false,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'isRead': isRead,
        'latitude': latitude,
        'longitude': longitude,
      };

  Book copyWith({bool? isRead}) => Book(
        id: id,
        title: title,
        author: author,
        isRead: isRead ?? this.isRead,
        latitude: latitude,
        longitude: longitude,
      );

  Book toggleRead() => copyWith(isRead: !isRead);
}

int countRead(List<Book> books) => books.where((b) => b.isRead).length;
int countUnread(List<Book> books) => books.length - countRead(books);
