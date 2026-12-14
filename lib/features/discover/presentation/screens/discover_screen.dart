import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/movie_details_route.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../shared/models/movie_summary.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../community/presentation/bloc/community_bloc.dart';
import '../../data/repositories/discover_repository.dart';
import '../bloc/discover_bloc.dart';
import '../widgets/anime_media_filter_bar.dart';
import '../widgets/category_tabs.dart';
import '../widgets/discover_header.dart';
import '../widgets/discover_loaded_slivers.dart';
import '../widgets/genre_filter_sheet.dart';
import '../widgets/genre_sort_button.dart';
import '../widgets/movie_search_bar.dart';

/// Primary Discover screen with greeting, search, categories, featured card,
/// horizontal poster carousel, and lazy native sliver grid.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  int _exploreVisibleLimit = _exploreBatchSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const int _exploreBatchSize = 15;

  static int _exploreCountForState(DiscoverState state) {
    final showFeaturedAndCarousel =
        !state.isSearching && state.movies.length > 4;
    return showFeaturedAndCarousel
        ? (state.movies.length - 6).clamp(0, state.movies.length)
        : state.movies.length;
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels < pos.maxScrollExtent - 500) return;
    final bloc = context.read<DiscoverBloc>();
    final state = bloc.state;
    if (state.hasMore &&
        !state.isLoadingMore &&
        state.status == DiscoverStatus.loaded &&
        _exploreCountForState(state) < _exploreVisibleLimit) {
      bloc.add(const DiscoverNextPageLoaded());
    }
  }

  void _handleLoadMore() {
    final bloc = context.read<DiscoverBloc>();
    final nextLimit = _exploreVisibleLimit + _exploreBatchSize;
    setState(() => _exploreVisibleLimit = nextLimit);
    final state = bloc.state;
    if (state.hasMore &&
        !state.isLoadingMore &&
        _exploreCountForState(state) < nextLimit) {
      bloc.add(const DiscoverNextPageLoaded());
    }
  }

  void _maybeLoadMoreIfViewportShort() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _onScroll();
    });
  }

  void _openMovieDetails(MovieSummary movie, {String? heroTag}) {
    MovieDetailsRoute.push(
      context,
      movieId: movie.id,
      initialMovie: movie,
      heroTag: heroTag,
      mediaType: movie.mediaType,
    );
  }

  int _gridColumnsForWidth(double width) {
    if (width >= AppConstants.desktopBreakpoint) return 5;
    if (width >= AppConstants.tabletBreakpoint) return 4;
    if (width >= 360) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.status == AuthStatus.authenticated,
    );
    final userEmail = context.select<AuthCubit, String?>(
      (cubit) => cubit.state.user?.email,
    );
    final authDisplayName = context.select<AuthCubit, String?>(
      (cubit) => cubit.state.user?.displayName,
    );
    final profileDisplayName = context.select<CommunityBloc, String?>(
      (bloc) => bloc.state.profile?.displayName,
    );
    final greetingName =
        (profileDisplayName != null && profileDisplayName.trim().isNotEmpty)
        ? profileDisplayName.trim()
        : (authDisplayName != null && authDisplayName.trim().isNotEmpty)
        ? authDisplayName.trim()
        : Formatters.greetingName(userEmail);

    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isWideWeb = kIsWeb && viewportWidth >= AppConstants.tabletBreakpoint;
    final horizontalPad = viewportWidth >= AppConstants.tabletBreakpoint
        ? 20.0
        : 14.0;

    return BlocListener<DiscoverBloc, DiscoverState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.movies.length != curr.movies.length ||
          prev.selectedCategory != curr.selectedCategory ||
          prev.selectedGenreId != curr.selectedGenreId ||
          prev.animeFilter != curr.animeFilter ||
          prev.searchQuery != curr.searchQuery,
      listener: (context, discoverState) {
        if (discoverState.status == DiscoverStatus.loading &&
            _exploreVisibleLimit != _exploreBatchSize) {
          setState(() => _exploreVisibleLimit = _exploreBatchSize);
        }
        if (discoverState.status == DiscoverStatus.loaded) {
          _maybeLoadMoreIfViewportShort();
        }
      },
      child: ColoredBox(
        color: AppColors.black,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: RefreshIndicator(
                color: AppColors.pacificBlue,
                backgroundColor: AppColors.surfaceElevated,
                onRefresh: () async {
                  final bloc = context.read<DiscoverBloc>();
                  bloc.add(const DiscoverRetried());
                  await bloc.stream.firstWhere(
                    (s) => s.status != DiscoverStatus.loading,
                  );
                },
                child: CustomScrollView(
                  controller: _scrollController,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        12,
                        horizontalPad,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: DiscoverHeader(
                          isSignedIn: isSignedIn,
                          greetingName: greetingName,
                          showDrawerButton: !isWideWeb,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        14,
                        horizontalPad,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: BlocBuilder<DiscoverBloc, DiscoverState>(
                          buildWhen: (prev, curr) =>
                              prev.searchQuery != curr.searchQuery ||
                              prev.selectedCategory != curr.selectedCategory ||
                              prev.selectedGenreId != curr.selectedGenreId ||
                              prev.animeFilter != curr.animeFilter,
                          builder: (context, state) {
                            if (state.searchQuery.isEmpty &&
                                _searchController.text.isNotEmpty) {
                              _searchController.clear();
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CategoryTabs(
                                  selectedCategory: state.selectedCategory,
                                  isSearchActive: state.isSearching,
                                  onSelected: (cat) {
                                    _searchController.clear();
                                    context.read<DiscoverBloc>().add(
                                      DiscoverCategorySelected(cat),
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: MovieSearchBar(
                                        controller: _searchController,
                                        hasText: state.searchQuery.isNotEmpty,
                                        onChanged: (q) => context
                                            .read<DiscoverBloc>()
                                            .add(DiscoverSearchChanged(q)),
                                        onClear: () {
                                          _searchController.clear();
                                          context.read<DiscoverBloc>().add(
                                            const DiscoverSearchCleared(),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    GenreSortButton(
                                      selectedGenreId: state.selectedGenreId,
                                      onTap: () => GenreFilterSheet.show(
                                        context,
                                        searchController: _searchController,
                                        selectedCategory:
                                            state.selectedCategory,
                                        selectedGenreId: state.selectedGenreId,
                                      ),
                                    ),
                                  ],
                                ),
                                if (state.selectedCategory ==
                                        DiscoverCategory.anime &&
                                    !state.isSearching) ...[
                                  const SizedBox(height: 10),
                                  AnimeMediaFilterBar(
                                    selected: state.animeFilter,
                                    onSelected: (filter) =>
                                        context.read<DiscoverBloc>().add(
                                          DiscoverAnimeFilterSelected(filter),
                                        ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    BlocBuilder<DiscoverBloc, DiscoverState>(
                      builder: (context, state) {
                        if (state.status == DiscoverStatus.loading ||
                            state.status == DiscoverStatus.initial) {
                          return const SliverPadding(
                            padding: EdgeInsets.only(top: 12),
                            sliver: SliverToBoxAdapter(
                              child: LoadingView(useSkeleton: true),
                            ),
                          );
                        }

                        if (state.status == DiscoverStatus.error) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: ErrorView(
                              title: state.isAuthConfigError
                                  ? 'TMDB Configuration Needed'
                                  : 'Could Not Load Movies',
                              message:
                                  state.errorMessage ??
                                  'Unable to fetch movies right now.',
                              onRetry: () => context.read<DiscoverBloc>().add(
                                const DiscoverRetried(),
                              ),
                            ),
                          );
                        }

                        if (state.status == DiscoverStatus.empty) {
                          final hasGenreFilter = state.selectedGenreId != null;
                          final isArabicAnime =
                              state.selectedCategory ==
                                  DiscoverCategory.anime &&
                              state.selectedGenreId ==
                                  DiscoverGenre.arabicGenreId;
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyStateView(
                              icon: Icons.search_off_rounded,
                              title: state.isSearching
                                  ? 'No results found'
                                  : hasGenreFilter
                                  ? 'No ${state.selectedCategory.label} found'
                                  : 'No movies available',
                              message: state.isSearching
                                  ? 'We could not find any movies matching "${state.searchQuery.trim()}".'
                                  : isArabicAnime
                                  ? 'Japanese Anime is not available with the Arabic language filter. Choose another genre or reset the filter.'
                                  : hasGenreFilter
                                  ? 'No ${state.selectedCategory.label} titles matched this genre filter.'
                                  : 'Try refreshing or switching to another category.',
                              actionLabel: state.isSearching
                                  ? 'Clear Search'
                                  : hasGenreFilter
                                  ? 'Reset Filter'
                                  : null,
                              onAction: state.isSearching
                                  ? () {
                                      _searchController.clear();
                                      context.read<DiscoverBloc>().add(
                                        const DiscoverSearchCleared(),
                                      );
                                    }
                                  : hasGenreFilter
                                  ? () => context.read<DiscoverBloc>().add(
                                      const DiscoverGenreSelected(null),
                                    )
                                  : null,
                            ),
                          );
                        }

                        return DiscoverLoadedSlivers(
                          state: state,
                          exploreVisibleLimit: _exploreVisibleLimit,
                          gridColumnsForWidth: _gridColumnsForWidth,
                          onMovieTap: _openMovieDetails,
                          onLoadMore: _handleLoadMore,
                        );
                      },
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
