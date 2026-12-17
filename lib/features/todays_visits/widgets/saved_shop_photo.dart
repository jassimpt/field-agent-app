import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/shop_photo.dart';
import '../../log_visit/services/shop_photo_service.dart';

class SavedShopPhoto extends StatelessWidget {
  const SavedShopPhoto({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final file = context.read<ShopPhotoService>().file(name);
    return ShopPhoto(
      image: ResizeImage(FileImage(file), height: 540, allowUpscaling: false),
    );
  }
}
