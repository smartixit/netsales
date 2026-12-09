import 'package:netsales/core/constants/app_constants.dart';

enum DeveloperProfileIcon {
  verified,
  hub,
  speed,
  phoneAndroid,
  description,
  notificationsActive,
  shield,
  supportAgent,
  autoAwesome,
  lock,
  visibility,
  groups,
  verifiedUser,
  gavel,
  accountCircle,
  copyright,
  layers,
}


class DeveloperValuePillar {
  const DeveloperValuePillar({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String badge;
  final String title;
  final String description;
  final DeveloperProfileIcon icon;
}

class DeveloperLegalSection {
  const DeveloperLegalSection({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final DeveloperProfileIcon icon;
}

class DeveloperLegalDocument {
  const DeveloperLegalDocument({
    required this.title,
    required this.subtitle,
    required this.lastUpdated,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final String lastUpdated;
  final List<DeveloperLegalSection> sections;
}

class DeveloperProfileEntity {
  const DeveloperProfileEntity({
    required this.companyName,
    required this.verifiedBadge,
    required this.tagline,
    required this.logoAssetPath,
    required this.phone,
    required this.whatsApp,
    required this.email,
    required this.supportHours,
    required this.valueTabs,
    required this.privacyPolicy,
    required this.termsAndLicenses,
  });

  final String companyName;
  final String verifiedBadge;
  final String tagline;
  final String logoAssetPath;
  final String phone;
  final String whatsApp;
  final String email;
  final String supportHours;
  final List<List<DeveloperValuePillar>> valueTabs;
  final DeveloperLegalDocument privacyPolicy;
  final DeveloperLegalDocument termsAndLicenses;

  String get vCardData =>
      'BEGIN:VCARD\n'
      'VERSION:3.0\n'
      'FN:$companyName\n'
      'ORG:$companyName\n'
      'TEL;TYPE=WORK,VOICE:$phone\n'
      'EMAIL:$email\n'
      'NOTE:NetSales Enterprise Support\n'
      'END:VCARD';

  static const DeveloperProfileEntity smartix = DeveloperProfileEntity(
    companyName: 'Smartix Technology Solutions',
    verifiedBadge: 'شريك الحلول التجارية الذكية',
    tagline:
        'نصمم حلولاً رقمية ومالية مبتكرة تمنح أعمالك السرعة والدقة والموثوقية',
    logoAssetPath: 'assets/images/company_logo.png',
    phone: AppConstants.supportPhone,
    whatsApp: AppConstants.supportWhatsApp,
    email: AppConstants.supportEmail,
    supportHours: 'السبت – الخميس • 9:00 ص – 9:00 م',
    valueTabs: [
      // Tab 0: لماذا NetSales؟
      [
        DeveloperValuePillar(
          badge: '01',
          title: 'دقة ووضوح في كل عملية',
          description:
              'متابعة لحظية للفواتير والطلبات والأرصدة دون أي تعقيد أو حسابات يدوية.',
          icon: DeveloperProfileIcon.verified,
        ),
        DeveloperValuePillar(
          badge: '02',
          title: 'إدارة متكاملة للشبكات ونقاط البيع',
          description:
              'تنظيم العلاقات التجارية، الباقات، والخصومات المخصصة من مكان واحد.',
          icon: DeveloperProfileIcon.hub,
        ),
        DeveloperValuePillar(
          badge: '03',
          title: 'تجربة استخدام سريعة ومريحة',
          description:
              'واجهة عربية واضحة تدعم الوضعين الفاتح والداكن وتستجيب بسلاسة فائقة.',
          icon: DeveloperProfileIcon.speed,
        ),
      ],
      // Tab 1: منظومة الحلول
      [
        DeveloperValuePillar(
          badge: '01',
          title: 'تطبيق NetSales للأجهزة الذكية',
          description:
              'إدارة عمليات الشراء والبيع والمحافظ والتقارير من جوالك في أي وقت.',
          icon: DeveloperProfileIcon.phoneAndroid,
        ),
        DeveloperValuePillar(
          badge: '02',
          title: 'تقارير ومستندات تنفيذية',
          description:
              'كشوفات حساب وفواتير وتقارير احترافية جاهزة للطباعة والمشاركة الفورية.',
          icon: DeveloperProfileIcon.description,
        ),
        DeveloperValuePillar(
          badge: '03',
          title: 'إشعارات وتنبيهات فورية',
          description:
              'إبقاء فريقك على اطلاع دائم بالطلبات الجديدة واعتمادات الحسابات.',
          icon: DeveloperProfileIcon.notificationsActive,
        ),
      ],
      // Tab 2: الدعم والجودة
      [
        DeveloperValuePillar(
          badge: '01',
          title: 'حماية وخصوصية عالية',
          description:
              'بيانات كل منشأة محفوظة باستقلالية تامة مع صلاحيات وصول دقيقة لكل مستخدم.',
          icon: DeveloperProfileIcon.shield,
        ),
        DeveloperValuePillar(
          badge: '02',
          title: 'مساندة فنية مستمرة',
          description:
              'فريق الدعم الفني جاهز لخدمتك عبر الواتساب والهاتف لضمان استمرارية أعمالك.',
          icon: DeveloperProfileIcon.supportAgent,
        ),
        DeveloperValuePillar(
          badge: '03',
          title: 'تحديثات وتحسينات دورية',
          description:
              'تطوير مستمر لتجربة الاستخدام وإضافة مزايا تلبي احتياجات السوق.',
          icon: DeveloperProfileIcon.autoAwesome,
        ),
      ],
    ],
    privacyPolicy: DeveloperLegalDocument(
      title: 'سياسة الخصوصية',
      subtitle: 'التزام Smartix Technology Solutions بحماية بيانات منشأتك',
      lastUpdated: 'ديسمبر 2026',
      sections: [
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.lock,
          title: '1. البيانات التي يتم جمعها',
          body:
              'يجمع تطبيق NetSales فقط البيانات التشغيلية اللازمة لإدارة حسابك ونشاطك التجاري (مثل بيانات المنشأة، المستخدمين المصرح لهم، الطلبات، الفواتير، وسجل المعاملات)، إضافةً إلى معلومات الجهاز الأساسية لحماية جلستك.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.visibility,
          title: '2. كيفية استخدام البيانات',
          body:
              'تُستخدم بياناتك حصرياً لتقديم خدمات المنصة، تنفيذ العمليات التجارية بين الشبكات ونقاط البيع، إصدار التقارير وكشوفات الحساب، وإرسال التنبيهات التشغيلية المهمة.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.groups,
          title: '3. مشاركة البيانات واستقلالية المنشآت',
          body:
              'لا تقوم Smartix Technology Solutions ببيع أو مشاركة بياناتك التشغيلية مع أي جهات إعلانية أو أطراف خارجية. وتبقى بيانات كل شبكة ونقطة بيع مستقلة ولا يطلع عليها سوى الأطراف المصرح لهم ضمن نطاق العمل.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.verifiedUser,
          title: '4. أمان الجلسات وحقوق المستخدم',
          body:
              'يوفّر التطبيق إدارة كاملة للأجهزة والجلسات النشطة مع إمكانية إنهاء أي جلسة عن بُعد في أي وقت، كما يمكنك التواصل مع الدعم الفني للاستفسار عن بيانات حسابك أو طلب تحديثها.',
        ),
      ],
    ),
    termsAndLicenses: DeveloperLegalDocument(
      title: 'الشروط والتراخيص',
      subtitle: 'اتفاقية الاستخدام وحقوق الملكية الفكرية لنظام NetSales',
      lastUpdated: 'ديسمبر 2026',
      sections: [
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.gavel,
          title: '1. نطاق الترخيص والاستخدام',
          body:
              'يُمنح المستخدم ترخيصاً غير حصري وغير قابل للتحويل لاستخدام تطبيق NetSales في إدارة الأنشطة التجارية المصرح بها بين الشبكات ونقاط البيع وفق الباقة والاشتراك المفعّل للمنشأة.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.accountCircle,
          title: '2. مسؤولية الحساب والصلاحيات',
          body:
              'يتحمل مالك المنشأة ومدير الحساب مسؤولية الحفاظ على سرية بيانات الدخول وإدارة صلاحيات الموظفين التابعين له، والإبلاغ الفوري للدعم الفني عند الاشتباه بأي استخدام غير مصرح به.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.copyright,
          title: '3. حقوق الملكية الفكرية',
          body:
              'جميع الحقوق المتعلقة بالعلامة التجارية والتصميم البرمجي والواجهات والوثائق الخاصة بنظام NetSales مملوكة بالكامل لشركة Smartix Technology Solutions، ويُحظر نسخها أو إعادة توزيعها دون إذن خطي مسبق.',
        ),
        DeveloperLegalSection(
          icon: DeveloperProfileIcon.layers,
          title: '4. تراخيص المكونات البرمجية المفتوحة',
          body:
              'يعتمد التطبيق على حزم ومكتبات قياسية مرخصة للاستخدام التجاري وفق تراخيصها المعتمدة (مثل BSD وMIT وApache 2.0)، ويمكن استعراض تفاصيلها عبر زر تراخيص النظام.',
        ),
      ],
    ),
  );
}
