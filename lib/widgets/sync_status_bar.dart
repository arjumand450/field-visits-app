import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sync_service.dart';

class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncService>();

    String text;
    Color color;
    if (sync.isSyncing) {
      text = 'Syncing...';
      color = Colors.blue;
    } else if (!sync.isOnline) {
      text = 'Offline - ${sync.pendingCount} waiting to sync';
      color = Colors.grey.shade700;
    } else if (sync.pendingCount > 0) {
      text = 'Online - ${sync.pendingCount} waiting to sync';
      color = Colors.orange;
    } else {
      text = 'All synced';
      color = Colors.green;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: color,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}