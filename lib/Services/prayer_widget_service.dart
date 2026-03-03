import 'package:home_widget/home_widget.dart';
import 'package:timer/Calculation/schedular.dart';

class PrayerWidgetService {
  static const _androidWidgetName = 'PrayerWidgetProvider';

  // Prayer order for finding current/next
  static const _prayerOrder = [
    'Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Sunset', 'Maghrib', 'Isha'
  ];

  static Future<void> fetchAndPush() async {
    try {
      final schedular = Schedular();
      // Use Karachi method (or MWL — your choice)
      final Map<String, DateTime> times = await schedular.prayerSchedulerKarachi();

      final now = DateTime.now();

      // ── Find current prayer and next prayer ──────────────────
      String currentPrayer = _prayerOrder.last; // default: Isha (overnight)
      DateTime? nextTime;
      String nextPrayer = _prayerOrder.first;

      for (int i = 0; i < _prayerOrder.length; i++) {
        final name = _prayerOrder[i];
        final time = times[name]!.toLocal();

        if (now.isBefore(time)) {
          // 'name' is the NEXT prayer; current is the one before it
          nextPrayer = name;
          nextTime = time;
          currentPrayer = i > 0 ? _prayerOrder[i - 1] : _prayerOrder.last;
          break;
        }
      }

      // Fallback: after Isha, next prayer is Fajr (tomorrow)
      nextTime ??= times[_prayerOrder.first]!.toLocal().add(const Duration(days: 1));

      // ── Format time left ─────────────────────────────────────
      final diff = nextTime.difference(now);
      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;
      final timeLeft = hours > 0
          ? '${hours}h ${minutes}m remaining'
          : '${minutes}m remaining';

      // ── Format next prayer string ─────────────────────────────
      final h = nextTime.hour;
      final m = nextTime.minute.toString().padLeft(2, '0');
      final period = h >= 12 ? 'PM' : 'AM';
      final h12 = h % 12 == 0 ? 12 : h % 12;
      final nextPrayerStr = '$nextPrayer  $h12:$m $period';

      // ── Push to Android widget via home_widget ────────────────
      await HomeWidget.saveWidgetData<String>('current_prayer', currentPrayer);
      await HomeWidget.saveWidgetData<String>('time_left', timeLeft);
      await HomeWidget.saveWidgetData<String>('next_prayer', nextPrayerStr);
      await HomeWidget.updateWidget(androidName: _androidWidgetName);

    } catch (e) {
      // Push error state so widget doesn't stay blank
      await HomeWidget.saveWidgetData<String>('current_prayer', 'Unavailable');
      await HomeWidget.saveWidgetData<String>('time_left', 'Open app to load');
      await HomeWidget.saveWidgetData<String>('next_prayer', '—');
      await HomeWidget.updateWidget(androidName: _androidWidgetName);
    }
  }
}
