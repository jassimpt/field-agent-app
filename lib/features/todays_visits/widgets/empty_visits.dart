import 'package:flutter/material.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/theme/app_theme.dart';

class EmptyVisits extends StatelessWidget {
  const EmptyVisits({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.mint,
              child: Icon(
                Icons.storefront_outlined,
                size: 38,
                color: AppTheme.primary,
              ),
            ),
            SizedBox(height: 18),
            Text(
              AppText.emptyTitle,
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(AppText.emptyHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
