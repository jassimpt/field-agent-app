import 'package:flutter/material.dart';

import '../constants/app_text.dart';
import '../theme/app_theme.dart';

class VisitHeader extends StatelessWidget {
  const VisitHeader({super.key, required this.title, this.showBack = false});

  final String title;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (showBack)
              const BackButton()
            else
              const Icon(Icons.storefront_outlined, color: AppTheme.primary),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                AppText.title,
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }
}
