import 'package:flutter/foundation.dart';
import '../core/clinic_identity.dart';
import '../services/app_storage_service.dart';

const String _defaultArticleBody = '''
تُعدّ الفحوصات الدورية للحيوانات الأليفة وحيوانات المزرعة من الركائز الأساسية للحفاظ على صحتها ورصد أي أمراض أو مشكلات صحية قبل أن تتفاقم. فالكثير من الأمراض لا تُبدي أعراضاً واضحة في مراحلها الأولى، مما يجعل الفحص الدوري أمراً بالغ الأهمية.

تلعب التحاليل المخبرية دوراً محورياً في برامج الرعاية الوقائية، حيث توفر معلومات دقيقة لا يمكن الحصول عليها بالكشف السريري وحده، مثل صورة الدم الكاملة ووظائف الكلى والكبد وفحوصات البروسيلا والطفيليات.

للاستفسار أو حجز موعد فحص للحيوانات الأليفة أو القطيع يرجى التواصل عبر فروع ${ClinicIdentity.nameAr} في حفر الباطن والدمام على ${ClinicIdentity.phone}.
''';

class WebsiteSettingsProvider with ChangeNotifier {
  static const String _storageKey = 'website';
  bool _isDisposed = false;

  // 1. About Company
  String _aboutTitle = 'نبذة عن الشركة';
  String _aboutDescription =
      'شركة المبادئ البيطرية، تأسست عام 2017م في المملكة العربية السعودية، وهي إحدى الشركات الرائدة في تقديم الخدمات والحلول البيطرية المتكاملة. منذ تأسيسها، التزمت الشركة بتعزيز صحة الحيوانات وتحسين إنتاجية الثروة الحيوانية من خلال دمج الخبرة العلمية والتكنولوجيا الحديثة.';
  int _animalsCount = 132;
  int _yearsExperience = 8;
  List<String> _aboutImages = [
    'assets/images/center.png',
    'assets/images/center2.png',
  ];

  // 2. Ad Banner
  String _bannerTitle = 'مرحبا بكم في مركزنا البيطري';
  String _bannerDescription = 'رعاية متكاملة لحيوانك من خلال خدماتنا المخصصة';

  // 3. Home Core Services
  List<Map<String, String>> _coreServices = [
    {
      'title': 'الصيدلية',
      'description': 'أدوية ومستلزمات بيطرية موثوقة ومتوفرة دائماً',
    },
    {
      'title': 'العيادة',
      'description': 'رعاية بيطرية متكاملة وتشخيص احترافي',
    },
    {
      'title': 'المختبر',
      'description': 'تحاليل وفحوصات دقيقة بأحدث الأجهزة',
    },
  ];

  // 4. Service Packages Catalog (for Services Page)
  final List<Map<String, dynamic>> _servicePackages = [
    {
      'title': 'خدمة الفحص الشامل',
      'price': 3000,
      'description':
          'تجربة متكاملة تشمل جميع المزايا المتقدمة والأفضل قيمة للرعاية المستمرة',
    },
    {
      'title': 'خدمة تحليل المالطية (البروسيلا)',
      'price': 2388,
      'description':
          'تحليل متخصص للكشف عن مرض المالطية أحد أهم أسباب الإجهاض في الإبل والأغنام',
    },
    {
      'title': 'فحص الحيوانات الأليفة الوقائي',
      'price': 450,
      'description': 'تقييم سريري وصورة دم شاملة وفحص الطفيليات للحيوانات الأليفة',
    },
    {
      'title': 'تحليل التزريع البكتيري وحساسية المضادات الحيوية',
      'price': 3000,
      'description': 'تحديد المسبب البكتيري بدقة واختيار المضاد الحيوي الأنسب للعلاج',
    },
  ];

