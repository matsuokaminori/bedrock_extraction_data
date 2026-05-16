import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/journal_entry.dart';

class StorageService {
  static const String _boxName = 'journal_entries';

  Box get _box => Hive.box(_boxName);

  Future<JournalEntry> addEntry(String content) async {
    final now = DateTime.now();
    final hourDateTime = DateTime(now.year, now.month, now.day, now.hour);
    final entry = JournalEntry(
      id: const Uuid().v4(),
      content: content,
      dateTime: hourDateTime,
      createdAt: now,
    );
    await _box.put(entry.id, jsonEncode(entry.toJson()));
    return entry;
  }

  Future<void> updateEntry(JournalEntry entry) async {
    await _box.put(entry.id, jsonEncode(entry.toJson()));
  }

  Future<void> deleteEntry(String id) async {
    await _box.delete(id);
  }

  List<JournalEntry> getAllEntries() {
    return _box.values
        .map((v) => JournalEntry.fromJsonString(v as String))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  List<JournalEntry> getEntriesForDate(DateTime date) {
    return getAllEntries()
        .where(
          (e) =>
              e.dateTime.year == date.year &&
              e.dateTime.month == date.month &&
              e.dateTime.day == date.day,
        )
        .toList();
  }
}
