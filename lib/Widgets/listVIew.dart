import 'package:flutter/material.dart';

class PrayerTimeList extends StatelessWidget {
  final Map<String, dynamic> prayerTimes;

  const PrayerTimeList(this.prayerTimes, {super.key});

  @override
  Widget build(BuildContext context) {
    final entries = prayerTimes.entries.toList();

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return ListTile(
          key: ValueKey(entries[index].key), // important
          title: Text(entries[index].key),
          subtitle: Text(entries[index].value.toString()),
        );
      },
    );
  }
}
