import 'package:flutter/material.dart';

import '../constants/app_text.dart';
import '../theme/app_theme.dart';

class ShopPhoto extends StatelessWidget {
  const ShopPhoto({super.key, required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: AppTheme.mint,
        child: Image(
          image: image,
          width: double.infinity,
          height: 180,
          fit: BoxFit.contain,
          semanticLabel: AppText.photo,
          errorBuilder: _UnavailablePhoto.new,
        ),
      ),
    );
  }
}

class _UnavailablePhoto extends StatelessWidget {
  const _UnavailablePhoto(
    BuildContext context,
    Object error,
    StackTrace? stack,
  );

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(12),
      child: Text(AppText.unavailable),
    );
  }
}
