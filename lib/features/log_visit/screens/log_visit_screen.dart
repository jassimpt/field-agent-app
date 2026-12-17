import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/field_section.dart';
import '../controllers/log_visit_controller.dart';
import '../widgets/outcome_picker.dart';
import '../widgets/save_visit_footer.dart';

class LogVisitScreen extends StatelessWidget {
  const LogVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LogVisitController>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              children: [
                const Row(
                  children: [
                    Icon(Icons.storefront_outlined, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Text(
                      AppText.title,
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  AppText.logVisit,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 24),
                FieldSection(
                  title: AppText.shop,
                  child: TextField(
                    controller: controller.shop,
                    enabled: !controller.saving,
                    onChanged: controller.shopChanged,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: AppText.shopHint,
                      errorText: controller.missingShop
                          ? AppText.missingShop
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FieldSection(
                  title: AppText.outcome,
                  child: IgnorePointer(
                    ignoring: controller.saving,
                    child: OutcomePicker(
                      value: controller.outcome,
                      onChanged: controller.selectOutcome,
                      showError: controller.missingOutcome,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FieldSection(
                  title: AppText.note,
                  child: TextField(
                    controller: controller.note,
                    enabled: !controller.saving,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: AppText.noteHint,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const SaveVisitFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
