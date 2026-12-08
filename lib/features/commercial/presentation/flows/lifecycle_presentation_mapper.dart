import 'package:flutter/material.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';

/// Maps lifecycle semantic states and event types to UI icons and theme colors.
abstract final class LifecyclePresentationMapper {
  static IconData eventIcon(String type) {
    if (type.startsWith('AGREEMENT')) {
      return Icons.description_outlined;
    }
    if (type.startsWith('DISCOUNT')) {
      return Icons.local_offer_outlined;
    }
    if (type.contains('ARCHIVED')) {
      return Icons.archive_outlined;
    }
    if (type.contains('RESTORED')) {
      return Icons.restore_rounded;
    }
    if (type.contains('ACTIVATED')) {
      return Icons.verified_outlined;
    }
    if (type.contains('DEACTIVATED') || type.contains('TERMINATED')) {
      return Icons.block_outlined;
    }
    return Icons.handshake_outlined;
  }

  static Color toneColor(BuildContext context, SemanticTone tone) {
    final colors = context.colors;
    return switch (tone) {
      SemanticTone.success => colors.success,
      SemanticTone.danger => colors.error,
      SemanticTone.warning => colors.warning,
      SemanticTone.info => colors.info,
      SemanticTone.neutral => colors.onSurfaceVariant,
      SemanticTone.primary => colors.primary,
    };
  }
}
