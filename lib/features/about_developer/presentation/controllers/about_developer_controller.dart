import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/package_info_service.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/about_developer/domain/entities/developer_profile_entity.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_qr_card_sheet.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class AboutDeveloperController extends GetxController {
  AboutDeveloperController({
    PackageInfoService? packageInfoService,
    this.profile = DeveloperProfileEntity.smartix,
  }) : _packageInfo = packageInfoService ?? PackageInfoService.to;

  final PackageInfoService _packageInfo;
  final DeveloperProfileEntity profile;

  static const int copyrightStartYear = 2026;

  final selectedTabIndex = 0.obs;

  String get copyrightYears => formatCopyrightYears();

  String formatCopyrightYears({DateTime? now}) {
    final currentYear = (now ?? DateTime.now()).year;
    if (currentYear <= copyrightStartYear) {
      return '$copyrightStartYear';
    }
    return '$copyrightStartYear - $currentYear';
  }

  String get appName => _packageInfo.appName;
  String get displayVersion => _packageInfo.displayVersion;
  String get fullVersion => _packageInfo.fullVersion;
  String get shortVersion => _packageInfo.shortVersion;
  String get packageName => _packageInfo.packageName;
  String get platformName => _packageInfo.platformName;

  List<DeveloperValuePillar> get activePillars =>
      profile.valueTabs[selectedTabIndex.value.clamp(
        0,
        profile.valueTabs.length - 1,
      )];

  void selectTab(int index) {
    if (index < 0 || index >= profile.valueTabs.length) return;
    selectedTabIndex.value = index;
  }

  Future<void> openWhatsApp() async {
    final result = await UrlLauncherService.openWhatsApp(
      phoneNumber: profile.whatsApp,
      message:
          'مرحباً فريق ${profile.companyName}، أتواصل معكم من تطبيق $appName ($displayVersion).',
    );
    _handleLaunchFailure(result);
  }

  Future<void> callSupport() async {
    final result = await UrlLauncherService.callPhone(profile.phone);
    _handleLaunchFailure(result);
  }

  Future<void> sendSupportEmail() async {
    final result = await UrlLauncherService.sendEmail(
      to: profile.email,
      subject: 'دعم فني — $appName ($displayVersion)',
      body: 'المنصة: $platformName\nالحزمة: $packageName\n\nالاستفسار:\n',
    );
    _handleLaunchFailure(result);
  }

  Future<void> copyText(String value, {required String label}) async {
    await UrlLauncherService.copyToClipboard(
      value,
      confirmationMessage: 'تم نسخ $label',
    );
  }

  Future<void> copyPackageSummary() async {
    final summary =
        '$appName — $displayVersion\n'
        'Package: $packageName\n'
        'Platform: $platformName';
    await UrlLauncherService.copyToClipboard(
      summary,
      confirmationMessage: 'تم نسخ بيانات حزمة التطبيق',
    );
  }

  Future<void> copyContactCardSummary() async {
    final summary =
        '${profile.companyName}\n'
        'الهاتف والواتساب: ${profile.phone}\n'
        'البريد الإلكتروني: ${profile.email}';
    await UrlLauncherService.copyToClipboard(
      summary,
      confirmationMessage: 'تم نسخ بيانات التواصل الرسمية',
    );
  }

  void openQrCardSheet() {
    DeveloperQrCardSheet.show(this);
  }

  Future<void> openPrivacyPolicy() async {
    await Get.toNamed<void>(AppRoutes.privacyPolicy);
  }

  Future<void> openTermsAndLicenses() async {
    await Get.toNamed<void>(AppRoutes.termsAndLicenses);
  }

  void _handleLaunchFailure(UrlLaunchResult result) {
    if (result.isSuccess) return;
    CustomSnackbar.show(
      title: 'تعذر الفتح التلقائي',
      message: result.message,
      type: SnackType.warning,
    );
  }
}
