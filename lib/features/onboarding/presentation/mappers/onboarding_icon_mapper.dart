import 'package:flutter/material.dart';
import 'package:netsales/features/onboarding/domain/entities/onboarding_item_entity.dart';

/// Resolves onboarding icon identifiers into Flutter presentation icons.
abstract final class OnboardingIconMapper {
  static IconData toIconData(OnboardingIcon icon) => switch (icon) {
    OnboardingIcon.network => Icons.hub_rounded,
    OnboardingIcon.storefront => Icons.storefront_rounded,
    OnboardingIcon.analytics => Icons.analytics_rounded,
  };
}
