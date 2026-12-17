import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_text.dart';
import '../../../core/widgets/field_section.dart';
import '../../../core/widgets/shop_photo.dart';
import '../controllers/log_visit_controller.dart';

class ShopPhotoField extends StatelessWidget {
  const ShopPhotoField({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LogVisitController>();
    final photo = controller.photo;
    final error = controller.photoError;
    return FieldSection(
      title: AppText.photo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (photo != null) ...[
            ShopPhoto(image: MemoryImage(photo)),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text(AppText.camera),
                onPressed: controller.busy ? null : controller.takePhoto,
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.image_outlined),
                label: const Text(AppText.gallery),
                onPressed: controller.busy ? null : controller.choosePhoto,
              ),
              if (photo != null)
                IconButton(
                  tooltip: AppText.remove,
                  onPressed: controller.busy ? null : controller.removePhoto,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          if (controller.picking) const LinearProgressIndicator(),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
