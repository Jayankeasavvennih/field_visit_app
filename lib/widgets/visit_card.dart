import 'package:flutter/material.dart';

import '../models/visit.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit});
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (visit.syncStatus) {
      SyncStatus.pending => ('Pending', Icons.schedule, Colors.orange.shade800),
      SyncStatus.synced => ('Synced', Icons.check_circle, Colors.green.shade700),
      SyncStatus.failed => ('Failed', Icons.error_outline, Colors.red.shade700),
    };
    final time = TimeOfDay.fromDateTime(visit.createdAt).format(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(visit.shopName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 8),
          Text(visit.outcome, style: Theme.of(context).textTheme.bodyMedium),
          if (visit.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(visit.note, style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 10),
          Text(time, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
