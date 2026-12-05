import 'package:flutter/material.dart';

/// A width-aware grid that can lay out any widget without knowing its type.
///
/// The column count is calculated from the grid's actual available cross-axis
/// width, so the widget also adapts when placed inside dialogs, sheets,
/// side panels, or constrained columns.
class CustomGridView<T> extends StatelessWidget {
  const CustomGridView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.minItemWidth = 148,
    this.maxItemWidth = 240,
    this.mainAxisSpacing = 12,
    this.crossAxisSpacing = 12,
    this.padding = EdgeInsets.zero,
    this.childAspectRatio = 1,
    this.mainAxisExtent,
    this.shrinkWrap = false,
    this.physics,
    this.controller,
    this.primary,
    this.reverse = false,
    this.cacheExtent,
    this.clipBehavior = Clip.hardEdge,
    this.emptyBuilder,
  }) : assert(minItemWidth > 0),
       assert(maxItemWidth == null || maxItemWidth > 0),
       assert(maxItemWidth == null || maxItemWidth >= minItemWidth),
       assert(mainAxisSpacing >= 0),
       assert(crossAxisSpacing >= 0),
       assert(childAspectRatio > 0),
       assert(mainAxisExtent == null || mainAxisExtent > 0);

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Smallest preferred width for a grid item, in logical pixels.
  final double minItemWidth;

  /// Largest preferred width for a grid item, in logical pixels.
  ///
  /// When the available width would make items wider than this value, the
  /// grid adds columns rather than stretching the items.
  final double? maxItemWidth;

  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final EdgeInsetsGeometry padding;

  /// Used when [mainAxisExtent] is not supplied.
  final double childAspectRatio;

  /// Optional fixed main-axis extent. Leave null to size cells by aspect ratio.
  final double? mainAxisExtent;

  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final bool? primary;
  final bool reverse;
  final double? cacheExtent;
  final Clip clipBehavior;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return emptyBuilder?.call(context) ?? const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final resolvedPadding = padding.resolve(Directionality.of(context));
        final usableWidth = (availableWidth - resolvedPadding.horizontal)
            .clamp(0.0, double.infinity);

        final columnsByMinimum = ((usableWidth + crossAxisSpacing) /
                (minItemWidth + crossAxisSpacing))
            .floor()
            .clamp(1, items.length)
            .toInt();

        final columnsByMaximum = maxItemWidth == null
            ? 1
            : ((usableWidth + crossAxisSpacing) /
                    (maxItemWidth! + crossAxisSpacing))
                .ceil()
                .clamp(1, items.length)
                .toInt();

        final columnCount = columnsByMinimum > columnsByMaximum
            ? columnsByMinimum
            : columnsByMaximum;

        return GridView.builder(
          padding: padding,
          controller: controller,
          primary: primary,
          physics: physics,
          shrinkWrap: shrinkWrap,
          reverse: reverse,
          cacheExtent: cacheExtent,
          clipBehavior: clipBehavior,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            mainAxisSpacing: mainAxisSpacing,
            crossAxisSpacing: crossAxisSpacing,
            childAspectRatio: childAspectRatio,
            mainAxisExtent: mainAxisExtent,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) =>
              itemBuilder(context, items[index], index),
        );
      },
    );
  }
}
