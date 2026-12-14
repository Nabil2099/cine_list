import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/api_constants.dart';
import 'poster_fallback.dart';
import 'poster_placeholder.dart';

/// Reusable movie poster widget with CachedNetworkImage, fallback, and optional Hero.
class MoviePoster extends StatelessWidget {
  const MoviePoster({
    super.key,
    required this.posterPath,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.aspectRatio = 2 / 3,
    this.fit = BoxFit.cover,
    this.heroTag,
    this.highRes = false,
  });

  final String? posterPath;
  final double? width;
  final double? height;
  final double borderRadius;
  final double aspectRatio;
  final BoxFit fit;
  final String? heroTag;
  final bool highRes;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = highRes
        ? ApiConstants.posterSize
        : (width != null && width! <= 90)
        ? ApiConstants.posterThumbSize
        : (width == null || width! <= 220)
        ? ApiConstants.posterCardSize
        : ApiConstants.posterSize;
    final url = ApiConstants.posterUrl(posterPath, size: resolvedSize);

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final targetLogicalWidth =
        width ?? (height != null ? height! * aspectRatio : 160.0);
    final memCacheWidth = kIsWeb
        ? null
        : (targetLogicalWidth * dpr).round().clamp(140, 750);

    Widget image;
    if (url == null) {
      image = const PosterFallback();
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        memCacheWidth: memCacheWidth,
        fadeInDuration: const Duration(milliseconds: 150),
        fadeOutDuration: const Duration(milliseconds: 100),
        placeholder: (_, _) => const PosterPlaceholder(),
        errorWidget: (_, _, _) => const PosterFallback(),
      );
    }

    Widget result = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );

    if (heroTag != null) {
      result = Hero(tag: heroTag!, child: result);
    }

    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: result);
    }

    return AspectRatio(aspectRatio: aspectRatio, child: result);
  }
}
