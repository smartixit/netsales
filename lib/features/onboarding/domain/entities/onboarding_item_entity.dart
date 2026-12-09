
enum OnboardingIcon { network, storefront, analytics }

/// كيان بيانات شريحة التعريف في جولة البداية
class OnboardingItemEntity {
  final String title;
  final String description;
  final String badge;
  final OnboardingIcon icon;
  final String? animationAsset;
  final String? imageAsset;

  const OnboardingItemEntity({
    required this.title,
    required this.description,
    required this.badge,
    required this.icon,
    this.animationAsset,
    this.imageAsset,
  });
}
