import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';

class ImageSourceSheet extends StatelessWidget {
  const ImageSourceSheet({super.key});
  @override
  Widget build(BuildContext sheetContext) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(
            Icons.camera_alt_rounded,
            color: AppColors.pacificBlue,
          ),
          title: const Text(
            'Take Photo of Poster / Shelf',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(
            Icons.photo_library_rounded,
            color: AppColors.khakiBeige,
          ),
          title: const Text(
            'Choose from Gallery',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
