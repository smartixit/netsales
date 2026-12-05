import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_gradients.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// Marks a page widget that owns its own scroll viewport.
///
/// When [CustomAppScaffold.applyDefaultContentPadding] is enabled, the
/// scaffold passes its resolved insets to this widget instead of wrapping it
/// in another [SingleChildScrollView].
abstract interface class CustomScaffoldScrollable {}

/// Carries the scaffold-resolved page insets to a scaffold-managed scroll view.
class CustomScaffoldManagedPadding extends InheritedWidget {
  const CustomScaffoldManagedPadding({
    super.key,
    required this.padding,
    required super.child,
  });

  final EdgeInsetsGeometry padding;

  static EdgeInsetsGeometry? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<CustomScaffoldManagedPadding>()
        ?.padding;
  }

  @override
  bool updateShouldNotify(CustomScaffoldManagedPadding oldWidget) {
    return padding != oldWidget.padding;
  }
}


/// الهيكل القياسي الموحد لكافة شاشات نظام NetSales (CustomAppScaffold)
///
/// يعالج المشكلات البصرية ويزيل تكرار الأكواد:
/// 1. مظهر Edge-to-Edge: امتداد الخلفية الشبكية [surfaceMesh] خلف الـ AppBar لمنع أي حد قاطع عند التمرير.
/// 2. تأثير زجاجي بلوري (Frosted Glass Blur): تلاشٍ ناعم للبطاقات والمحتوى عند انزلاقه خلف زر الرجوع.
/// 3. زر الرجوع الموحد: اعتماد [CustomButton.icon] بالمقاسات القياسية المعتمدة في AGENTS.md.
/// 4. شريط العنوان التلقائي: بناء ترويسة العنوان والعنوان الفرعي والأزرار الجانبية دون الحاجة لـ AppBar يدوي.
/// 5. التجاوب الفوري: دعم [maxWidth] المدمج لتقييد العرض في الشاشات الكبيرة تلقائياً.
class CustomAppScaffold extends StatelessWidget {
  const CustomAppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.appBarTitle,
    this.appBarSubtitle,
    this.appBarTitleWidget,
    this.appBarBg,
    this.centerTitle = true,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.actions,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.useSurfaceMesh = true,
    this.backgroundGradient,
    this.extendBody = false,
    this.extendBodyBehindAppBar,
    this.enableGlassAppBar = true,
    this.safeArea = true,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
    this.maxWidth,
    this.contentPadding,
    this.applyDefaultContentPadding = false,
    this.embedded = false,
    this.resizeToAvoidBottomInset,
  });

  /// محتوى الشاشة الأساسي
  final Widget body;

  /// كائن AppBar مخصص بالكامل (في حال رغبة الشاشة بتجاوز البناء التلقائي)
  final PreferredSizeWidget? appBar;

  /// عنوان الشاشة النصي في شريط العنوان
  final String? appBarTitle;

  /// العنوان الفرعي التوضيحي أسفل العنوان الأساسي
  final String? appBarSubtitle;

  /// ودجت عنوان مخصص
  final Widget? appBarTitleWidget;

  /// لون خلفية الـ AppBar (افتراضياً شفاف تماماً)
  final Color? appBarBg;

  /// توسيط العنوان
  final bool? centerTitle;

  /// إظهار زر الرجوع القياسي الموحد
  final bool showBackButton;

  /// إجراء مخصص عند الضغط على زر الرجوع (افتراضياً Get.back)
  final VoidCallback? onBackPressed;

  /// ودجت leading مخصص بالكامل
  final Widget? leading;

  /// قائمة أزرار وإجراءات الـ AppBar في الطرف الآخر
  final List<Widget>? actions;

  /// الشريط السفلي
  final Widget? bottomNavigationBar;

  /// الزر العائم
  final Widget? floatingActionButton;

  /// موضع الزر العائم
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// لون خلفية الشاشة (عند عدم استخدام التدرجات)
  final Color? backgroundColor;

  /// تفعيل تدرج surfaceMesh السيادي لكامل خلفية الشاشة Edge-to-Edge
  final bool useSurfaceMesh;

  /// تدرج خلفية مخصص
  final Gradient? backgroundGradient;

  /// امتداد المحتوى لأسفل الشاشة خلف الشريط السفلي العائم (Floating Bottom Bar)
  final bool extendBody;

  /// امتداد المحتوى خلف شريط الـ AppBar لمنع أي حد قاطع
  final bool? extendBodyBehindAppBar;

  /// تفعيل التأثير البلوري الزجاجي الناعم خلف الـ AppBar عند تمرير المحتوى تحته
  final bool enableGlassAppBar;

  /// تفعيل SafeArea حول المحتوى
  final bool safeArea;
  final bool safeAreaTop;
  final bool safeAreaBottom;

  /// أقصى اتساع للمحتوى (مثل AppBreakpoints.maxFormWidth)
  final double? maxWidth;

  /// حواشي مخصصة للمحتوى، ولها الأولوية على الحواشي الافتراضية.
  final EdgeInsetsGeometry? contentPadding;

  /// تطبيق حواشي الصفحة القياسية وإدارة تمرير محتواها مركزياً.
  ///
  /// عند التفعيل، يدير Scaffold الحواشي المركزية للصفحة:
  /// - محتوى الصناديق العادي يُلف داخل SingleChildScrollView.
  /// - المحتوى الذي يطبق [CustomScaffoldScrollable] يتلقى الحواشي عبر
  ///   [CustomScaffoldManagedPadding] ويظل مالك منفذ التمرير الخاص به.
  /// يمنع ذلك إنشاء ScrollView متداخل مع الحفاظ على موضع المحتوى تحت AppBar.
  /// تبقى [contentPadding] المخصصة ذات أولوية كاملة.
  final bool applyDefaultContentPadding;

  /// يحدد أن الصفحة تعمل داخل مساحة عمل ذات AppBar وشريط سفلي عائم.
  final bool embedded;

  /// تجنب صعود لوحة المفاتيح
  final bool? resizeToAvoidBottomInset;

  /// دالة مساعدة لحساب ارتفاع شريط الحالة + الـ AppBar بدقة لضبط بداية التمرير
  static double topBarHeight(BuildContext context) {
    return MediaQuery.paddingOf(context).top + kToolbarHeight;
  }

  /// الحواشي القياسية المشتركة بين الصفحات العادية والصفحات القابلة للتحديث.
  static EdgeInsets resolveDefaultContentPadding(
    BuildContext context, {
    bool embedded = false,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final overlaysWorkspaceBars =
        embedded && AppBreakpoints.usesBottomBar(context);
    final topPadding = overlaysWorkspaceBars
        ? mediaQuery.padding.top + AppSpacing.md
        : AppSpacing.md;
    final bottomPadding = overlaysWorkspaceBars
        ? 115.h + mediaQuery.padding.bottom
        : mediaQuery.padding.bottom + AppSpacing.xl;
    final horizontalPadding = AppBreakpoints.screenMargin(context);

    return EdgeInsets.fromLTRB(
      horizontalPadding,
      topPadding,
      horizontalPadding,
      bottomPadding,
    );
  }

  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    if (appBar != null) return appBar;

    final hasTitle =
        appBarTitle != null ||
        appBarSubtitle != null ||
        appBarTitleWidget != null;
    final hasLeading =
        leading != null || showBackButton || onBackPressed != null;
    final hasActions = actions != null && actions!.isNotEmpty;

    if (!hasTitle && !hasLeading && !hasActions) {
      return null;
    }

    final colors = context.colors;

    // بناء زر الرجوع الموحد طبقاً لـ AGENTS.md
    Widget? leadingWidget = leading;
    if (leadingWidget == null && (showBackButton || onBackPressed != null)) {
      leadingWidget = Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: CustomButton.icon(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'رجوع',
          iconSize: 18.r,
          dimension: 40.r,
          foregroundColor: colors.onSurface,
          backgroundColor: Colors.transparent,
          onPressed: onBackPressed ?? () => Get.back<void>(),
        ),
      );
    }

    // بناء العنوان والعنوان الفرعي
    Widget? titleWidget = appBarTitleWidget;
    if (titleWidget == null && appBarTitle != null) {
      if (appBarSubtitle != null) {
        titleWidget = Column(
          crossAxisAlignment: (centerTitle ?? false)
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              appBarTitle!,
              style: AppTypography.titleLarge.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              appBarSubtitle!,
              style: AppTypography.labelSmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        );
      } else {
        titleWidget = Text(
          appBarTitle!,
          style: AppTypography.titleMedium.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        );
      }
    }

    // شريط الـ AppBar الانسيابي الخالي من أي خطوط قاطعة
    return AppBar(
      title: titleWidget,
      centerTitle: centerTitle ?? (appBarSubtitle == null),
      backgroundColor: appBarBg ?? Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 60.w,
      leading: leadingWidget,
      flexibleSpace: enableGlassAppBar
          ? _GlassAppBarBackground(
              backgroundColor: (appBarBg ?? colors.surface).withValues(
                alpha: 0.82,
              ),
            )
          : null,
      actions: hasActions ? [...actions!, AppSpacing.hXs] : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveGradient =
        backgroundGradient ??
        (useSurfaceMesh ? AppGradients.surfaceMesh(context) : null);

    final builtAppBar = _buildAppBar(context);

    // يبقى جسم الصفحة خلف شريط العنوان الشفاف حتى يتمكن BackdropFilter
    // من التقاط المحتوى وتمويهه، بصرف النظر عن طريقة رسم الخلفية أو حواشي المحتوى.
    // الشريط المخصص بالكامل يظل تحت تحكم المستهلك، ويمكن تجاوز السلوك صراحةً
    // عبر extendBodyBehindAppBar.
    final hasTransparentGeneratedAppBar =
        appBar == null &&
        builtAppBar != null &&
        (appBarBg == null || appBarBg == Colors.transparent);
    final effectiveExtend =
        extendBodyBehindAppBar ?? hasTransparentGeneratedAppBar;

    Widget content = body;

    if (contentPadding != null) {
      content = Padding(padding: contentPadding!, child: content);
    }

    if (applyDefaultContentPadding && contentPadding == null) {
      final scrollableContent = content;
      content = Builder(
        builder: (insetContext) {
          final mediaQuery = MediaQuery.of(insetContext);
          final defaultPadding = resolveDefaultContentPadding(
            insetContext,
            embedded: embedded,
          );
          final appBarClearance = effectiveExtend && builtAppBar != null
              ? mediaQuery.padding.top + builtAppBar.preferredSize.height
              : 0.0;

          // The scaffold owns the page scroll viewport so its leading inset
          // scrolls away with the content instead of pushing the viewport
          // below the AppBar. This keeps the content clear on first paint and
          // lets it pass behind the glass surface while scrolling.
          // final defaultTopSpacing =
          //     embedded && AppBreakpoints.usesBottomBar(insetContext)
          //     ? defaultPadding.top - mediaQuery.padding.top
          //     : defaultPadding.top;
          final topContentPadding = appBarClearance == 0
              ? defaultPadding.top
              : AppSpacing.appBarHeight + AppSpacing.md;
          final scrollPadding = defaultPadding.copyWith(top: topContentPadding);

          if (scrollableContent is CustomScaffoldScrollable) {
            final managedScrollable = CustomScaffoldManagedPadding(
              padding: scrollPadding,
              child: scrollableContent,
            );
            if (maxWidth == null) return managedScrollable;
            return ResponsiveContentWrapper(
              maxWidth: maxWidth!,
              alignment: Alignment.topCenter,
              padding: EdgeInsets.zero,
              child: managedScrollable,
            );
          }

          final scrollableBody = SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: scrollPadding,
            child: scrollableContent,
          );
          if (maxWidth == null) return scrollableBody;
          return ResponsiveContentWrapper(
            maxWidth: maxWidth!,
            alignment: Alignment.topCenter,
            padding: EdgeInsets.zero,
            child: scrollableBody,
          );
        },
      );
    } else if (maxWidth != null) {
      content = ResponsiveContentWrapper(
        maxWidth: maxWidth!,
        alignment: Alignment.topCenter,
        padding: EdgeInsets.zero,
        child: content,
      );
    }

    if (safeArea) {
      content = SafeArea(
        top: effectiveExtend && builtAppBar != null ? false : safeAreaTop,
        bottom: safeAreaBottom,
        child: content,
      );
    }

    final scaffold = Scaffold(
      backgroundColor: effectiveGradient != null
          ? Colors.transparent
          : (backgroundColor ?? colors.surface),
      appBar: builtAppBar,
      extendBodyBehindAppBar: effectiveExtend,
      extendBody: extendBody,
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );

    // إذا وُجد تدرج شبكي، يُغلف الشاشة بالكامل من الحافة العليا للحافة السفلى
    if (effectiveGradient != null) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: effectiveGradient),
        child: scaffold,
      );
    }

    return scaffold;
  }
}

