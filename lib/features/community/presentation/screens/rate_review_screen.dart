import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../shared/models/movie_summary.dart';
import '../unified_review_result.dart';
import '../widgets/review_movie_header.dart';
import '../widgets/review_rating_picker.dart';
import '../widgets/toggle_card.dart';

export '../unified_review_result.dart';

/// Dedicated full-screen composer unifying personal rating/notes and public
/// community reviews, with keyboard-safe layout and high-contrast toggles.
class RateReviewScreen extends StatefulWidget {
  const RateReviewScreen({
    super.key,
    required this.movie,
    this.saveDraft,
    this.initialRating,
    this.initialText,
    this.initialPublishToCommunity = false,
    this.initialHasSpoilers = false,
    this.isEditingExistingCommunityReview = false,
  });

  final MovieSummary movie;
  final Future<bool> Function(UnifiedReviewResult)? saveDraft;
  final int? initialRating;
  final String? initialText;
  final bool initialPublishToCommunity;
  final bool initialHasSpoilers;
  final bool isEditingExistingCommunityReview;

  static Future<UnifiedReviewResult?> open(
    BuildContext context, {
    required MovieSummary movie,
    Future<bool> Function(UnifiedReviewResult)? saveDraft,
    int? initialRating,
    String? initialText,
    bool initialPublishToCommunity = false,
    bool initialHasSpoilers = false,
    bool isEditingExistingCommunityReview = false,
  }) {
    return Navigator.of(context).push<UnifiedReviewResult>(
      MaterialPageRoute<UnifiedReviewResult>(
        fullscreenDialog: true,
        builder: (_) => RateReviewScreen(
          movie: movie,
          saveDraft: saveDraft,
          initialRating: initialRating,
          initialText: initialText,
          initialPublishToCommunity: initialPublishToCommunity,
          initialHasSpoilers: initialHasSpoilers,
          isEditingExistingCommunityReview: isEditingExistingCommunityReview,
        ),
      ),
    );
  }

  @override
  State<RateReviewScreen> createState() => _RateReviewScreenState();
}

class _RateReviewScreenState extends State<RateReviewScreen> {
  late int? _rating;
  late bool _publishToCommunity;
  late bool _hasSpoilers;
  late final TextEditingController _textController;
  String? _validationError;

  static const _ratingLabels = <int, String>{
    1: '1/5 · Not for me',
    2: '2/5 · Meh',
    3: '3/5 · Solid',
    4: '4/5 · Great',
    5: '5/5 · Masterpiece',
  };

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating?.clamp(1, 5);
    _publishToCommunity = widget.initialPublishToCommunity;
    _hasSpoilers = widget.initialHasSpoilers;
    _textController = TextEditingController(text: widget.initialText ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool _saving = false;
  Future<void> _submit() async {
    if (_saving) return;
    final text = _textController.text.trim();
    if (_publishToCommunity) {
      if (_rating == null) {
        setState(() {
          _validationError =
              'Select a 1–5 star rating to post your review to Community.';
        });
        return;
      }
      if (text.length < 5) {
        setState(() {
          _validationError =
              'Write at least 5 characters to share a review with Community.';
        });
        return;
      }
    }

    final result = UnifiedReviewResult(
      rating: _rating,
      reviewText: text,
      publishToCommunity: _publishToCommunity,
      hasSpoilers: _publishToCommunity && _hasSpoilers,
    );
    final save = widget.saveDraft;
    if (save != null) {
      setState(() {
        _saving = true;
        _validationError = null;
      });
      final saved = await save(result);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (!saved) {
        setState(() {
          _saving = false;
          _validationError = 'Could not save to your watchlist. Your draft is still here. Please try again.';
        });
        return;
      }
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final ratingLabel = _rating != null
        ? _ratingLabels[_rating!]!
        : 'Tap a star to rate';

    return Scaffold(
      backgroundColor: AppColors.black,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceBase,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Close',
        ),
        title: Text(
          widget.isEditingExistingCommunityReview
              ? 'Edit Review'
              : 'Rate & Review',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.pacificBlue,
                foregroundColor: AppColors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                _publishToCommunity ? 'Post' : 'Save',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReviewMovieHeader(movie: widget.movie),
                    const SizedBox(height: 18),

                    ReviewRatingPicker(
                      rating: _rating,
                      ratingLabel: ratingLabel,
                      onChanged: (value) => setState(() {
                        _rating = (_rating == value && !_publishToCommunity)
                            ? null
                            : value;
                        _validationError = null;
                      }),
                    ),
                    const SizedBox(height: 18),

                    // Review / Personal Note Field
                    const Text(
                      'Review / Personal Note',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      minLines: 5,
                      maxLines: 10,
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText: _publishToCommunity
                            ? 'Share your thoughts with the CineList community...'
                            : 'Add a quick note for your watchlist (optional)...',
                        alignLabelWithHint: true,
                        counterStyle: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Post to Community Toggle Card
                    ToggleCard(
                      value: _publishToCommunity,
                      onChanged: (val) {
                        setState(() {
                          _publishToCommunity = val;
                          _validationError = null;
                        });
                      },
                      title: 'Post to Community',
                      subtitle: _publishToCommunity
                          ? 'Anyone can read your review'
                          : 'Saved privately to your Watchlist only',
                      icon: _publishToCommunity
                          ? Icons.public_rounded
                          : Icons.lock_outline_rounded,
                      activeColor: AppColors.pacificBlue,
                      activeBadge: 'PUBLIC',
                      inactiveBadge: 'PRIVATE',
                    ),

                    // Spoilers Toggle Card (High contrast, zero clipping)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: _publishToCommunity
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: ToggleCard(
                                value: _hasSpoilers,
                                onChanged: (val) {
                                  setState(() => _hasSpoilers = val);
                                },
                                title: 'Contains Spoilers',
                                subtitle: 'Review text will stay hidden until readers tap to reveal',
                                icon: _hasSpoilers
                                    ? Icons.warning_amber_rounded
                                    : Icons.visibility_outlined,
                                activeColor: AppColors.warning,
                                activeBadge: 'SPOILERS ON',
                                inactiveBadge: 'OFF',
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    if (_validationError != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _validationError!,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),
                    PrimaryButton(
                      isLoading: _saving,
                      label: _publishToCommunity
                          ? (widget.isEditingExistingCommunityReview
                                ? 'Update Review'
                                : 'Post Review')
                          : 'Save Rating & Note',
                      icon: _publishToCommunity
                          ? Icons.send_rounded
                          : Icons.check_rounded,
                      onPressed: _saving ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