  // 5. About Us Section (Story)
  String _storyTitle = 'قصة بدايتنا';
  String _storyDescription =
      'بدأت رحلتنا في عام 2017 بافتتاح أول عيادة بيطرية في حفر الباطن. وبناءً على هذا الأساس، توسعنا في عام 2019 بعيادة مخصصة للحيوانات الكبيرة، بما في ذلك الإبل والخيول. في عام 2020، أطلقنا بفخر عيادتنا للحيوانات الصغيرة لتلبية الاحتياجات المتزايدة لأصحاب الحيوانات الأليفة. بحلول عام 2022، أنشأنا أول مختبر بيطري في حفر الباطن، مما رفع مستوى الرعاية التشخيصية في المنطقة. ومؤخراً، في عام 2024، افتتحنا مركزاً متميزاً لرعاية الإبل بالمنطقة الشرقية.';
  String _storyImage = 'assets/images/center.png';

  // 6. Work Team
  String _teamImage = 'assets/images/center.png';

  // 7. Founding Journey Milestones
  List<Map<String, String>> _milestones = [
    {'title': 'تأسيس أول عيادة بيطرية في حفر الباطن', 'year': '2017'},
    {'title': 'افتتاح قسم الإبل والخيول والحيوانات الكبيرة', 'year': '2019'},
    {'title': 'إطلاق عيادة الحيوانات الصغيرة والطيور', 'year': '2020'},
    {'title': 'تدشين المختبر البيطري المعتمد ISO 17025', 'year': '2022'},
    {'title': 'افتتاح فرع المنطقة الشرقية بالدمام والتوسع الرقمي', 'year': '2024'},
  ];

  // 8. Articles
  List<Map<String, String>> _articles = [
    {
      'title': 'أهمية الفحوصات الدورية للحيوانات الأليفة',
      'description':
          'تُعد الفحوصات الدورية من الركائز الأساسية للحفاظ على صحة الحيوانات الأليفة واكتشاف الأمراض مبكراً قبل ظهور الأعراض الحادة.',
      'body': _defaultArticleBody,
      'image': 'assets/images/artecl.png',
      'date': '2 April 2026',
    },
    {
      'title': 'أبرز العلامات التي تستدعي زيارة الطبيب البيطري',
      'description':
          'تعرّف على الأعراض والمؤشرات التي ينبغي أن تدفعك إلى استشارة طبيب بيطري متخصص في أسرع وقت ممكن.',
      'body': _defaultArticleBody,
      'image': 'assets/images/Article.png',
      'date': '2 April 2026',
    },
    {
      'title': 'أهمية التطعيمات في حماية الحيوانات الأليفة',
      'description':
          'تُعدّ التطعيمات درعاً واقية أساسية لحيوانك الأليف ضد الأمراض الخطيرة وتدعم بناء مناعة قوية طويلة الأمد.',
      'body': _defaultArticleBody,
      'image': 'assets/images/Article2.png',
      'date': '2 April 2026',
    },
    {
      'title': 'كيف تختار الغذاء المناسب لحيوانك؟',
      'description':
          'التغذية السليمة هي ركيزة الصحة الجيدة لحيوانك الأليف والقطيع؛ اكتشف معايير اختيار العليقة أو الغذاء المتوازن.',
      'body': _defaultArticleBody,
      'image': 'assets/images/Article3.png',
      'date': '2 April 2026',
    },
  ];

  // 9. Social Media / Team Contacts
  List<Map<String, String>> _contacts = [
    {
      'name': 'د. فهد العتيبي',
      'role': 'المدير الطبي للعيادات - الفرع الرئيسي',
      'phone': ClinicIdentity.branchDirectory[0]['phone']!,
    },
    {
      'name': 'د. طارق الدوسري',
      'role': 'مدير المختبر البيطري - فرع حي الصناعية',
      'phone': ClinicIdentity.branchDirectory[1]['phone']!,
    },
    {
      'name': 'م. خالد الشمري',
      'role': 'مدير فرع المنطقة الشرقية - الدمام',
      'phone': ClinicIdentity.branchDirectory[2]['phone']!,
    },
  ];

  final Set<String> _bookmarkedArticleTitles = {};

  WebsiteSettingsProvider() {
    _restore();
  }

  String get aboutTitle => _aboutTitle;
  String get aboutDescription => _aboutDescription;
  int get animalsCount => _animalsCount;
  int get yearsExperience => _yearsExperience;
  List<String> get aboutImages => List.unmodifiable(_aboutImages);

