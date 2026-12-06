import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/widgets/inputs/custom_context_option.dart';

/// Converts server-authorized POS links into the shared context picker options.
abstract final class OperationalReportScopeOptionMapper {
  static List<CustomContextOption> map({
    required List<NetworkPosLinkEntity> links,
    required bool isRequired,
    required int? selectedId,
    required Future<void> Function(int? posId) onSelect,
  }) {
    return [
      if (!isRequired)
        CustomContextOption(
          id: 0,
          name: 'جميع نقاط البيع',
          detail: 'عرض النتائج على مستوى الشبكة بالكامل',
          initial: 'ك',
          selected: selectedId == null,
          onTap: () {
            onSelect(null);
          },
        ),
      for (final link in links)
        CustomContextOption(
          id: link.posId,
          name: link.displayPosName,
          detail: link.pos?.posAddress ?? 'نقطة بيع مرتبطة بالشبكة',
          logoUrl: link.pos?.posProfileLogoUrl,
          initial: TextFormatter.avatarInitial(
            link.displayPosName,
            fallback: 'ن',
          ),
          selected: link.posId == selectedId,
          onTap: () {
            onSelect(link.posId);
          },
        ),
    ];
  }
}
