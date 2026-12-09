import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/about_developer/domain/entities/developer_profile_entity.dart';
import 'package:netsales/features/about_developer/presentation/mappers/developer_profile_icon_mapper.dart';

void main() {
  test('every domain icon identifier maps to a Flutter icon', () {
    for (final icon in DeveloperProfileIcon.values) {
      expect(
        DeveloperProfileIconMapper.toIconData(icon),
        isA<IconData>(),
      );
    }
  });

  test('retains the expected icon for each developer profile symbol', () {
    expect(
      DeveloperProfileIconMapper.toIconData(DeveloperProfileIcon.verified),
      Icons.verified_outlined,
    );
    expect(
      DeveloperProfileIconMapper.toIconData(DeveloperProfileIcon.supportAgent),
      Icons.support_agent_rounded,
    );
    expect(
      DeveloperProfileIconMapper.toIconData(DeveloperProfileIcon.copyright),
      Icons.copyright_rounded,
    );
  });
}
