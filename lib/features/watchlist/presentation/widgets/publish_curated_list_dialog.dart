import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PublishCuratedListDialog extends StatefulWidget {
  const PublishCuratedListDialog({
    super.key,
    required this.collectionName,
    required this.movieCount,
  });

  final String collectionName;
  final int movieCount;

  @override
  State<PublishCuratedListDialog> createState() =>
      _PublishCuratedListDialogState();
}

class _PublishCuratedListDialogState extends State<PublishCuratedListDialog> {
  final _descController = TextEditingController();

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Share "${widget.collectionName}"',
        style: const TextStyle(color: AppColors.khakiBeige),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Publish this ${widget.movieCount}-movie collection to the Community Lists tab.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            maxLines: 2,
            maxLength: 140,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Optional short description...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.pacificBlue,
            foregroundColor: AppColors.black,
          ),
          onPressed: () =>
              Navigator.of(context).pop(_descController.text.trim()),
          child: const Text('Publish'),
        ),
      ],
    );
  }
}
