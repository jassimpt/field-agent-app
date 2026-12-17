import 'package:flutter/material.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../models/visit.dart';

class OutcomePicker extends StatelessWidget {
  const OutcomePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.showError,
  });

  final VisitOutcome? value;
  final ValueChanged<VisitOutcome?> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return RadioGroup<VisitOutcome>(
      groupValue: value,
      onChanged: onChanged,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: showError ? error : AppTheme.border),
            ),
            child: Column(
              children: [
                for (final item in VisitOutcome.values) ...[
                  if (item != VisitOutcome.values.first)
                    const Divider(height: 1, color: AppTheme.border),
                  RadioListTile<VisitOutcome>(
                    value: item,
                    title: Text(item.label),
                    selected: value == item,
                    selectedTileColor: AppTheme.mint,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                ],
              ],
            ),
          ),
          if (showError)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Text(
                AppText.missingOutcome,
                style: TextStyle(color: error, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
