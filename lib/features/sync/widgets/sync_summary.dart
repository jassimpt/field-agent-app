import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../controllers/sync_controller.dart';

class SyncSummary extends StatelessWidget {
  const SyncSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();
    if (controller.remaining == 0) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(child: Text(AppText.remaining(controller.remaining))),
        TextButton.icon(
          onPressed: controller.running ? null : controller.retry,
          icon: const Icon(Icons.sync, size: 18),
          label: Text(controller.running ? AppText.syncing : AppText.retry),
        ),
      ],
    );
  }
}
