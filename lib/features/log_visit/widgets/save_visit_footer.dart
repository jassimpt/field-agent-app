import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/log_visit_controller.dart';

class SaveVisitFooter extends StatelessWidget {
  const SaveVisitFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LogVisitController>();
    final latest = controller.latest;
    return Column(
      children: [
        FilledButton.icon(
          onPressed: controller.saving ? null : controller.save,
          icon: const Icon(Icons.check_rounded),
          label: Text(controller.saving ? AppText.saving : AppText.save),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            controller.failed
                ? AppText.saveFailed
                : latest == null
                ? AppText.offline
                : AppText.lastSaved(latest.shop),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: controller.failed
                  ? Theme.of(context).colorScheme.error
                  : AppTheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
