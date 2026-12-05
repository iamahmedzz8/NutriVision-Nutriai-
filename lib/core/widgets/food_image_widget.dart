import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class FoodImageWidget extends StatelessWidget {
  final String? imageUrl;
  final String? assetPath;
  final String emoji;

  final double width;
  final double height;
  final double borderRadius;
  final double emojiSize;

  final Color? backgroundColor;
  final BoxFit fit;

  const FoodImageWidget({
    super.key,
    this.imageUrl,
    this.assetPath,
    this.emoji = '🍽️',
    this.width = 64,
    this.height = 64,
    this.borderRadius = 16,
    this.emojiSize = 32,
    this.backgroundColor,
    this.fit = BoxFit.cover,
  });

  bool get _hasValidImageUrl {
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return false;
    }

    final uri = Uri.tryParse(url);

    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        borderRadius,
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: ColoredBox(
          color: backgroundColor ??
              Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
          child: _buildImage(),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_hasValidImageUrl) {
      return CachedNetworkImage(
        imageUrl: imageUrl!.trim(),
        width: width,
        height: height,
        fit: fit,
        fadeInDuration:
        const Duration(milliseconds: 200),
        placeholder: (context, url) {
          return _buildLocalImage();
        },
        errorWidget: (context, url, error) {
          return _buildLocalImage();
        },
      );
    }

    return _buildLocalImage();
  }

  Widget _buildLocalImage() {
    final path = assetPath?.trim();

    if (path != null && path.isNotEmpty) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return _buildEmoji();
        },
      );
    }

    return _buildEmoji();
  }

  Widget _buildEmoji() {
    return Center(
      child: Text(
        emoji.trim().isEmpty ? '🍽️' : emoji,
        style: TextStyle(
          fontSize: emojiSize,
        ),
      ),
    );
  }
}
