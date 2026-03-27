import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/models/search_history.dart';
import 'package:intl/intl.dart';

class HistoryTile extends StatelessWidget {
  final SearchHistory search;
  final VoidCallback? onTap;

  const HistoryTile({super.key, required this.search, this.onTap});

  @override
  Widget build(BuildContext context) {
    final timeAgo = _formatTimeAgo(search.timestamp);
    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.history, color: AppColors.onSurfaceMid),
      title: Text(
        '${search.from} \u2192 ${search.to}',
        style: const TextStyle(color: AppColors.onSurface, fontSize: 14),
      ),
      trailing: Text(
        timeAgo,
        style: const TextStyle(color: AppColors.onSurfaceMid, fontSize: 12),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('MMM d').format(dateTime);
  }
}
