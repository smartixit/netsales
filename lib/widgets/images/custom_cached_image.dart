import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:netsales/core/cache/netsales_cache_manager.dart';
import 'package:netsales/core/services/app_cache_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';

/// مكون موحد لعرض الصور الشبكية المحمية والمؤقتة مع حماية الذاكرة من الانهيار (CustomCachedImage)
///
/// يوفر:
/// - مساحة رسم موحدة تستجيب لقيود الأب في جميع أنماط الصور.
/// - حماية من انهيار الذاكرة العشوائية (Zero-OOM Protection) عبر تقييد أبعاد فك التشفير.
/// - تعافٍ ذاتي فوري (Self-Healing Cache) لحذف أي ملف فاسد من الكاش عند تعثر عرضه.
/// - مؤشر تحميل هيكلي (Shimmer Placeholder) متكيف مع المظهرين الفاتح والداكن عبر `context.colors`.
/// - بديل أيقوني نظيف عند تعذر التحميل بدون أي ألوان سحرية.
class CustomCachedImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BoxFit? errorFit;
  final Widget? fallback;
  final String? fallbackText;
  final TextStyle? fallbackTextStyle;
  final Widget? placeholder;
  final ValueChanged<Uint8List>? onLoaded;
  final bool enableMemCacheDownsampling;
  final double? borderRadius;

  const CustomCachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorFit = BoxFit.cover,
    this.fallback,
    this.fallbackText,
    this.fallbackTextStyle,
    this.placeholder,
    this.onLoaded,
    this.enableMemCacheDownsampling = true,
    this.borderRadius,
  });

  /// فئة مصنعية لعرض الصورة الشخصية (Avatar) بشكل دائري أنيق
  factory CustomCachedImage.avatar({
    Key? key,
    required String? url,
    String? fallbackText,
    TextStyle? fallbackTextStyle,
    Widget? fallback,
    ValueChanged<Uint8List>? onLoaded,
  }) {
    return CustomCachedImage(
      key: key,
      url: url,
      fit: BoxFit.cover,
      fallbackText: fallbackText,
      fallbackTextStyle: fallbackTextStyle,
      fallback: fallback,
      onLoaded: onLoaded,
    );
  }

  /// فئة مصنعية لعرض شعار الشبكة أو نقطة البيع بحواف ناعمة
  factory CustomCachedImage.logo({
    Key? key,
    required String? url,
    required double size,
    double? borderRadius,
    String? fallbackText,
    TextStyle? fallbackTextStyle,
    Widget? fallback,
    ValueChanged<Uint8List>? onLoaded,
  }) {
    return CustomCachedImage(
      key: key,
      url: url,
      width: size,
      height: size,
      // borderRadius: borderRadius ?? AppRadius.md,
      fit: BoxFit.cover,
      fallbackText: fallbackText,
      fallbackTextStyle: fallbackTextStyle,
      fallback: fallback,
      onLoaded: onLoaded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawUrl = url?.trim() ?? '';

    return LayoutBuilder(
      builder: (context, constraints) {
        final resolvedWidth = width == null
            ? (constraints.hasBoundedWidth ? constraints.maxWidth : null)
            : constraints.constrainWidth(width!);
        final resolvedHeight = height == null
            ? (constraints.hasBoundedHeight ? constraints.maxHeight : null)
            : constraints.constrainHeight(height!);

        if (rawUrl.isEmpty) {
          return SizedBox(
            width: resolvedWidth,
            height: resolvedHeight,
            child: _buildFallback(
              context,
              width: resolvedWidth,
              height: resolvedHeight,
            ),
          );
        }

        final normalizedUrl = NetSalesDioFileService.normalizeMediaUrl(rawUrl);
        final pixelRatio = MediaQuery.of(context).devicePixelRatio;

        // فك الصورة بحجم مساحة العرض الفعلية، مع حد أعلى لحماية الذاكرة.
        final memWidth = enableMemCacheDownsampling
            ? _resolveCacheDimension(resolvedWidth, pixelRatio)
            : null;
        final memHeight = enableMemCacheDownsampling
            ? _resolveCacheDimension(resolvedHeight, pixelRatio)
            : null;

        final imageWidget = CachedNetworkImage(
          imageUrl: normalizedUrl,
          cacheManager: NetSalesCacheManager.instance,
          width: resolvedWidth,
          height: resolvedHeight,
          fit: fit,
          memCacheWidth: memWidth,
          memCacheHeight: memHeight,
          fadeInDuration: AppMotion.normal,
          fadeOutDuration: AppMotion.fast,
          placeholder: (ctx, _) => SizedBox(
            width: resolvedWidth,
            height: resolvedHeight,
            child: placeholder ??
                _buildPlaceholder(
                  ctx,
                  width: resolvedWidth,
                  height: resolvedHeight,
                ),
          ),
          errorWidget: (ctx, errorUrl, error) {
            // تعافٍ ذاتي: حذف أي ملف فاسد من الكاش حتى لا يستمر الخطأ.
            AppCacheService.instance.evictMedia(rawUrl);
            return _buildFallback(
              ctx,
              width: resolvedWidth,
              height: resolvedHeight,
            );
          },
          imageBuilder: onLoaded != null
              ? (ctx, imageProvider) {
                  _triggerOnLoaded(rawUrl);
                  return Image(
                    image: imageProvider,
                    width: resolvedWidth,
                    height: resolvedHeight,
                    fit: fit,
                  );
                }
              : null,
        );

        // تثبيت المساحة الخارجية أيضاً يضمن تطابق أبعاد الصورة والتحميل والبديل.
        return SizedBox(
          width: resolvedWidth,
          height: resolvedHeight,
          child: imageWidget,
        );
      },
    );
  }

  int? _resolveCacheDimension(double? dimension, double pixelRatio) {
    if (dimension == null || !dimension.isFinite || dimension <= 0) {
      return null;
    }

    return (dimension * pixelRatio).round().clamp(50, 1600);
  }

  void _triggerOnLoaded(String targetUrl) {
    if (onLoaded == null) return;
    AppCacheService.instance.getBytes(targetUrl).then((bytes) {
      if (bytes != null && bytes.isNotEmpty) {
        onLoaded?.call(bytes);
      }
    });
  }

  Widget _buildPlaceholder(
    BuildContext context, {
    required double? width,
    required double? height,
  }) {
    if (fallbackText != null && fallbackText!.trim().isNotEmpty) {
      return _buildFallback(context, width: width, height: height);
    }

    final colors = context.colors;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainer.withValues(alpha: 0.4),
        borderRadius: borderRadius != null
            ? BorderRadius.circular(borderRadius!)
            : null,
      ),
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: _spinnerSizeFor(width, height),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: colors.primary.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget _buildFallback(
    BuildContext context, {
    required double? width,
    required double? height,
  }) {
    if (fallback != null) {
      return SizedBox(width: width, height: height, child: fallback);
    }

    final colors = context.colors;

    if (fallbackText != null && fallbackText!.trim().isNotEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: borderRadius != null
              ? BorderRadius.circular(borderRadius!)
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          fallbackText!.trim(),
          style:
              fallbackTextStyle ??
              AppTypography.labelMedium.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: borderRadius != null
            ? BorderRadius.circular(borderRadius!)
            : null,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: _iconSize,
        color: colors.onSurfaceVariant.withValues(alpha: 0.5),
      ),
    );
  }

  double _spinnerSizeFor(double? width, double? height) =>
      (_sizeFor(width, height) * 0.35).clamp(16.0, 32.0);

  double _sizeFor(double? width, double? height) =>
      (width ?? height ?? _size).toDouble();

  double get _size => (width ?? height ?? 56).toDouble();
  double get _iconSize => (_size * 0.5).clamp(20.0, 48.0);
}

/// موفر صور يعتمد على كاش NetSales الموحد مع [ImageProvider]
class CustomCachedImageProvider extends CachedNetworkImageProvider {
  CustomCachedImageProvider(
    String url, {
    super.maxHeight,
    super.maxWidth,
    super.scale,
    super.headers,
  }) : super(
         NetSalesDioFileService.normalizeMediaUrl(url),
         cacheManager: NetSalesCacheManager.instance,
       );
}
