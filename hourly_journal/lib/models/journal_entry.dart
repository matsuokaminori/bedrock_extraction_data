import 'dart:convert';

class JournalEntry {
  final String id;
  final String content;
  final DateTime dateTime;
  final DateTime createdAt;

  const JournalEntry({
    required this.id,
    required this.content,
    required this.dateTime,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'dateTime': dateTime.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        content: json['content'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  factory JournalEntry.fromJsonString(String jsonStr) =>
      JournalEntry.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
}
