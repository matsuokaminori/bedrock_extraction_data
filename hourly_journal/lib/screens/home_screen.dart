import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../services/widget_service.dart';
import '../widgets/entry_card.dart';
import 'journal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storageService = StorageService();
  final _voiceService = VoiceService();
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  List<JournalEntry> _todayEntries = [];
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _loadTodayEntries();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadTodayEntries() {
    setState(() {
      _todayEntries = _storageService.getEntriesForDate(DateTime.now());
    });
  }

  Future<void> _addEntry(String content) async {
    if (content.trim().isEmpty) return;
    final entry = await _storageService.addEntry(content.trim());
    _textController.clear();
    _focusNode.unfocus();
    _loadTodayEntries();
    await WidgetService.updateWidget(
      latestEntry: entry.content,
      entryTime: entry.dateTime,
    );
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    final available = await _voiceService.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('音声入力を利用できません')),
        );
      }
      return;
    }

    await _voiceService.startListening((text) {
      if (mounted) {
        setState(() {
          _textController.text = text;
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: text.length),
          );
          _isListening = false;
        });
      }
    });
    setState(() => _isListening = true);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyy年M月d日(E)', 'ja_JP').format(now);
    final hourHint = '${DateFormat('H時').format(now)}のひとこと';

    return Scaffold(
      appBar: AppBar(
        title: Text(dateStr),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'すべての記録',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const JournalListScreen(),
              ),
            ).then((_) => _loadTodayEntries()),
          ),
        ],
      ),
      body: Column(
        children: [
          _InputArea(
            controller: _textController,
            focusNode: _focusNode,
            hintText: hourHint,
            isListening: _isListening,
            onSubmit: _addEntry,
            onVoiceTap: _toggleVoiceInput,
          ),
          Expanded(
            child: _todayEntries.isEmpty
                ? _EmptyState(hourHint: hourHint)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _todayEntries.length,
                    itemBuilder: (context, index) {
                      final entry = _todayEntries[index];
                      return EntryCard(
                        entry: entry,
                        onDelete: () async {
                          await _storageService.deleteEntry(entry.id);
                          _loadTodayEntries();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _InputArea extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final bool isListening;
  final void Function(String) onSubmit;
  final VoidCallback onVoiceTap;

  const _InputArea({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.isListening,
    required this.onSubmit,
    required this.onVoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: hintText,
                filled: true,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    color: isListening
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                  tooltip: isListening ? '録音停止' : '音声入力',
                  onPressed: onVoiceTap,
                ),
              ),
              onSubmitted: onSubmit,
              textInputAction: TextInputAction.done,
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => onSubmit(controller.text),
            child: const Text('記録'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String hourHint;

  const _EmptyState({required this.hourHint});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.edit_note,
            size: 64,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            '今日の記録はまだありません',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            hourHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
          ),
        ],
      ),
    );
  }
}
