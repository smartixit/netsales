import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('commercial widgets do not declare private helper methods', () {
    final directory = Directory('lib/features/commercial/presentation/widgets');
    final helper = RegExp(
      r'^\s*(?:Future<[^>]+>|Future<void>|void|bool|int|String|Widget|List<[^>]+>|Map<[^>]+>)\s+_\w+\s*\(',
      multiLine: true,
    );
    final violations = <String>[];

    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (helper.hasMatch(entity.readAsStringSync())) {
        violations.add(entity.path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Move reusable behavior out of widgets into a presentation flow or service.',
    );
  });

  test('commercial directory controllers expose data and actions, not widget factories', () {
    final paths = [
      'lib/features/commercial/presentation/controllers/base_commercial_directory_controller.dart',
      'lib/features/commercial/presentation/controllers/network_commercial_directory_controller.dart',
      'lib/features/commercial/presentation/controllers/pos_commercial_directory_controller.dart',
    ];
    final violations = <String>[];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      if (RegExp(r'\bBuildContext\b|\bWidget\??\s+(?:get|build)')
              .hasMatch(source) ||
          source.contains('CustomKpiCardData') ||
          source.contains('buildKpiCards') ||
          source.contains('buildCardActions') ||
          source.contains('buildExtraFilters')) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Commercial controllers must not construct or return presentation widgets.',
    );
  });

  test(
    'relationship lifecycle controller does not build dialogs or form widgets',
    () {
      final source = File(
        'lib/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart',
      ).readAsStringSync();

      expect(source, isNot(contains('CustomDialog')));
      expect(source, isNot(contains('CustomDropdown')));
      expect(source, isNot(contains('CustomTextField')));
      expect(source, isNot(contains('openDiscountEditor')));
      expect(source, isNot(contains('openDraftEditor')));
    },
  );

  test('commercial uses one shared action bar for Network and POS', () {
    expect(
      File(
        'lib/features/commercial/presentation/widgets/commercial_partner_action_bar.dart',
      ).existsSync(),
      isTrue,
    );
    expect(
      File(
        'lib/features/commercial/presentation/widgets/commercial_partner_card_network_actions.dart',
      ).existsSync(),
      isFalse,
    );
    expect(
      File(
        'lib/features/commercial/presentation/widgets/commercial_partner_card_pos_actions.dart',
      ).existsSync(),
      isFalse,
    );
  });

  test('Network and POS detail screens remain composition-only and use scaffold-managed padding', () {
    const screenPaths = [
      'lib/features/commercial/presentation/screens/network_details_screen.dart',
      'lib/features/commercial/presentation/screens/pos_details_screen.dart',
    ];

    for (final path in screenPaths) {
      final source = File(path).readAsStringSync();

      expect(source, contains('extends GetView<'));
      expect(source, contains('CustomAppScaffold('));
      expect(source, contains('applyDefaultContentPadding: true'));
      expect(source, contains('body: CustomRefreshablePage('));
      expect(source, contains('child: Obx('));
      expect(source, isNot(contains('AppRoutes.')));
      expect(source, isNot(contains('UrlLauncherService')));
      expect(source, isNot(contains('PermissionService')));
      expect(source, isNot(contains('CommercialEntityEditFlow')));
      expect(source, isNot(contains('CustomDialog')));
      expect(
        RegExp(
          r'\bclass\s+_[A-Za-z0-9_]+\s+extends\s+(?:StatelessWidget|StatefulWidget)',
        ).hasMatch(source),
        isFalse,
        reason: '$path must not declare private embedded widgets.',
      );
    }
  });

  test('commercial widgets do not use raw Material action buttons', () {
    final directory = Directory('lib/features/commercial/presentation/widgets');
    final forbidden = RegExp(
      r'\b(?:TextButton|ElevatedButton|OutlinedButton|IconButton|FloatingActionButton)\s*\(',
    );
    final violations = <String>[];

    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (forbidden.hasMatch(entity.readAsStringSync())) {
        violations.add(entity.path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Use the shared button components from lib/widgets.',
    );
  });
}
