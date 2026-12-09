import 'package:flutter/material.dart';
import 'package:netsales/features/about_developer/domain/entities/developer_profile_entity.dart';

/// Resolves domain icon identifiers into Flutter presentation icons.
abstract final class DeveloperProfileIconMapper {
  static IconData toIconData(DeveloperProfileIcon icon) => switch (icon) {
    DeveloperProfileIcon.verified => Icons.verified_outlined,
    DeveloperProfileIcon.hub => Icons.hub_outlined,
    DeveloperProfileIcon.speed => Icons.speed_rounded,
    DeveloperProfileIcon.phoneAndroid => Icons.phone_android_rounded,
    DeveloperProfileIcon.description => Icons.description_outlined,
    DeveloperProfileIcon.notificationsActive =>
      Icons.notifications_active_outlined,
    DeveloperProfileIcon.shield => Icons.shield_outlined,
    DeveloperProfileIcon.supportAgent => Icons.support_agent_rounded,
    DeveloperProfileIcon.autoAwesome => Icons.auto_awesome_outlined,
    DeveloperProfileIcon.lock => Icons.lock_outline_rounded,
    DeveloperProfileIcon.visibility => Icons.visibility_outlined,
    DeveloperProfileIcon.groups => Icons.groups_outlined,
    DeveloperProfileIcon.verifiedUser => Icons.verified_user_outlined,
    DeveloperProfileIcon.gavel => Icons.gavel_rounded,
    DeveloperProfileIcon.accountCircle => Icons.account_circle_outlined,
    DeveloperProfileIcon.copyright => Icons.copyright_rounded,
    DeveloperProfileIcon.layers => Icons.layers_outlined,
  };
}
