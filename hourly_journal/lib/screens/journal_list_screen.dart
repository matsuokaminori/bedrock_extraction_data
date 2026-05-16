import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import '../widgets/entry_card.dart';

class JournalListScreen extends StatefulWidget {
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  final _storageService = StorageService();
  Map<String, List<JournalEntry>> _entriesByDate = {};

  @override
  void initState() {
    super.initState();
    _loadAllEntries();
  }

  void _loadAllEntries() {
    final all = _storageService.getAllEntries();
    final grouped = <String, List<JournalEntry>>{};
    for (final entry in all) {
      final key = DateFormat('yyyy-MM-dd').format(entry.dateTime);
      grouped.putIfAbsent(key, () => []).add(entry);
    }
    setState(() => _entriesByDate = grouped);
  }

  @override
  Widget build(BuildContext context) {
    final sortedKeys = _entriesByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('すべての記録'),
      ),
      body: sortedKeys.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '記録がありません',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                final dateKey = sortedKeys[index];
                final entries = _entriesByDate[dateKey]!;
                final date = DateTime.parse(dateKey);
                return _DateSection(
                  date: date,
                  entries: entries,
                  onDelete: (id) async {
                    await _storageService.deleteEntry(id);
                    _loadAllEntries();
                  },
                );
              },
            ),
    );
  }
}

class _DateSection extends StatelessWidget {
  final DateTime date;
  final List<JournalEntry> entries;
  final void Function(String id) onDelete;

  const _DateSection({
    required this.date,
    required this.entries,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = _isSameDay(date, DateTime.now());
    final dateLabel = isToday
        ? '今日  ${DateFormat('M月d日(E)', 'ja_JP').format(date)}'
        : DateFormat('yyyy年M月d日(E)', 'ja_JP').format(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Row(
            children: [
              Text(
                dateLabel,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isToday
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${entries.length}件',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                ),
              ),
            ],
          ),
        ),
        ...entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EntryCard(
              entry: entry,
              onDelete: () => onDelete(entry.id),
            ),
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
