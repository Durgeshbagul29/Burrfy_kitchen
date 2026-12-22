import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/pause_history_entry.dart';

class SubscriptionPauseHistoryCard extends StatelessWidget {
  const SubscriptionPauseHistoryCard({super.key, required this.pauseHistory});

  final List<PauseHistoryEntry> pauseHistory;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Pause History',
      icon: Icons.pause_circle_outline_rounded,
      child: Column(
        children: [
          for (final p in pauseHistory)
            InfoRow(
              label: p.startDate != null && p.endDate != null
                  ? '${DateFormatter.shortDate(p.startDate!)} – ${DateFormatter.date(p.endDate!)}'
                  : p.startDate != null
                      ? DateFormatter.date(p.startDate!)
                      : 'Pause',
              value: _detail(p),
            ),
        ],
      ),
    );
  }

  String _detail(PauseHistoryEntry p) {
    final text = [
      if (p.days != null) '${p.days} day${p.days == 1 ? '' : 's'}',
      if (p.reason != null && p.reason!.isNotEmpty) p.reason!,
      if (p.status != null && p.status!.isNotEmpty) p.status!,
    ].join(' · ');
    return text.trim().isEmpty ? 'Paused' : text;
  }
}
