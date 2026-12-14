import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/retryable_stream_builder.dart';
import '../../../community/data/models/community_poll_model.dart';
import '../../../community/data/models/weekly_challenge_model.dart';
import '../../../community/data/repositories/community_repository.dart';

class PollsTab extends StatefulWidget {
  const PollsTab({super.key, required this.repo, required this.currentUid});

  final CommunityRepository repo;
  final String currentUid;

  @override
  State<PollsTab> createState() => _PollsTabState();
}

class _PollsTabState extends State<PollsTab> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final _challengeMovieIdController = TextEditingController();
  final _challengeTitleController = TextEditingController();
  final _challengePromptController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _questionController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    _challengeMovieIdController.dispose();
    _challengeTitleController.dispose();
    _challengePromptController.dispose();
    super.dispose();
  }

  Future<void> _createChallenge() async {
    final movieId = int.tryParse(_challengeMovieIdController.text.trim());
    final movieTitle = _challengeTitleController.text.trim();
    if (movieId == null || movieId <= 0 || movieTitle.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid TMDB Movie ID and Movie Title.'),
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await widget.repo.createWeeklyChallenge(
        title: 'Movie of the Week',
        movieId: movieId,
        movieTitle: movieTitle,
        prompt: _challengePromptController.text.trim(),
        createdByUid: widget.currentUid,
      );
      if (!mounted) return;
      _challengeMovieIdController.clear();
      _challengeTitleController.clear();
      _challengePromptController.clear();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Movie of the Week published!')),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _createPoll() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 2 poll options.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.repo.createPoll(
        question: _questionController.text.trim(),
        options: options,
        createdByUid: widget.currentUid,
      );
      _questionController.clear();
      for (final c in _optionControllers) {
        c.clear();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Poll pinned to Community!')),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deletePoll(String pollId) async {
    try {
      await widget.repo.deletePoll(pollId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Poll deleted.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RetryableStreamBuilder<CommunityPollModel?>(
          label: 'community activities',
          subscribe: () => widget.repo.watchPinnedPoll(),
          builder: (context, snapshot) {
            final poll = snapshot.data;
            if (poll == null) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: const Text(
                  'No active pinned poll right now. Create one below!',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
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
                        Icons.poll_rounded,
                        color: AppColors.pacificBlue,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Active Pinned Poll',
                        style: TextStyle(
                          color: AppColors.pacificBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Delete Poll',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                        onPressed: () => _deletePoll(poll.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    poll.question,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < poll.options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${poll.options[i]} (${poll.votesForOption(i)} votes)',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Weekly Community Poll',
                  style: TextStyle(
                    color: AppColors.khakiBeige,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _questionController,
                  maxLength: 140,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Poll Question',
                    hintText: 'e.g. Best Christopher Nolan ending?',
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Enter a poll question.'
                      : null,
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _optionControllers.length; i++) ...[
                  TextFormField(
                    controller: _optionControllers[i],
                    maxLength: 60,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: i < 2
                          ? 'Option ${i + 1}'
                          : 'Option ${i + 1} (Optional)',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _createPoll,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pacificBlue,
                      foregroundColor: AppColors.black,
                    ),
                    icon: const Icon(Icons.push_pin_rounded, size: 18),
                    label: Text(
                      _isSubmitting ? 'Publishing...' : 'Pin Poll to Community',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        RetryableStreamBuilder<WeeklyChallengeModel?>(
          label: 'community activities',
          subscribe: () => widget.repo.watchActiveChallenge(),
          builder: (context, snapshot) {
            final challenge = snapshot.data;
            if (challenge == null) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.khakiBeige.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.khakiBeige,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Active Watch Party: ${challenge.movieTitle} (${challenge.participantUids.length} joined)',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        widget.repo.deleteWeeklyChallenge(challenge.id),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                    tooltip: 'End Watch Party',
                  ),
                ],
              ),
            );
          },
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set Movie of the Week (Watch Party)',
                style: TextStyle(
                  color: AppColors.khakiBeige,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _challengeMovieIdController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'TMDB Movie ID',
                  hintText: 'e.g. 157336',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _challengeTitleController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Movie Title',
                  hintText: 'e.g. Interstellar',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _challengePromptController,
                maxLength: 140,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Watch Party Prompt (Optional)',
                  hintText: 'e.g. Watch & share your favorite scene!',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _createChallenge,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.khakiBeige,
                    foregroundColor: AppColors.black,
                  ),
                  icon: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                  ),
                  label: const Text('Publish Movie of the Week'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
