import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_gate.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';

class WatchlistAwareMovieCard extends StatelessWidget {
  const WatchlistAwareMovieCard({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.onTap,
    this.width,
  });

  final MovieSummary movie;
  final String heroTag;
  final VoidCallback onTap;
  final double? width;

  Future<void> _toggleQuickSave(BuildContext context, bool isSaved) async {
    final allowed = await AuthGate.requireAuth(
      context,
      actionLabel: 'save movies to your Watchlist',
    );
    if (!allowed || !context.mounted) return;

    final watchlistCubit = context.read<WatchlistCubit>();
    if (isSaved) {
      await watchlistCubit.removeFromWatchlist(
        movie.mediaKey,
        title: movie.title,
      );
    } else {
      await watchlistCubit.addToWatchlist(movie);
      if (context.mounted) {
        final router = GoRouter.of(context);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Added "${movie.title}" to Watchlist.'),
              action: SnackBarAction(
                label: 'Watchlist',
                textColor: AppColors.pacificBlue,
                onPressed: () => router.go('/watchlist'),
              ),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = context.select<WatchlistCubit, bool>(
      (c) => c.state.findById(movie.mediaKey) != null,
    );
    return MovieCard(
      movie: movie,
      width: width,
      heroTag: heroTag,
      isSaved: isSaved,
      onToggleSave: () => _toggleQuickSave(context, isSaved),
      onTap: onTap,
    );
  }
}
