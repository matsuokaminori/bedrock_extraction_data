import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

class WidgetService {
  static const String _appGroupId = 'group.com.example.hourlyJournal';

  static Future<void> init() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> updateWidget({
    required String latestEntry,
    required DateTime entryTime,
  }) async {
    final timeStr = DateFormat('H:00').format(entryTime);
    await HomeWidget.saveWidgetData<String>('latest_entry', latestEntry);
    await HomeWidget.saveWidgetData<String>('update_time', timeStr);
    await HomeWidget.updateWidget(
      androidName: 'HourlyJournalWidgetProvider',
      iOSName: 'HourlyJournalWidget',
    );
  }
}
