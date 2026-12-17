import 'package:flutter/material.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../log_visit/models/visit.dart';
import 'saved_shop_photo.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  visit.shop,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(TimeOfDay.fromDateTime(visit.visitedAt).format(context)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            visit.outcome.label,
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (visit.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(visit.note),
          ],
          if (visit.photoName case final name?) ...[
            const SizedBox(height: 12),
            SavedShopPhoto(name: name),
          ],
          const SizedBox(height: 14),
          const Row(
            children: [
              Icon(
                Icons.phone_iphone_rounded,
                size: 15,
                color: AppTheme.primary,
              ),
              SizedBox(width: 5),
              Flexible(
                child: Text(AppText.localOnly, style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
