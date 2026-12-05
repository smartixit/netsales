import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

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
    this.minItemWidth = 80,
    this.maxItemWidth = 120,
    this.mainAxisSpacing = 12,
    this.crossAxisSpacing = 12,
    this.padding = EdgeInsets.zero,
    this.childAspectRatio = 1,
    this.mainAxisExtent = 104,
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
  /// The grid uses this value to avoid excessively wide cells. Set it to null
  /// to let items grow up to the limit imposed by [minItemWidth].
  final double? maxItemWidth;

  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final EdgeInsetsGeometry padding;

  /// Used when [mainAxisExtent] is not supplied.
  final double childAspectRatio;

  /// Fixed tile height. Defaults to a compact 104 logical pixels; set null to
  /// size cells from [childAspectRatio] instead.
  final double? mainAxisExtent;

  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final bool? primary;
  final bool reverse;
  final ScrollCacheExtent? cacheExtent;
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
        final usableWidth = (availableWidth - resolvedPadding.horizontal).clamp(
          0.0,
          double.infinity,
        );

        final maximumColumnCount =
            ((usableWidth + crossAxisSpacing) /
                    (minItemWidth + crossAxisSpacing))
                .floor()
                .clamp(1, items.length)
                .toInt();

        final preferredColumnCount = maxItemWidth == null
            ? maximumColumnCount
            : ((usableWidth + crossAxisSpacing) /
                      (maxItemWidth! + crossAxisSpacing))
                  .ceil()
                  .clamp(1, maximumColumnCount)
                  .toInt();
        final gridContentWidth = maxItemWidth == null
            ? usableWidth.toDouble()
            : (preferredColumnCount * maxItemWidth! +
                      (preferredColumnCount - 1) * crossAxisSpacing)
                  .clamp(0.0, usableWidth)
                  .toDouble();
        final gridWidth = gridContentWidth + resolvedPadding.horizontal;

        return Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: gridWidth,
            child: GridView.builder(
              padding: padding,
              controller: controller,
              primary: primary,
              physics: physics,
              shrinkWrap: shrinkWrap,
              reverse: reverse,
              scrollCacheExtent: cacheExtent,
              clipBehavior: clipBehavior,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: preferredColumnCount,
                mainAxisSpacing: mainAxisSpacing,
                crossAxisSpacing: crossAxisSpacing,
                childAspectRatio: childAspectRatio,
                mainAxisExtent: mainAxisExtent,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                if (maxItemWidth == null) {
                  return itemBuilder(context, items[index], index);
                }

                return Align(
                  alignment: Alignment.topCenter,
                  child: LayoutBuilder(
                    builder: (context, itemConstraints) {
                      final itemWidth = itemConstraints.maxWidth < maxItemWidth!
                          ? itemConstraints.maxWidth
                          : maxItemWidth!;
                      return SizedBox(
                        width: itemWidth,
                        child: itemBuilder(context, items[index], index),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
