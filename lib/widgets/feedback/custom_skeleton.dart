import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';

/// Semantic skeleton layouts shared by every feature.
enum CustomSkeletonVariant {
  block,
  line,
  title,
  value,
  paragraph,
  avatar,
  logo,
  image,
  pill,
  metricCard,
  listItem,
  transactionCard,
  contentCard,
  chart,
  donut,
  summary,
  detail,
}

/// Standard shape vocabulary for simple placeholders.
enum CustomSkeletonShape { rounded, square, circle, pill }

/// The only public rendering and animation entry point for loading skeletons.
///
/// Call sites select a semantic preset. This component owns all geometry,
/// surface treatment, colors, animation, RTL direction and reduced-motion
/// behavior so feature widgets never implement shimmer or placeholder styling.
class CustomSkeleton extends StatelessWidget {
  const CustomSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape = CustomSkeletonShape.rounded,
    this.variant = CustomSkeletonVariant.block,
    this.lineCount = 3,
    this.itemCount = 2,
    this.hasLeading = true,
    this.hasTrailing = false,
    this.showSurface = true,
    this.compact = false,
    this.enabled = true,
    this.child,
  });

  const CustomSkeleton.line({
    Key? key,
    double? width,
    double height = 10,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.line,
         enabled: enabled,
       );

  const CustomSkeleton.title({
    Key? key,
    double? width,
    double height = 16,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.title,
         enabled: enabled,
       );

  const CustomSkeleton.value({
    Key? key,
    double? width,
    double height = 22,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.value,
         enabled: enabled,
       );

  const CustomSkeleton.paragraph({
    Key? key,
    double? width,
    int lines = 3,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         variant: CustomSkeletonVariant.paragraph,
         lineCount: lines,
         enabled: enabled,
       );

  const CustomSkeleton.avatar({
    Key? key,
    required double diameter,
    bool enabled = true,
  }) : this(
         key: key,
         width: diameter,
         height: diameter,
         variant: CustomSkeletonVariant.avatar,
         shape: CustomSkeletonShape.circle,
         enabled: enabled,
       );

  const CustomSkeleton.logo({
    Key? key,
    required double size,
    bool enabled = true,
  }) : this(
         key: key,
         width: size,
         height: size,
         variant: CustomSkeletonVariant.logo,
         enabled: enabled,
       );

  const CustomSkeleton.image({
    Key? key,
    double? width,
    required double height,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.image,
         enabled: enabled,
       );

  const CustomSkeleton.pill({
    Key? key,
    double? width,
    double height = 18,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.pill,
         shape: CustomSkeletonShape.pill,
         enabled: enabled,
       );

  const CustomSkeleton.metricCard({
    Key? key,
    double? width,
    double height = 88,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.metricCard,
         enabled: enabled,
       );

  const CustomSkeleton.listItem({
    Key? key,
    double? width,
    double height = 88,
    int lines = 2,
    bool hasAvatar = true,
    bool hasTrailing = false,
    bool showSurface = true,
    bool compact = false,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.listItem,
         lineCount: lines,
         hasLeading: hasAvatar,
         hasTrailing: hasTrailing,
         showSurface: showSurface,
         compact: compact,
         enabled: enabled,
       );

  const CustomSkeleton.transactionCard({
    Key? key,
    double? width,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         variant: CustomSkeletonVariant.transactionCard,
         enabled: enabled,
       );

  const CustomSkeleton.contentCard({
    Key? key,
    double? width,
    double height = 156,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.contentCard,
         enabled: enabled,
       );

  const CustomSkeleton.chart({
    Key? key,
    double? width,
    double height = 220,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.chart,
         enabled: enabled,
       );

  const CustomSkeleton.donut({
    Key? key,
    required double diameter,
    bool enabled = true,
  }) : this(
         key: key,
         width: diameter,
         height: diameter,
         variant: CustomSkeletonVariant.donut,
         enabled: enabled,
       );

  const CustomSkeleton.summary({
    Key? key,
    double? width,
    double height = 44,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         height: height,
         variant: CustomSkeletonVariant.summary,
         enabled: enabled,
       );

  const CustomSkeleton.detail({
    Key? key,
    double? width,
    int items = 2,
    int lines = 3,
    bool enabled = true,
  }) : this(
         key: key,
         width: width,
         variant: CustomSkeletonVariant.detail,
         itemCount: items,
         lineCount: lines,
         enabled: enabled,
       );

  /// One shimmer sweep for a composition built from shared skeleton presets.
  /// Reserved for the shared skeleton renderer, not ordinary feature screens.
  const CustomSkeleton.group({
    Key? key,
    required Widget child,
    bool enabled = true,
  }) : this(
         key: key,
         variant: CustomSkeletonVariant.block,
         enabled: enabled,
         child: child,
       );

  final double? width;
  final double? height;
  final CustomSkeletonShape shape;
  final CustomSkeletonVariant variant;
  final int lineCount;
  final int itemCount;
  final bool hasLeading;
  final bool hasTrailing;
  final bool showSurface;
  final bool compact;
  final bool enabled;
  final Widget? child;

  static bool isInScope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CustomSkeletonScope>() !=
      null;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    if (child != null) {
      return _animate(context, child!, colors);
    }

    return switch (variant) {
      CustomSkeletonVariant.block => _buildBlock(context, colors),
      CustomSkeletonVariant.line => _buildLine(context, colors),
      CustomSkeletonVariant.title => _buildTitle(context, colors),
      CustomSkeletonVariant.value => _buildValue(context, colors),
      CustomSkeletonVariant.paragraph => _buildParagraph(context, colors),
      CustomSkeletonVariant.avatar => _buildAvatar(context, colors),
      CustomSkeletonVariant.logo => _buildLogo(context, colors),
      CustomSkeletonVariant.image => _buildImage(context, colors),
      CustomSkeletonVariant.pill => _buildPill(context, colors),
      CustomSkeletonVariant.metricCard => _buildMetricCard(context, colors),
      CustomSkeletonVariant.listItem => _buildListItem(context, colors),
      CustomSkeletonVariant.transactionCard => _buildTransactionCard(
        context,
        colors,
      ),
      CustomSkeletonVariant.contentCard => _buildContentCard(context, colors),
      CustomSkeletonVariant.chart => _buildChart(context, colors),
      CustomSkeletonVariant.donut => _buildDonut(context, colors),
      CustomSkeletonVariant.summary => _buildSummary(context, colors),
      CustomSkeletonVariant.detail => _buildDetail(context, colors),
    };
  }

  Widget _animate(BuildContext context, Widget content, AppColors colors) {
    if (isInScope(context)) return content;

    final scopedContent = _CustomSkeletonScope(child: content);
    if (!enabled || AppMotion.disabled(context)) return scopedContent;

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return _CustomSkeletonScope(
      child: Shimmer.fromColors(
        baseColor: colors.skeletonBase,
        highlightColor: colors.skeletonHighlight,
        period: AppMotion.shimmer,
        direction: isRtl ? ShimmerDirection.rtl : ShimmerDirection.ltr,
        child: content,
      ),
    );
  }

  Widget _buildBlock(BuildContext context, AppColors colors) => _animate(
    context,
    _shape(colors, width: width, height: height, shape: shape),
    colors,
  );

  Widget _buildLine(BuildContext context, AppColors colors) => _animate(
    context,
    _bar(colors, width: width, height: height ?? 10, radius: AppRadius.full),
    colors,
  );

  Widget _buildTitle(BuildContext context, AppColors colors) => _animate(
    context,
    FractionallySizedBox(
      widthFactor: width == null ? .64 : null,
      alignment: AlignmentDirectional.centerStart,
      child: _bar(colors, width: width, height: height ?? 16),
    ),
    colors,
  );

  Widget _buildValue(BuildContext context, AppColors colors) => _animate(
    context,
    FractionallySizedBox(
      widthFactor: width == null ? .48 : null,
      alignment: AlignmentDirectional.centerStart,
      child: _bar(colors, width: width, height: height ?? 22, radius: 6),
    ),
    colors,
  );

  Widget _buildParagraph(BuildContext context, AppColors colors) {
    final factors = _lineFactors(lineCount);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(lineCount, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == lineCount - 1 ? 0 : 8),
          child: FractionallySizedBox(
            widthFactor: factors[index],
            alignment: AlignmentDirectional.centerStart,
            child: _bar(colors, height: index == 0 ? 11 : 8, radius: 4),
          ),
        );
      }),
    );
    return _animate(context, SizedBox(width: width, child: content), colors);
  }

  Widget _buildAvatar(BuildContext context, AppColors colors) => _animate(
    context,
    _shape(
      colors,
      width: width,
      height: height,
      shape: CustomSkeletonShape.circle,
    ),
    colors,
  );

  Widget _buildLogo(BuildContext context, AppColors colors) => _animate(
    context,
    _shape(colors, width: width, height: height, radius: AppRadius.lg),
    colors,
  );

  Widget _buildImage(BuildContext context, AppColors colors) => _animate(
    context,
    SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.skeletonBase,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: CustomPaint(
          painter: _ImageSkeletonPainter(colors.skeletonHighlight),
        ),
      ),
    ),
    colors,
  );

  Widget _buildPill(BuildContext context, AppColors colors) => _animate(
    context,
    _bar(colors, width: width, height: height ?? 18, radius: AppRadius.full),
    colors,
  );

  Widget _buildMetricCard(BuildContext context, AppColors colors) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FractionallySizedBox(
              widthFactor: .40,
              child: _bar(colors, height: 9, radius: 4),
            ),
            _shape(
              colors,
              width: 22,
              height: 22,
              shape: CustomSkeletonShape.circle,
            ),
          ],
        ),
        const SizedBox(height: 13),
        FractionallySizedBox(
          widthFactor: .62,
          child: _bar(colors, height: 20, radius: 5),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: .36,
          child: _bar(colors, height: 8, radius: 4),
        ),
      ],
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 88,
      child: _surface(
        colors,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _animate(context, content, colors),
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, AppColors colors) {
    final content = Row(
      children: [
        if (hasLeading) ...[
          _shape(
            colors,
            width: compact ? 34 : 42,
            height: compact ? 34 : 42,
            shape: CustomSkeletonShape.circle,
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(lineCount, (index) {
              final factor = index == 0 ? .76 : (index == 1 ? .48 : .32);
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == lineCount - 1 ? 0 : 8,
                ),
                child: FractionallySizedBox(
                  widthFactor: factor,
                  alignment: AlignmentDirectional.centerStart,
                  child: _bar(
                    colors,
                    height: index == 0 ? 12 : 8,
                    radius: index == 0 ? 5 : 4,
                  ),
                ),
              );
            }),
          ),
        ),
        if (hasTrailing) ...[
          const SizedBox(width: 12),
          _bar(colors, width: 46, height: 18, radius: AppRadius.full),
        ],
      ],
    );

    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: 10,
      ),
      child: _animate(context, content, colors),
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 88,
      child: showSurface ? _surface(colors, child: body) : body,
    );
  }

  Widget _buildTransactionCard(BuildContext context, AppColors colors) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _shape(colors, width: 40, height: 40, radius: 12),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _bar(colors, height: 13, radius: 5)),
                  const SizedBox(width: 8),
                  _bar(colors, width: 48, height: 17, radius: AppRadius.full),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _shape(
                    colors,
                    width: 27,
                    height: 27,
                    shape: CustomSkeletonShape.circle,
                  ),
                  const SizedBox(width: 7),
                  Expanded(child: _bar(colors, height: 10, radius: 5)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _bar(colors, width: 76, height: 8, radius: 4),
                  const Spacer(),
                  _bar(colors, width: 48, height: 16, radius: AppRadius.full),
                  const SizedBox(width: 6),
                  _bar(colors, width: 42, height: 16, radius: AppRadius.full),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    final itemSummary = Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: 4),
          _shape(colors, width: 4, height: 24, radius: AppRadius.full),
        ],
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(colors, width: 116, height: 10, radius: 4),
              const SizedBox(height: 7),
              _bar(colors, width: 158, height: 8, radius: 4),
            ],
          ),
        ),
        _shape(
          colors,
          width: 18,
          height: 18,
          shape: CustomSkeletonShape.circle,
        ),
      ],
    );

    final metrics = Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0)
            Container(
              width: 1,
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 9),
              color: colors.outlineVariant.withValues(alpha: .28),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _bar(colors, width: index == 0 ? 42 : 48, height: 7, radius: 4),
                const SizedBox(height: 6),
                _bar(
                  colors,
                  width: index == 2 ? 62 : 42,
                  height: 13,
                  radius: 5,
                ),
              ],
            ),
          ),
        ],
      ],
    );

    final actions = Row(
      children: [
        Expanded(child: _bar(colors, height: 34, radius: 10)),
        const SizedBox(width: 8),
        Expanded(flex: 2, child: _bar(colors, height: 34, radius: 10)),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        const SizedBox(height: 12),
        Divider(height: 1, color: colors.outlineVariant.withValues(alpha: .28)),
        const SizedBox(height: 12),
        itemSummary,
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .26),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: metrics,
          ),
        ),
        const SizedBox(height: 12),
        actions,
      ],
    );

    return SizedBox(
      width: width,
      child: _surface(
        colors,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _animate(context, content, colors),
        ),
      ),
    );
  }

  Widget _buildContentCard(BuildContext context, AppColors colors) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _shape(
            colors,
            width: double.infinity,
            shape: CustomSkeletonShape.rounded,
            radius: AppRadius.md,
          ),
        ),
        const SizedBox(height: 10),
        FractionallySizedBox(
          widthFactor: .72,
          child: _bar(colors, height: 11, radius: 5),
        ),
        const SizedBox(height: 7),
        FractionallySizedBox(
          widthFactor: .46,
          child: _bar(colors, height: 8, radius: 4),
        ),
      ],
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 156,
      child: _surface(
        colors,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: _animate(context, content, colors),
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, AppColors colors) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 220,
      child: _animate(
        context,
        CustomPaint(
          painter: _ChartSkeletonPainter(colors.skeletonBase),
          child: const SizedBox.expand(),
        ),
        colors,
      ),
    );
  }

  Widget _buildDonut(BuildContext context, AppColors colors) => _animate(
    context,
    SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _DonutSkeletonPainter(colors.skeletonBase)),
    ),
    colors,
  );

  Widget _buildSummary(BuildContext context, AppColors colors) {
    final content = Row(
      children: [
        _shape(
          colors,
          width: 28,
          height: 28,
          shape: CustomSkeletonShape.circle,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: .58,
                child: _bar(colors, height: 10, radius: 4),
              ),
              const SizedBox(height: 7),
              FractionallySizedBox(
                widthFactor: .34,
                child: _bar(colors, height: 8, radius: 4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _bar(colors, width: 52, height: 16, radius: AppRadius.full),
      ],
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 44,
      child: _animate(context, content, colors),
    );
  }

  Widget _buildDetail(BuildContext context, AppColors colors) {
    final factors = _lineFactors(lineCount);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FractionallySizedBox(
          widthFactor: .44,
          alignment: AlignmentDirectional.centerStart,
          child: _bar(colors, height: 18, radius: 5),
        ),
        const SizedBox(height: 14),
        _shape(
          colors,
          width: double.infinity,
          height: 92,
          radius: AppRadius.md,
        ),
        const SizedBox(height: 14),
        ...List.generate(itemCount, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: index == itemCount - 1 ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: factors[index % factors.length],
                  child: _bar(colors, height: 10, radius: 4),
                ),
                const SizedBox(height: 7),
                FractionallySizedBox(
                  widthFactor: .42,
                  child: _bar(colors, height: 8, radius: 4),
                ),
              ],
            ),
          );
        }),
      ],
    );

    return SizedBox(
      width: width ?? double.infinity,
      child: _surface(
        colors,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _animate(context, content, colors),
        ),
      ),
    );
  }

  Widget _surface(AppColors colors, {required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .24)),
      ),
      child: child,
    );
  }

  Widget _bar(
    AppColors colors, {
    double? width,
    required double height,
    double radius = 6,
  }) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.skeletonBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget _shape(
    AppColors colors, {
    double? width,
    double? height,
    CustomSkeletonShape shape = CustomSkeletonShape.rounded,
    double? radius,
  }) {
    final borderRadius = switch (shape) {
      CustomSkeletonShape.rounded => BorderRadius.circular(
        radius ?? AppRadius.md,
      ),
      CustomSkeletonShape.square => BorderRadius.zero,
      CustomSkeletonShape.circle ||
      CustomSkeletonShape.pill => BorderRadius.circular(AppRadius.full),
    };

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.skeletonBase,
          borderRadius: borderRadius,
        ),
      ),
    );
  }

  List<double> _lineFactors(int count) {
    const pattern = [.86, .62, .74, .48, .68, .40];
    return List.generate(count, (index) => pattern[index % pattern.length]);
  }
}

