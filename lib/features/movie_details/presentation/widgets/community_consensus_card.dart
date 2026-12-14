import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../ai_chat/data/repositories/ai_chat_repository.dart';
import '../../../community/data/models/movie_review_model.dart';

class CommunityConsensusCard extends StatefulWidget {
  const CommunityConsensusCard({
    super.key,
    required this.movieTitle,
    required this.reviews,
  });

  final String movieTitle;
  final List<MovieReviewModel> reviews;

  @override
  State<CommunityConsensusCard> createState() => _CommunityConsensusCardState();
}

class _CommunityConsensusCardState extends State<CommunityConsensusCard> {
  String? _summary;
  String? _error;
  bool _isLoading = false;

  Future<void> _generate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await sl<AiChatRepository>().summarizeCommunityReviews(
        movieTitle: widget.movieTitle,
        reviews: widget.reviews,
      );
      if (!mounted) return;
      setState(() {
        _summary = result;
        _isLoading = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not generate AI consensus right now.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_summary == null && !_isLoading && _error == null) {
      return OutlinedButton.icon(
        onPressed: _generate,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.pacificBlue,
          side: BorderSide(color: AppColors.pacificBlue.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.auto_awesome_rounded, size: 17),
        label: const Text('AI Community Consensus (Spoiler-Free)'),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pacificBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.pacificBlue.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.pacificBlue,
                size: 16,
              ),
              const SizedBox(width: 6),
              const Text(
                'AI Community Consensus',
                style: TextStyle(
                  color: AppColors.pacificBlue,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (!_isLoading)
                InkWell(
                  onTap: _generate,
                  child: const Icon(
                    Icons.refresh_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text(
                  'Summarizing community reviews...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            )
          else if (_error != null)
            Text(
              _error!,
              style: const TextStyle(color: AppColors.error, fontSize: 12.5),
            )
          else
            Text(
              _summary!,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
        ],
      ),
    );
  }
}
