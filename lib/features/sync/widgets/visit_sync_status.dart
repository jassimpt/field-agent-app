import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/sync_controller.dart';
import '../states/sync_status.dart';

class VisitSyncStatus extends StatelessWidget {
  const VisitSyncStatus({super.key, required this.visitKey});

  final int visitKey;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<SyncController>().statusFor(visitKey);
    final (icon, label) = switch (status) {
      SyncStatus.synced => (Icons.cloud_done_outlined, AppText.synced),
      SyncStatus.syncing => (Icons.sync, AppText.syncing),
      SyncStatus.pending => (Icons.schedule, AppText.pending),
      SyncStatus.retrying => (Icons.cloud_off_outlined, AppText.retrying),
    };
    final color = status == SyncStatus.retrying
        ? AppTheme.warning
        : AppTheme.primary;
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: TextStyle(fontSize: 13, color: color)),
        ),
      ],
    );
  }
}
