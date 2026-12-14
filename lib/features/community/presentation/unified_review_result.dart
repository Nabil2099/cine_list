class UnifiedReviewResult {
  const UnifiedReviewResult({
    required this.rating,
    required this.reviewText,
    required this.publishToCommunity,
    required this.hasSpoilers,
  });

  final int? rating;
  final String reviewText;
  final bool publishToCommunity;
  final bool hasSpoilers;
}
