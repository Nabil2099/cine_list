import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../data/repositories/community_repository.dart';

class ReplyCountLabel extends StatefulWidget {
  const ReplyCountLabel({
    super.key,
    required this.reviewId,
    required this.style,
    this.compact = false,
  });
  final String reviewId;
  final TextStyle style;
  final bool compact;
  @override
  State<ReplyCountLabel> createState() => _ReplyCountLabelState();
}

class _ReplyCountLabelState extends State<ReplyCountLabel> {
  late Stream<int> counts = sl<CommunityRepository>().watchReplyCount(
    widget.reviewId,
  );
  @override
  void didUpdateWidget(ReplyCountLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reviewId != widget.reviewId) {
      counts = sl<CommunityRepository>().watchReplyCount(widget.reviewId);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
    key: ValueKey(widget.reviewId),
    stream: counts,
    builder: (context, snapshot) {
      final count = snapshot.data;
      final text = widget.compact
          ? (count?.toString() ?? '–')
          : (count == null || count == 0 ? 'Reply' : 'Replies ($count)');
      return Text(text, style: widget.style);
    },
  );
}
