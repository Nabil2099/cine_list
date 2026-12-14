import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../community/data/models/movie_review_model.dart';
import '../../../community/presentation/bloc/community_bloc.dart';
import '../../../watchlist/presentation/cubit/watchlist_cubit.dart';
import '../../data/models/ai_chat_context.dart';
import '../cubit/ai_chat_cubit.dart';
import '../cubit/ai_chat_state.dart';
import '../widgets/ai_empty_prompts.dart';
import '../widgets/ai_header.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/cinema_dna_sheet.dart';
import '../widgets/follow_up_refinement_bar.dart';
import '../widgets/image_source_sheet.dart';
import '../widgets/mood_option.dart';
import '../widgets/mood_picker_bar.dart';
import '../widgets/pending_image_bar.dart';
import '../widgets/typing_bubble.dart';

/// AI Movie Concierge chatbot screen grounded in the user's watchlist.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  String? _pendingImageBase64;
  String? _pendingImageMimeType;
  bool _pickingImage = false;

  static const _quickPrompts = [
    'Recommend 5 movies based on my watchlist',
    'Build a 5-movie marathon based on my taste',
    'What should I watch tonight?',
    'Suggest hidden gems similar to my watched movies',
    'Pick something from my Want to Watch list',
  ];

  static const _moods = [
    MoodOption(
      'Mind-Bending',
      '🧠',
      'I want a mind-bending movie tonight based on my watchlist.',
    ),
    MoodOption(
      'Cozy Comfort',
      '☕',
      'Recommend a cozy, feel-good comfort movie tailored to my taste.',
    ),
    MoodOption(
      'Adrenaline',
      '⚡',
      'Give me high-energy action or thriller picks based on my watchlist.',
    ),
    MoodOption(
      '90-Min Quick Watch',
      '⏱️',
      'Suggest great movies around 90 minutes long that match my watchlist.',
    ),
    MoodOption(
      'Hidden Gem',
      '💎',
      'Recommend underrated hidden gems I probably have not seen yet.',
    ),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 78,
      );
      if (picked != null && mounted) {
        final bytes = await picked.readAsBytes();
        if (!mounted) return;
        if (bytes.lengthInBytes > 1500000) {
          if (mounted) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text(
                    'Please choose a smaller image (under 1.5 MB).',
                  ),
                ),
              );
          }
          return;
        }
        final ext = picked.name.toLowerCase();
        final mime = ext.endsWith('.png')
            ? 'image/png'
            : ext.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';
        setState(() {
          _pendingImageBase64 = base64Encode(bytes);
          _pendingImageMimeType = mime;
        });
      }
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Image picker requires a full app rebuild (stop & run flutter run).',
            ),
          ),
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Could not access camera or gallery.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _showImageSourcePicker() async {
    if (kIsWeb) {
      await _pickImage(ImageSource.gallery);
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => const ImageSourceSheet(),
    );
    if (source != null && mounted) {
      await _pickImage(source);
    }
  }

  void _send([String? overrideText]) {
    final text = (overrideText ?? _inputController.text).trim();
    final imageBase64 = overrideText == null ? _pendingImageBase64 : null;
    final imageMime = overrideText == null ? _pendingImageMimeType : null;
    if (text.isEmpty && (imageBase64 == null || imageBase64.isEmpty)) return;

    if (overrideText == null) {
      _inputController.clear();
      if (_pendingImageBase64 != null) {
        setState(() {
          _pendingImageBase64 = null;
          _pendingImageMimeType = null;
        });
      }
    }

    final watchlistState = context.read<WatchlistCubit>().state;
    final communityState = context.read<CommunityBloc>().state;
    final followingUids =
        communityState.profile?.followingUids.toSet() ?? const <String>{};
    final followedReviews = followingUids.isEmpty
        ? const <MovieReviewModel>[]
        : communityState.reviews
              .where((r) => followingUids.contains(r.uid))
              .toList();

    final aiContext = AiChatContext(
      watchlist: watchlistState.movies,
      collections: watchlistState.collections,
      activeChallenge: communityState.activeChallenge,
      followedReviews: followedReviews,
    );

    context.read<AiChatCubit>().sendMessage(
      text,
      context: aiContext,
      imageBase64: imageBase64,
      imageMimeType: imageMime,
    );
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.select<AuthCubit, bool>(
      (c) => c.state.status == AuthStatus.authenticated,
    );
    final watchlistCount = context.select<WatchlistCubit, int>(
      (cubit) => cubit.state.movies.length,
    );
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isWideWeb = kIsWeb && viewportWidth >= AppConstants.tabletBreakpoint;

    return ColoredBox(
      color: AppColors.black,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              children: [
                AiHeader(
                  isSignedIn: isSignedIn,
                  showDrawerButton: !isWideWeb,
                  watchlistCount: watchlistCount,
                  onOpenCinemaDna: () =>
                      CinemaDnaSheet.show(context, onExplorePrompt: _send),
                  onClear: () => context.read<AiChatCubit>().clearChat(),
                ),
                MoodPickerBar(moods: _moods, onMoodTap: (m) => _send(m.prompt)),
                const SizedBox(height: 6),
                Expanded(
                  child: BlocConsumer<AiChatCubit, AiChatState>(
                    listenWhen: (prev, curr) =>
                        prev.messages.length != curr.messages.length ||
                        prev.isSending != curr.isSending,
                    listener: (_, _) => _scrollToBottom(),
                    builder: (context, state) {
                      if (state.messages.isEmpty) {
                        return AiEmptyPrompts(
                          isSignedIn: isSignedIn,
                          watchlistCount: watchlistCount,
                          prompts: _quickPrompts,
                          onOpenCinemaDna: () => CinemaDnaSheet.show(
                            context,
                            onExplorePrompt: _send,
                          ),
                          onPromptTap: (p) => _send(p),
                        );
                      }

                      final lastMsg = state.messages.last;
                      final showFollowUps =
                          !state.isSending &&
                          !lastMsg.isUser &&
                          !lastMsg.isError &&
                          lastMsg.text.trim().isNotEmpty;

                      return ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        itemCount:
                            state.messages.length + (showFollowUps ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (showFollowUps && index == state.messages.length) {
                            return FollowUpRefinementBar(
                              onSelect: (prompt) => _send(prompt),
                            );
                          }
                          final msg = state.messages[index];
                          final isStreamingMsg =
                              state.isSending &&
                              index == state.messages.length - 1 &&
                              !msg.isUser;
                          if (isStreamingMsg && msg.text.isEmpty) {
                            return const TypingBubble();
                          }
                          return ChatBubble(
                            message: msg,
                            isStreaming: isStreamingMsg,
                          );
                        },
                      );
                    },
                  ),
                ),
                if (_pendingImageBase64 != null)
                  PendingImageBar(
                    imageBase64: _pendingImageBase64!,
                    onRemove: () => setState(() {
                      _pendingImageBase64 = null;
                      _pendingImageMimeType = null;
                    }),
                  ),
                ChatInputBar(
                  controller: _inputController,
                  onSend: () => _send(),
                  onPickImage: _showImageSourcePicker,
                  hasPendingImage: _pendingImageBase64 != null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
