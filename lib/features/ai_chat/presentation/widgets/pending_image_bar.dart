import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decoded_image_cache.dart';

class PendingImageBar extends StatelessWidget {
  const PendingImageBar({
    super.key,
    required this.imageBase64,
    required this.onRemove,
  });

  final String imageBase64;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      color: AppColors.surfaceElevated,
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: switch (DecodedImageCache.getOrDecode(imageBase64)) {
                  final imgProvider? => Image(
                    image: imgProvider,
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 54,
                      height: 54,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                  null => const SizedBox(
                    width: 54,
                    height: 54,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                },
              ),
              Positioned(
                top: -6,
                right: -6,
                child: InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Photo attached — add a question or tap Send to identify movies.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
