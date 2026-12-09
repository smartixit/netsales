import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/onboarding/domain/entities/onboarding_item_entity.dart';
import 'package:netsales/features/onboarding/presentation/mappers/onboarding_icon_mapper.dart';

void main() {
  test(
    'maps each onboarding icon identifier to its original presentation icon',
    () {
      expect(
        OnboardingIconMapper.toIconData(OnboardingIcon.network),
        Icons.hub_rounded,
      );
      expect(
        OnboardingIconMapper.toIconData(OnboardingIcon.storefront),
        Icons.storefront_rounded,
      );
      expect(
        OnboardingIconMapper.toIconData(OnboardingIcon.analytics),
        Icons.analytics_rounded,
      );
    },
  );
}
