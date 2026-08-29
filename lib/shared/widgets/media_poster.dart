import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_radius.dart';

// Reusable poster widget with shimmer skeleton, hero tag, and aspect ratio lock.
class MediaPoster extends StatelessWidget {
  final String? posterPath;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final String? heroTag;
  final BoxFit fit;

  const MediaPoster({
    super.key,
    required this.posterPath,
    this.width,
    this.height,
    this.borderRadius,
    this.heroTag,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? AppRadius.posterRadius;

    Widget poster = ClipRRect(
      borderRadius: radius,
      child: _buildImage(isDark),
    );

    if (heroTag != null) {
      poster = Hero(
        tag: heroTag!,
        flightShuttleBuilder: (ctx, anim, dir, from, to) => ClipRRect(
          borderRadius: radius,
          child: FadeTransition(
            opacity: anim,
            child: to.widget,
          ),
        ),
        child: poster,
      );
    }

    if (width != null || height != null) {
      poster = SizedBox(width: width, height: height, child: poster);
    }

    return poster;
  }

  Widget _buildImage(bool isDark) {
    final url = AppConfig.posterUrl(posterPath);

    if (url.isEmpty) {
      return _Placeholder(isDark: isDark);
    }

    return CachedNetworkImage(
      imageUrl:   url,
      fit:        fit,
      width:      width,
      height:     height,
      placeholder: (_, __) => _Shimmer(isDark: isDark),
      errorWidget: (_, __, ___) => _Placeholder(isDark: isDark),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final bool isDark;
  const _Shimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor:      isDark ? const Color(0xFF1E1E2A) : const Color(0xFFECE8E0),
      highlightColor: isDark ? const Color(0xFF2A2A38) : const Color(0xFFF8F5EF),
      child: Container(color: Colors.white),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final bool isDark;
  const _Placeholder({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? const Color(0xFF1A1A22) : const Color(0xFFF0EBE2),
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: isDark ? const Color(0xFF3A3A4A) : const Color(0xFFD8D0C4),
          size: 32,
        ),
      ),
    );
  }
}
