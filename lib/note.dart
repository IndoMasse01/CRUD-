class Note {
  String id;
  String title;
  String content;
  String category;
  DateTime date;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.date,
  });

  // Mengubah objek Note menjadi Map (untuk disimpan sebagai JSON)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  // Mengubah Map kembali menjadi objek Note
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      category: map['category'],
      date: DateTime.parse(map['date']),
    );
  }
}