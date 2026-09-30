// ─── App Image ────────────────────────────────────────────────────
// Every network image: cached, decoded at display size, with a quiet
// placeholder and a graceful error box, so layouts never jump.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';

/// Whether artwork is fetched from the network. Widget tests turn it off
/// (they have no network, disk cache or plugins) and get the placeholder.
final networkImagesProvider = Provider<bool>((_) => true);

class AppImage extends ConsumerWidget {
  const AppImage(this.url, {super.key, this.fit = BoxFit.cover, this.decodeWidth});
  final String url;
  final BoxFit fit;

  /// Logical width it's shown at; the image is decoded at this × pixel ratio.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url.isEmpty || !ref.watch(networkImagesProvider)) return const ColoredBox(color: AppColors.surfaceCard);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      memCacheWidth: decodeWidth == null ? null : (decodeWidth! * dpr).round(),
      fadeInDuration: AppDurations.base,
      placeholder: (_, _) => const ColoredBox(color: AppColors.surfaceCard),
      errorWidget: (_, _, _) => const ColoredBox(
        color: AppColors.surfaceCard,
        child: Center(child: Icon(Icons.image_not_supported_outlined, color: AppColors.textDisabled)),
      ),
    );
  }
}