  String get bannerTitle => _bannerTitle;
  String get bannerDescription => _bannerDescription;

  List<Map<String, String>> get coreServices =>
      List.unmodifiable(_coreServices.map((e) => Map<String, String>.from(e)));
  List<Map<String, dynamic>> get servicePackages =>
      List.unmodifiable(_servicePackages.map((e) => Map<String, dynamic>.from(e)));

  String get storyTitle => _storyTitle;
  String get storyDescription => _storyDescription;
  String get storyImage => _storyImage;
  String get teamImage => _teamImage;

  List<Map<String, String>> get milestones =>
      List.unmodifiable(_milestones.map((e) => Map<String, String>.from(e)));
  List<Map<String, String>> get articles =>
      List.unmodifiable(_articles.map((e) => Map<String, String>.from(e)));
  List<Map<String, String>> get contacts =>
      List.unmodifiable(_contacts.map((e) => Map<String, String>.from(e)));
  Set<String> get bookmarkedArticleTitles => Set.unmodifiable(_bookmarkedArticleTitles);

  bool isBookmarked(String title) => _bookmarkedArticleTitles.contains(title);

  void toggleBookmark(String title) {
    if (_bookmarkedArticleTitles.contains(title)) {
      _bookmarkedArticleTitles.remove(title);
    } else {
      _bookmarkedArticleTitles.add(title);
    }
    _persist();
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void saveWorkspace() => _persist();
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final data = AppStorageService.instance.readMap(_storageKey);
    if (data == null) return;
    _aboutTitle = (data['aboutTitle'] ?? _aboutTitle).toString();
    _aboutDescription = (data['aboutDescription'] ?? _aboutDescription).toString();
    _animalsCount = (data['animalsCount'] as num?)?.toInt() ?? _animalsCount;
    _yearsExperience = (data['yearsExperience'] as num?)?.toInt() ?? _yearsExperience;
    if (data['aboutImages'] is List) {
      final list = (data['aboutImages'] as List).map((e) => e.toString()).toList();
      if (list.isNotEmpty) _aboutImages = list;
    }
    _bannerTitle = (data['bannerTitle'] ?? _bannerTitle).toString();
    _bannerDescription = (data['bannerDescription'] ?? _bannerDescription).toString();
    if (data['coreServices'] is List) {
      final list = _decodeStringMapList(data['coreServices'] as List);
      if (list.isNotEmpty) _coreServices = list;
    }
    _storyTitle = (data['storyTitle'] ?? _storyTitle).toString();
    _storyDescription = (data['storyDescription'] ?? _storyDescription).toString();
    _storyImage = (data['storyImage'] ?? _storyImage).toString();
    _teamImage = (data['teamImage'] ?? _teamImage).toString();
    // القوائم القابلة للحذف بالكامل تُستعاد كما هي (حتى لو فارغة) لمنع عودة البيانات الافتراضية بعد الحذف
    if (data['milestones'] is List) {
      _milestones = _decodeStringMapList(data['milestones'] as List);
    }
    if (data['articles'] is List) {
      _articles = _decodeStringMapList(data['articles'] as List);
    }
    if (data['contacts'] is List) {
      _contacts = _decodeStringMapList(data['contacts'] as List);
    }
    if (data['bookmarked'] is List) {
      _bookmarkedArticleTitles
        ..clear()
        ..addAll((data['bookmarked'] as List).map((e) => e.toString()));
    }
  }

  List<Map<String, String>> _decodeStringMapList(List raw) {
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')))
        .toList();
  }

  void _persist() {
    AppStorageService.instance.scheduleSave(_storageKey, () => {
      'aboutTitle': _aboutTitle,
      'aboutDescription': _aboutDescription,
      'animalsCount': _animalsCount,
      'yearsExperience': _yearsExperience,
      'aboutImages': _aboutImages,
      'bannerTitle': _bannerTitle,
      'bannerDescription': _bannerDescription,
      'coreServices': _coreServices,
      'storyTitle': _storyTitle,
      'storyDescription': _storyDescription,
      'storyImage': _storyImage,
      'teamImage': _teamImage,
      'milestones': _milestones,
      'articles': _articles,
      'contacts': _contacts,
      'bookmarked': _bookmarkedArticleTitles.toList(),
    });
  }