class _CustomSkeletonScope extends InheritedWidget {
  const _CustomSkeletonScope({required super.child});

  @override
  bool updateShouldNotify(_CustomSkeletonScope oldWidget) => false;
}

class _ImageSkeletonPainter extends CustomPainter {
  const _ImageSkeletonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color.withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color.withValues(alpha: .48);
    final center = Offset(size.width / 2, size.height / 2);
    final iconWidth = math.min(size.width, size.height) * .34;
    final iconHeight = iconWidth * .72;
    final left = center.dx - iconWidth / 2;
    final top = center.dy - iconHeight / 2;

    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, iconWidth, iconHeight),
      const Radius.circular(4),
    );
    canvas.drawRRect(frame, stroke);
    final mountain = Path()
      ..moveTo(left + iconWidth * .12, top + iconHeight * .82)
      ..lineTo(left + iconWidth * .40, top + iconHeight * .48)
      ..lineTo(left + iconWidth * .57, top + iconHeight * .65)
      ..lineTo(left + iconWidth * .72, top + iconHeight * .34)
      ..lineTo(left + iconWidth * .90, top + iconHeight * .82)
      ..close();
    canvas.drawPath(mountain, fill);
  }

  @override
  bool shouldRepaint(_ImageSkeletonPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ChartSkeletonPainter extends CustomPainter {
  const _ChartSkeletonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = color.withValues(alpha: .32)
      ..strokeWidth = 1;
    for (var index = 1; index <= 4; index++) {
      final y = size.height * index / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path()
      ..moveTo(0, size.height * .78)
      ..cubicTo(
        size.width * .16,
        size.height * .68,
        size.width * .22,
        size.height * .42,
        size.width * .36,
        size.height * .54,
      )
      ..cubicTo(
        size.width * .51,
        size.height * .68,
        size.width * .62,
        size.height * .22,
        size.width * .76,
        size.height * .36,
      )
      ..cubicTo(
        size.width * .84,
        size.height * .43,
        size.width * .91,
        size.height * .20,
        size.width,
        size.height * .16,
      );
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final nodes = [
      Offset(size.width * .36, size.height * .54),
      Offset(size.width * .76, size.height * .36),
      Offset(size.width, size.height * .16),
    ];
    final nodePaint = Paint()..color = color;
    for (final point in nodes) {
      canvas.drawCircle(point, 3.5, nodePaint);
    }
  }

  @override
  bool shouldRepaint(_ChartSkeletonPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DonutSkeletonPainter extends CustomPainter {
  const _DonutSkeletonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = side * .39;
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 1.72,
      false,
      ringPaint,
    );
    final secondaryPaint = Paint()
      ..color = color.withValues(alpha: .58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * .30,
      math.pi * .35,
      false,
      secondaryPaint,
    );
  }

  @override
  bool shouldRepaint(_DonutSkeletonPainter oldDelegate) =>
      oldDelegate.color != color;
}