/// ودجت لإدارة خلفية الـ AppBar الزجاجية بذكاء
///
/// يمنع تشويش وخرابيش البكسلات الناتجة عن تعارض [BackdropFilter] مع طبقات GPU
/// والـ Shimmer أثناء حركة الانتقال بين الشاشات (Route Transition Animation).
class _GlassAppBarBackground extends StatefulWidget {
  final Color backgroundColor;

  const _GlassAppBarBackground({required this.backgroundColor});

  @override
  State<_GlassAppBarBackground> createState() => _GlassAppBarBackgroundState();
}

class _GlassAppBarBackgroundState extends State<_GlassAppBarBackground> {
  Animation<double>? _routeAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    final anim = modalRoute?.animation;
    if (anim != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onAnimationStatusChanged);
      _routeAnimation = anim;
      _routeAnimation?.addStatusListener(_onAnimationStatusChanged);
    }
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onAnimationStatusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRouteAnimating =
        _routeAnimation != null && !_routeAnimation!.isCompleted;

    // أثناء انتقال الشاشة (أول 300ms)، نعتمد تدرج glassOverlay الزجاجي الناعم
    // لتجنب تشويش وخرابيش الـ GPU Framebuffer في BackdropFilter أثناء حركة الطبقة.
    if (isRouteAnimating) {
      return Container(
        decoration: BoxDecoration(gradient: AppGradients.glassOverlay(context)),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(color: widget.backgroundColor),
      ),
    );
  }
}