  void updateAboutCompany({
    required String title,
    required String description,
    required int animalsCount,
    required int yearsExperience,
    required List<String> images,
  }) {
    _aboutTitle = title.trim().isEmpty ? _aboutTitle : title.trim();
    _aboutDescription = description.trim();
    _animalsCount = animalsCount < 0 ? 0 : animalsCount;
    _yearsExperience = yearsExperience < 0 ? 0 : yearsExperience;
    _aboutImages = List<String>.from(images);
    _persist();
    _safeNotify();
  }

  void updateBanner({
    required String title,
    required String description,
  }) {
    _bannerTitle = title.trim().isEmpty ? _bannerTitle : title.trim();
    _bannerDescription = description.trim();
    _persist();
    _safeNotify();
  }

  void updateCoreServices(List<Map<String, String>> updatedServices) {
    _coreServices = updatedServices
        .map((e) => {
              'title': (e['title'] ?? '').trim(),
              'description': (e['description'] ?? '').trim(),
            })
        .toList();
    _persist();
    _safeNotify();
  }

  void updateAboutStory({
    required String title,
    required String description,
    required String image,
  }) {
    _storyTitle = title.trim().isEmpty ? _storyTitle : title.trim();
    _storyDescription = description.trim();
    _storyImage = image;
    _persist();
    _safeNotify();
  }

  void updateTeamImage(String image) {
    _teamImage = image;
    _persist();
    _safeNotify();
  }

  void addMilestone({required String title, required String year}) {
    _milestones.add({'title': title.trim(), 'year': year.trim()});
    _persist();
    _safeNotify();
  }

  void updateMilestone(int index, {required String title, required String year}) {
    if (index < 0 || index >= _milestones.length) return;
    _milestones[index] = {'title': title.trim(), 'year': year.trim()};
    _persist();
    _safeNotify();
  }

  void deleteMilestone(int index) {
    if (index < 0 || index >= _milestones.length) return;
    _milestones.removeAt(index);
    _persist();
    _safeNotify();
  }

  void addArticle({
    required String title,
    required String description,
    required String image,
    String? body,
    String date = '2 April 2026',
  }) {
    _articles.add({
      'title': title.trim(),
      'description': description.trim(),
      'body': (body ?? description).trim().isEmpty ? _defaultArticleBody : (body ?? description).trim(),
      'image': image,
      'date': date,
    });
    _persist();
    _safeNotify();
  }

  void updateArticle(
    int index, {
    required String title,
    required String description,
    required String image,
    String? body,
  }) {
    if (index < 0 || index >= _articles.length) return;
    final existing = _articles[index];
    _articles[index] = {
      'title': title.trim(),
      'description': description.trim(),
      'body': (body ?? existing['body'] ?? description).toString(),
      'image': image,
      'date': (existing['date'] ?? '2 April 2026').toString(),
    };
    _persist();
    _safeNotify();
  }

  void deleteArticle(int index) {
    if (index < 0 || index >= _articles.length) return;
    _articles.removeAt(index);
    _persist();
    _safeNotify();
  }

  void addContact({
    required String name,
    required String role,
    required String phone,
  }) {
    _contacts.add({
      'name': name.trim(),
      'role': role.trim(),
      'phone': phone.trim(),
    });
    _persist();
    _safeNotify();
  }

  void updateContact(
    int index, {
    required String name,
    required String role,
    required String phone,
  }) {
    if (index < 0 || index >= _contacts.length) return;
    _contacts[index] = {
      'name': name.trim(),
      'role': role.trim(),
      'phone': phone.trim(),
    };
    _persist();
    _safeNotify();
  }

  void deleteContact(int index) {
    if (index < 0 || index >= _contacts.length) return;
    _contacts.removeAt(index);
    _persist();
    _safeNotify();
  }
}
