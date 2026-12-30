import 'package:flutter/material.dart';
import '../core/clinic_identity.dart';
import '../models/lab_models.dart';
import '../services/app_storage_service.dart';

class VeterinaryProvider with ChangeNotifier {
  static const String _storageKey = 'clinic';

  VeterinaryProvider() {
    _restore();
  }

  @override
  void notifyListeners() {
    AppStorageService.instance.scheduleSave(_storageKey, _toJson);
    super.notifyListeners();
  }

  int _invoiceSeq = 1020;
  int _receiptSeq = 8850;
  int _directOrderSeq = 1020;
  int _visitOrderSeq = 1020;
  // Animal Species List
  final List<String> _speciesList = ['إبل', 'ماعز', 'خراف', 'قطط', 'كلاب', 'خيل', 'طيور / صقور'];

  List<String> get speciesList => List.unmodifiable(_speciesList);

  // Shared Clients, Individual Animals & Herds Registry
  final List<Map<String, dynamic>> _clientsList = [
    {
      'id': 'CL-1001',
      'name': 'الشيخ منصور بن فهد آل سعود',
      'phone': '0501234567',
      'email': 'mansour.f@domain.sa',
      'nationalId': '1098765432',
      'branch': 'فرع الرياض الرئيسي',
      'region': 'حفر الباطن',
      'tier': 'ماسي 💎',
      'loyaltyPoints': 8450,
      'debtBalance': 12500.0,
      'totalSpent': 148500.0,
      'totalVisits': 28,
      'subscription': 'باقة المزرعة وكبار العملاء (VIP)',
      'animals': [
        {'name': 'الصقر شاهين', 'type': 'طيور / صقور', 'breed': 'شاهين بحري', 'age': '3 سنوات', 'isHerd': false, 'headCount': 1},
        {'name': 'الفرس الكحيلة', 'type': 'خيل', 'breed': 'عبية أم جريس', 'age': '5 سنوات', 'isHerd': false, 'headCount': 1},
        {'name': 'الناقة الوضحة', 'type': 'إبل', 'breed': 'وضحاء أصيلة', 'age': '6 سنوات', 'isHerd': false, 'headCount': 1},
      ],
      'invoicesCount': 19,
    },
    {
      'id': 'CL-1002',
      'name': 'د. عبد العزيز بن سالم القحطاني',
      'phone': '0559876543',
      'email': 'abdulaziz.q@domain.sa',
      'nationalId': '1023456789',
      'branch': 'فرع الرياض الرئيسي',
      'region': 'الرياض',
      'tier': 'ذهبي 🥇',
      'loyaltyPoints': 3200,
      'debtBalance': 0.0,
      'totalSpent': 42000.0,
      'totalVisits': 12,
      'subscription': 'باقة الفحص الشامل سنوية',
      'animals': [
        {'name': 'القط ريكس', 'type': 'قطط', 'breed': 'شيرازي', 'age': '2 سنة', 'isHerd': false, 'headCount': 1},
        {'name': 'الكلب ماكس', 'type': 'كلاب', 'breed': 'جيرمان شبرد', 'age': '4 سنوات', 'isHerd': false, 'headCount': 1},
      ],
      'invoicesCount': 10,
    },
    {
      'id': 'CL-1003',
      'name': 'م. طارق بن زياد الدوسري',
      'phone': '0543210987',
      'email': 'tariq.d@domain.sa',
      'nationalId': '1034567890',
      'branch': 'فرع جدة',
      'region': 'حفر الباطن',
      'tier': 'فضي 🥈',
      'loyaltyPoints': 1850,
      'debtBalance': 4350.0,
      'totalSpent': 28900.0,
      'totalVisits': 9,
      'subscription': 'تحليل البروسيلا / المالطية',
      'animals': [
        {'name': 'قطيع المزرعة (أغنام)', 'type': 'خراف', 'breed': 'حري أصيل', 'age': 'مجموعة 40 رأس', 'isHerd': true, 'headCount': 40},
      ],
      'invoicesCount': 7,
    },
    {
      'id': 'CL-1004',
      'name': 'محمد خالد ابن سلمان',
      'phone': '0518276354',
      'email': 'm.khalid@domain.sa',
      'nationalId': '1045678901',
      'branch': 'فرع حفر الباطن',
      'region': 'حفر الباطن',
      'tier': 'ذهبي 🥇',
      'loyaltyPoints': 2150,
      'debtBalance': 0.0,
      'totalSpent': 24500.0,
      'totalVisits': 11,
      'subscription': 'باقة الرعاية الدورية',
      'animals': [
        {'name': 'لوسي', 'type': 'قطط', 'breed': 'شيرازي', 'age': '3 سنوات', 'isHerd': false, 'headCount': 1},
        {'name': 'ماكس', 'type': 'كلاب', 'breed': 'بولدوغ', 'age': '4 سنوات', 'isHerd': false, 'headCount': 1},
        {'name': 'قطيع إبل الصمان', 'type': 'إبل', 'breed': 'مجاهيم', 'age': 'مجموعة 15 رأس', 'isHerd': true, 'headCount': 15},
      ],
      'invoicesCount': 8,
    },
    {
      'id': 'CL-1005',
      'name': 'سلطان بن حمد العتيبي',
      'phone': '0532109876',
      'email': 'sultan.o@domain.sa',
      'nationalId': '1056789012',
      'branch': 'فرع الدمام',
      'region': 'الصمان',
      'tier': 'ذهبي 🥇',
      'loyaltyPoints': 4100,
      'debtBalance': 8900.0,
      'totalSpent': 65000.0,
      'totalVisits': 15,
      'subscription': 'باقة الفحص البكتيري الشامل',
      'animals': [
        {'name': 'الجمل ظبيان', 'type': 'إبل', 'breed': 'مجاهيم', 'age': '7 سنوات', 'isHerd': false, 'headCount': 1},
        {'name': 'الحصان رعد', 'type': 'خيل', 'breed': 'عربي أصيل', 'age': '4 سنوات', 'isHerd': false, 'headCount': 1},
      ],
      'invoicesCount': 14,
    },
  ];

  List<Map<String, dynamic>> get clientsList => List.unmodifiable(_clientsList);

  int totalAnimalsCountForClient(Map<String, dynamic> client) {
    final List animals = (client['animals'] as List?) ?? const [];
    if (animals.isEmpty) return 0;
    int total = 0;
    for (final a in animals) {
      if (a is Map) {
        total += (a['headCount'] as num?)?.toInt() ?? 1;
      } else {
        total += 1;
      }
    }
    return total;
  }

  static String formatAnimalScopeDisplay({
    required String animalScope,
    required int headCount,
    String baseName = '',
    String species = '',
  }) {
    final safeCount = headCount < 1 ? 1 : headCount;
    if (animalScope == 'all') {
      final detail = species.trim().isNotEmpty ? ' - $species' : '';
      return 'جميع حيوانات العميل (عدد $safeCount رأس$detail)';
    }
    if (animalScope == 'herd' || safeCount > 1) {
      final prefix = baseName.trim().isNotEmpty
          ? baseName.trim()
          : (species.trim().isNotEmpty ? 'قطيع $species' : 'قطيع حيوانات');
      if (prefix.contains('رأس')) return prefix;
      return '$prefix (قطيع من $safeCount رأس)';
    }
    return baseName.trim().isNotEmpty ? baseName.trim() : 'غير محدد';
  }

  static String scopeBadgeLabel(String animalScope, int headCount) {
    final safeCount = headCount < 1 ? 1 : headCount;
    if (animalScope == 'all') return 'جميع حيوانات العميل ($safeCount رأس)';
    if (animalScope == 'herd' || safeCount > 1) return 'قطيع ($safeCount رأس)';
    return 'حيوان واحد';
  }

  /// استنتاج الفصيلة الحقيقية من اسم الحيوان/القطيع أو نص الوصف لتجنب أي بيانات افتراضية خاطئة
  static String inferSpeciesFromText(String rawText) {
    final t = rawText.trim().toLowerCase();
    if (t.isEmpty) return '';
    if (t.contains('متعدد الفصائل') || t.contains('جميع حيوانات')) return 'متعدد الفصائل';
    if (t.contains('خيل عربي')) return 'خيل عربي';
    if (t.contains('خيل') ||
        t.contains('خيول') ||
        t.contains('حصان') ||
        t.contains('فرس') ||
        t.contains('مهر') ||
        t.contains('فلو') ||
        t.contains('arabian horse') ||
        t.contains('horse')) {
      return 'خيل';
    }
    if (t.contains('إبل') ||
        t.contains('ابل') ||
        t.contains('هجن') ||
        t.contains('جمل') ||
        t.contains('ناقة') ||
        t.contains('بكار') ||
        t.contains('حاشي') ||
        t.contains('camel')) {
      return 'إبل';
    }
    if (t.contains('الأغنام والماعز')) return 'الأغنام والماعز';
    if (t.contains('أغنام') ||
        t.contains('اغنام') ||
        t.contains('غنم') ||
        t.contains('خراف') ||
        t.contains('خروف') ||
        t.contains('ضأن') ||
        t.contains('نعيمي') ||
        t.contains('حري') ||
        t.contains('نجدي') ||
        t.contains('sheep')) {
      return 'خراف';
    }
    if (t.contains('ماعز') || t.contains('تيس') || t.contains('عنزة') || t.contains('goat')) {
      return 'ماعز';
    }
    if (t.contains('قطط') || t.contains('قطة') || t.contains('القط ') || t.contains('قط ') || t.contains('cat')) {
      return 'قطط';
    }
    if (t.contains('طيور') ||
        t.contains('صقور') ||
        t.contains('صقر') ||
        t.contains('حمام') ||
        t.contains('دواجن') ||
        t.contains('طائر') ||
        t.contains('bird') ||
        t.contains('falcon')) {
      return 'طيور / صقور';
    }
    if (t.contains('أبقار') || t.contains('ابقار') || t.contains('بقرة') || t.contains('عجل') || t.contains('cattle')) {
      return 'أبقار';
    }
    if (t.contains('كلاب') || t.contains('كلب') || t.contains('جرو') || t.contains('dog')) {
      return 'كلاب';
    }
    return '';
  }

  /// استخراج ملف المريض/القطيع الموحد للزيارة أو الفاتورة بدون السماح بظهور بيانات "كلب" افتراضية مع قطيع أو فصيلة أخرى
  static Map<String, dynamic> resolveVisitPatientProfile(
    Map<String, dynamic>? raw, {
    VeterinaryProvider? vetProv,
    bool fallbackDemoWhenNull = false,
  }) {
    if (raw == null) {
      if (fallbackDemoWhenNull) {
        return {
          'clientName': 'محمد خالد ابن سلمان',
          'clientPhone': '+20 182763542',
          'reservationNo': '16',
          'animalName': 'الكلب دوغلاس',
          'headCount': 1,
          'animalScope': 'single',
          'scopeLabel': scopeBadgeLabel('single', 1),
          'isHerd': false,
          'species': 'كلب',
          'breed': 'كلب بولدوغ',
          'gender': 'ذكر',
          'birthDate': '2022 / 5 / 1',
          'age': '4 سنوات',
          'weight': '23 كيلوجرام',
          'color': 'بني مخطر',
        };
      }
      return {
        'clientName': 'عميل غير محدد',
        'clientPhone': '',
        'reservationNo': '-',
        'animalName': 'حيوان غير محدد',
        'headCount': 1,
        'animalScope': 'single',
        'scopeLabel': scopeBadgeLabel('single', 1),
        'isHerd': false,
        'species': 'غير محدد',
        'breed': 'غير محدد',
        'gender': 'غير محدد',
        'birthDate': '',
        'age': 'غير محدد',
        'weight': '',
        'color': '',
      };
    }

    final clientName = (raw['customerName'] ?? raw['clientName'] ?? 'عميل').toString().trim();
    final clientPhone = (raw['phone'] ?? '').toString().trim();
    final reservationNo = (raw['id'] ?? raw['bookingNo'] ?? '-').toString();
    final linkedInvId = (raw['linkedInvoiceId'] ?? '').toString().trim();
    final linkedInv = (vetProv != null && linkedInvId.isNotEmpty) ? vetProv.findInvoiceById(linkedInvId) : null;
    final linkedRes = (vetProv != null && linkedInvId.isNotEmpty) ? vetProv.findReservationByInvoiceId(linkedInvId) : null;

    String animalName = (raw['animalName'] ?? raw['animal'] ?? linkedRes?['animalName'] ?? linkedRes?['animal'] ?? linkedInv?['animalName'] ?? 'حيوان').toString().trim();
    if (animalName.isEmpty) animalName = 'حيوان';

    int headCount = SafeCast.toInt(
      raw['animalCount'] ?? raw['headCount'] ?? linkedRes?['animalCount'] ?? linkedInv?['headCount'] ?? 0,
      0,
    );
    if (headCount <= 0) {
      final match = RegExp(r'(\d+)\s*(?:رأس|رؤوس)').firstMatch(animalName);
      headCount = match != null ? (int.tryParse(match.group(1) ?? '1') ?? 1) : 1;
    }
    headCount = headCount.clamp(1, 100000);

    String rawScope = (raw['selectionMode'] ?? raw['animalScope'] ?? linkedRes?['selectionMode'] ?? linkedInv?['animalScope'] ?? '').toString().trim();
    if (rawScope == 'quantity') rawScope = 'herd';
    if (rawScope.isEmpty) {
      if (animalName.contains('جميع حيوانات')) {
        rawScope = 'all';
      } else if (headCount > 1 || animalName.contains('قطيع')) {
        rawScope = 'herd';
      } else {
        rawScope = 'single';
      }
    } else if (headCount > 1 && rawScope == 'single') {
      rawScope = 'herd';
    }

    final bool isHerd = headCount > 1 || rawScope != 'single';

    // البحث في سجل حيوانات العميل المطابق لهذا الاسم أو الفصيلة
    Map<String, dynamic>? clientRecord;
    Map<String, dynamic>? matchedClientAnimal;
    if (vetProv != null) {
      for (final c in vetProv.clientsList) {
        final cName = (c['name'] ?? '').toString().trim();
        final cPhone = (c['phone'] ?? '').toString().trim();
        if ((clientPhone.isNotEmpty && cPhone == clientPhone) || (clientName.isNotEmpty && cName == clientName)) {
          clientRecord = c;
          break;
        }
      }
      if (clientRecord != null && clientRecord['animals'] is List) {
        final animals = (clientRecord['animals'] as List).whereType<Map<String, dynamic>>();
        final lowerAnimal = animalName.toLowerCase();
        for (final a in animals) {
          final aName = (a['name'] ?? '').toString().trim().toLowerCase();
          if (aName.isNotEmpty && (aName == lowerAnimal || lowerAnimal.contains(aName))) {
            matchedClientAnimal = a;
            break;
          }
        }
      }
    }

    String rawSpecies = (raw['species'] ?? linkedRes?['species'] ?? matchedClientAnimal?['type'] ?? '').toString().trim();
    final invSpecies = (linkedInv?['species'] ?? '').toString().trim();
    if (rawSpecies.isEmpty || rawSpecies == 'غير محدد' || rawSpecies == 'حيوان') {
      if (invSpecies.isNotEmpty && invSpecies != animalName && invSpecies != 'غير محدد') {
        rawSpecies = invSpecies;
      }
    }

    final inferredFromAnimal = inferSpeciesFromText(animalName);
    final inferredFromRawSpecies = inferSpeciesFromText(rawSpecies);

    String resolvedSpecies;
    if (rawSpecies.isEmpty || rawSpecies == 'غير محدد' || rawSpecies == 'حيوان' || rawSpecies == animalName) {
      resolvedSpecies = inferredFromAnimal.isNotEmpty
          ? inferredFromAnimal
          : (inferredFromRawSpecies.isNotEmpty
              ? inferredFromRawSpecies
              : (rawScope == 'all' ? 'متعدد الفصائل' : (isHerd ? 'قطيع مواشي / حيوانات' : 'غير محدد')));
    } else {
      // منع بقاء "كلب" بالخطأ عندما يدل اسم الحيوان أو القطيع على فصيلة أخرى مثل "خيل عربي" أو "إبل"
      final rawIsDog = rawSpecies == 'كلب' || rawSpecies == 'كلاب';
      if (rawIsDog && inferredFromAnimal.isNotEmpty && inferredFromAnimal != 'كلاب') {
        resolvedSpecies = inferredFromAnimal;
      } else {
        resolvedSpecies = rawSpecies;
      }
    }

    String breed = (raw['breed'] ?? linkedRes?['breed'] ?? matchedClientAnimal?['breed'] ?? '').toString().trim();
    final resolvedIsDog = resolvedSpecies.contains('كلب');
    if (!resolvedIsDog && (breed.contains('بولدوغ') || breed.contains('كلب'))) {
      breed = '';
    }
    if (breed.isEmpty) {
      if (rawScope == 'all') {
        breed = 'سلالات متعددة';
      } else if (resolvedSpecies == 'خيل عربي' || animalName.contains('خيل عربي')) {
        breed = 'عربي أصيل';
      } else {
        breed = 'غير محدد';
      }
    }

    String gender = (raw['gender'] ?? linkedRes?['gender'] ?? matchedClientAnimal?['gender'] ?? '').toString().trim();
    if (isHerd && (gender.isEmpty || gender == 'ذكر' && raw['gender'] == null)) {
      gender = 'مختلط / قطيع';
    } else if (gender.isEmpty) {
      gender = isHerd ? 'مختلط / قطيع' : 'غير محدد';
    }

    String birthDate = (raw['birthDate'] ?? linkedRes?['birthDate'] ?? matchedClientAnimal?['birthDate'] ?? '').toString().trim();
    String age = (raw['age'] ?? linkedRes?['age'] ?? matchedClientAnimal?['age'] ?? '').toString().trim();
    if (age.isEmpty) {
      age = isHerd ? 'قطيع ($headCount رأس)' : 'غير محدد';
    }
    String weight = (raw['weight'] ?? linkedRes?['weight'] ?? matchedClientAnimal?['weight'] ?? '').toString().trim();
    String color = (raw['color'] ?? linkedRes?['color'] ?? matchedClientAnimal?['color'] ?? '').toString().trim();

    if (isHerd) {
      if (birthDate == '2022 / 5 / 1' || birthDate == '1 / 5 / 2022') birthDate = '';
      if (weight == '23 كيلوجرام') weight = '';
      if (color == 'بني مخطر' || color == 'بني مخضر') color = '';
    }

    return {
      'clientName': clientName,
      'clientPhone': clientPhone,
      'reservationNo': reservationNo,
      'animalName': animalName,
      'headCount': headCount,
      'animalScope': rawScope,
      'scopeLabel': scopeBadgeLabel(rawScope, headCount),
      'isHerd': isHerd,
      'species': resolvedSpecies,
      'breed': breed,
      'gender': gender,
      'birthDate': birthDate,
      'age': age,
      'weight': weight,
      'color': color,
    };
  }

  /// توليد باركود قياسي EAN-13 (بادئة 628) قابل للطباعة والمسح الضوئي
  static String generateEan13Barcode(String seed) {
    final hash = seed.codeUnits.fold<int>(628100, (acc, c) => (acc * 31 + c) & 0x7fffffff);
    final seqPart = (hash % 1000000000).toString().padLeft(9, '0');
    final body12 = '628$seqPart';
    int sum = 0;
    for (int i = 0; i < 12; i++) {
      final d = int.tryParse(body12[i]) ?? 0;
      sum += (i % 2 == 0) ? d : d * 3;
    }
    final checkDigit = (10 - (sum % 10)) % 10;
    return '$body12$checkDigit';
  }

  static String normalizeBarcode(String raw) {
    return raw.replaceAll(RegExp(r'[\r\n\t\s]+'), '').trim();
  }

  static String stripScopeSuffix(String name) {
    return name
        .replaceAll(RegExp(r'\s*\((?:قطيع|عدد|حيوان واحد|المجموع|تجهيز)[^)]*\)'), '')
        .trim();
  }

  Map<String, dynamic> addClient({
    required String name,
    required String phone,
    String email = '',
    String nationalId = '',
    String branch = 'فرع الرياض الرئيسي',
    String region = 'حفر الباطن',
    String subscription = 'لا يوجد',
  }) {
    final client = <String, dynamic>{
      'id': 'CL-${1001 + _clientsList.length}',
      'name': name.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'nationalId': nationalId.trim(),
      'branch': branch,
      'region': region,
      'tier': 'برونزي 🥉',
      'loyaltyPoints': 0,
      'debtBalance': 0.0,
      'totalSpent': 0.0,
      'totalVisits': 0,
      'subscription': subscription,
      'animals': <Map<String, dynamic>>[],
      'invoicesCount': 0,
    };
    _clientsList.insert(0, client);
    notifyListeners();
    return client;
  }

  void addClientAnimal(String clientId, Map<String, dynamic> animal) {
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) return;
    final animals = (_clientsList[idx]['animals'] as List).cast<Map<String, dynamic>>();
    animals.add({
      'isHerd': false,
      'headCount': 1,
      ...animal,
    });
    notifyListeners();
  }

  void addClientHerd({
    required String clientId,
    required String herdName,
    required String species,
    required String breed,
    required int headCount,
  }) {
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) return;
    final animals = (_clientsList[idx]['animals'] as List).cast<Map<String, dynamic>>();
    final safeCount = headCount < 1 ? 1 : headCount;
    animals.add({
      'name': herdName.trim().isNotEmpty ? herdName.trim() : 'قطيع $species ($safeCount رأس)',
      'type': species,
      'breed': breed.trim().isNotEmpty ? breed.trim() : 'أصيل',
      'age': 'قطيع $safeCount رأس',
      'isHerd': safeCount > 1,
      'headCount': safeCount,
    });
    notifyListeners();
  }

  void _syncClientStats({
    required String clientName,
    required String phone,
    required double total,
    required double paid,
    bool incrementInvoiceCount = true,
  }) {
    final cleanName = clientName.trim();
    final cleanPhone = phone.trim();
    var idx = -1;
    if (cleanName.isNotEmpty) {
      idx = _clientsList.indexWhere((c) => c['name']?.toString().trim() == cleanName);
    }
    if (idx == -1 && cleanPhone.isNotEmpty && cleanPhone != '-' && cleanPhone.length >= 6) {
      idx = _clientsList.indexWhere((c) => c['phone']?.toString().trim() == cleanPhone);
    }
    if (idx == -1) return;
    final c = _clientsList[idx];
    c['totalSpent'] = SafeCast.roundMoney((SafeCast.toDouble(c['totalSpent']) + total).clamp(0.0, double.infinity));
    c['debtBalance'] = SafeCast.roundMoney((SafeCast.toDouble(c['debtBalance']) + (total - paid)).clamp(0.0, double.infinity));
    if (incrementInvoiceCount) {
      c['invoicesCount'] = SafeCast.toInt(c['invoicesCount']) + 1;
    }
    final earnedPts = (paid / _sarPerPoint).round();
    c['loyaltyPoints'] = (SafeCast.toInt(c['loyaltyPoints']) + earnedPts).clamp(0, 10000000);
  }

  void updateClient({
    required String clientId,
    required String name,
    required String phone,
    required String email,
    required String nationalId,
    required String branch,
    String? tier,
  }) {
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) return;
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw Exception('يرجى إدخال اسم العميل ورقم الجوال');
    }
    final oldName = _clientsList[idx]['name']?.toString().trim() ?? '';
    final oldPhone = _clientsList[idx]['phone']?.toString().trim() ?? '';
    _clientsList[idx]['name'] = cleanName;
    _clientsList[idx]['phone'] = cleanPhone;
    _clientsList[idx]['email'] = email.trim();
    _clientsList[idx]['nationalId'] = nationalId.trim();
    _clientsList[idx]['branch'] = branch;
    if (tier != null && tier.isNotEmpty) {
      _clientsList[idx]['tier'] = tier;
    }

    // مزامنة تعديل اسم/جوال العميل في كافة السجلات المرتبطة (فواتير، زيارات، صيدلية، عمليات، اشتراكات)
    bool matchesOld(Map<String, dynamic> row, {String nameKey = 'clientName', String phoneKey = 'phone'}) {
      final rowCid = row['clientId']?.toString();
      if (rowCid != null && rowCid == clientId) return true;
      final rn = row[nameKey]?.toString().trim() ?? '';
      final rp = row[phoneKey]?.toString().trim() ?? '';
      return (oldName.isNotEmpty && rn == oldName) || (oldPhone.isNotEmpty && rp == oldPhone);
    }

    for (final inv in _invoicesList) {
      if (matchesOld(inv)) {
        inv['clientName'] = cleanName;
        inv['phone'] = cleanPhone;
      }
    }
    for (final v in _reservationsVisitsList) {
      if (matchesOld(v, nameKey: 'client', phoneKey: 'phone') ||
          matchesOld(v, nameKey: 'customerName', phoneKey: 'phone') ||
          matchesOld(v)) {
        if (v.containsKey('client')) v['client'] = cleanName;
        if (v.containsKey('clientName')) v['clientName'] = cleanName;
        if (v.containsKey('customerName')) v['customerName'] = cleanName;
        v['phone'] = cleanPhone;
      }
    }
    for (final p in _pharmacyOrdersList) {
      if (matchesOld(p)) {
        p['clientName'] = cleanName;
        if (p.containsKey('phone')) p['phone'] = cleanPhone;
      }
    }
    for (final op in _clinicOperationsLog) {
      if (matchesOld(op)) {
        op['clientName'] = cleanName;
      }
    }
    for (final sub in _clientSubscriptions) {
      if (matchesOld(sub, nameKey: 'clientName', phoneKey: 'phone')) {
        sub['clientName'] = cleanName;
        if (sub.containsKey('phone')) sub['phone'] = cleanPhone;
      }
    }
    notifyListeners();
  }

  void updateClientAnimal(String clientId, int animalIndex, Map<String, dynamic> updated) {
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) return;
    final animals = (_clientsList[idx]['animals'] as List).cast<Map<String, dynamic>>();
    if (animalIndex < 0 || animalIndex >= animals.length) return;
    animals[animalIndex] = {
      ...animals[animalIndex],
      ...updated,
    };
    notifyListeners();
  }

  void deleteClientAnimal(String clientId, int animalIndex) {
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) return;
    final animals = (_clientsList[idx]['animals'] as List).cast<Map<String, dynamic>>();
    if (animalIndex < 0 || animalIndex >= animals.length) return;
    animals.removeAt(animalIndex);
    notifyListeners();
  }

  // Diseases List
  final List<Map<String, String>> _diseasesList = [
    {'name': 'السعال الشديد وتورم حلق', 'species': 'ماعز'},
    {'name': 'إلتهاب الغشاء المعوي', 'species': 'خراف'},
    {'name': 'انفلونزا', 'species': 'ماعز'},
    {'name': 'كسر في العظام', 'species': 'ماعز'},
    {'name': 'إلتهابات الكبد', 'species': 'إبل'},
  ];

  List<Map<String, String>> get diseasesList => List.unmodifiable(_diseasesList);

  // Add Species
  void addSpecies(String name) {
    final cleaned = name.trim();
    if (cleaned.isNotEmpty && !_speciesList.contains(cleaned)) {
      _speciesList.add(cleaned);
      notifyListeners();
    }
  }

  // Update Species (blocks duplicate names and cascades across clinic/lab catalogs & records)
  void updateSpecies(String oldName, String newName) {
    final cleanedOld = oldName.trim();
    final cleanedNew = newName.trim();
    if (cleanedNew.isEmpty || cleanedOld == cleanedNew) return;
    if (_speciesList.any((s) => s.toLowerCase() == cleanedNew.toLowerCase())) {
      return;
    }

    final index = _speciesList.indexOf(cleanedOld);
    if (index != -1) {
      _speciesList[index] = cleanedNew;

      for (final disease in _diseasesList) {
        if (disease['species'] == cleanedOld) {
          disease['species'] = cleanedNew;
        }
      }
      for (final test in _medicalTestsList) {
        if (test['species'] == cleanedOld) {
          test['species'] = cleanedNew;
        }
      }
      for (final client in _clientsList) {
        final animals = client['animals'] as List? ?? const [];
        for (final a in animals) {
          if (a is Map && a['type'] == cleanedOld) {
            a['type'] = cleanedNew;
          }
        }
      }
      for (final inv in _invoicesList) {
        if (inv['species'] == cleanedOld) inv['species'] = cleanedNew;
      }
      for (final ord in _pharmacyOrdersList) {
        if (ord['species'] == cleanedOld) ord['species'] = cleanedNew;
      }
      for (final vis in _reservationsVisitsList) {
        if (vis['species'] == cleanedOld) vis['species'] = cleanedNew;
      }
      for (final op in _clinicOperationsLog) {
        if (op['species'] == cleanedOld) op['species'] = cleanedNew;
      }
      notifyListeners();
    }
  }

  // Delete Species
  void deleteSpecies(String name) {
    final cleaned = name.trim();
    if (_speciesList.remove(cleaned)) {
      // Clean up diseases containing deleted species by setting them to 'غير محدد' or removing them
      for (var disease in _diseasesList) {
        if (disease['species'] == cleaned) {
          disease['species'] = 'غير محدد';
        }
      }
      notifyListeners();
    }
  }

  // Add Disease
  void addDisease(String name, String speciesName) {
    final cleanedName = name.trim();
    final cleanedSpecies = speciesName.trim();
    if (cleanedName.isNotEmpty) {
      _diseasesList.add({
        'name': cleanedName,
        'species': cleanedSpecies.isNotEmpty ? cleanedSpecies : 'غير محدد',
      });
      notifyListeners();
    }
  }

  // Update Disease
  void updateDisease(int index, String newName, String newSpeciesName) {
    final cleanedName = newName.trim();
    final cleanedSpecies = newSpeciesName.trim();
    if (index >= 0 && index < _diseasesList.length && cleanedName.isNotEmpty) {
      _diseasesList[index] = {
        'name': cleanedName,
        'species': cleanedSpecies.isNotEmpty ? cleanedSpecies : 'غير محدد',
      };
      notifyListeners();
    }
  }

  // Delete Disease
  void deleteDisease(int index) {
    if (index >= 0 && index < _diseasesList.length) {
      _diseasesList.removeAt(index);
      notifyListeners();
    }
  }

  // Clinical Examinations Catalog
  final List<Map<String, dynamic>> _examinationsCatalog = [
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23.0},
    {'name': 'كشف عيون', 'species': 'ماعز', 'price': 30.0},
    {'name': 'كشف أسنان', 'species': 'خراف', 'price': 15.0},
    {'name': 'كشف قلب', 'species': 'قطط', 'price': 40.0},
  ];
  List<Map<String, dynamic>> get examinationsList =>
      List.unmodifiable(_examinationsCatalog);

  void addExamination(String name, String species, double price) {
    final cleaned = name.trim();
    if (cleaned.isEmpty || price <= 0 || !price.isFinite) return;
    _examinationsCatalog.add({
      'name': cleaned,
      'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
      'price': price,
    });
    notifyListeners();
  }

  void updateExamination(int index, String name, String species, double price) {
    final cleaned = name.trim();
    if (index >= 0 &&
        index < _examinationsCatalog.length &&
        cleaned.isNotEmpty &&
        price > 0 &&
        price.isFinite) {
      _examinationsCatalog[index] = {
        'name': cleaned,
        'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
        'price': price,
      };
      notifyListeners();
    }
  }

  void deleteExamination(int index) {
    if (index >= 0 && index < _examinationsCatalog.length) {
      _examinationsCatalog.removeAt(index);
      notifyListeners();
    }
  }

  // Surgeries & Obstetrics Reference Catalog
  final List<Map<String, dynamic>> _surgeriesCatalog = [
    {'name': 'ولادة طبيعية ومتابعة ما بعد الولادة', 'species': 'إبل', 'price': 350.0},
    {'name': 'عملية ولادة قيصرية (Cesarean Section)', 'species': 'إبل', 'price': 1500.0},
    {'name': 'علاج عسر ولادة وتعديل وضع الجنين', 'species': 'الأغنام والماعز', 'price': 600.0},
    {'name': 'إزالة مشيمة محتجزة وتنظيف رحمي', 'species': 'الأغنام والماعز', 'price': 300.0},
    {'name': 'عملية استئصال', 'species': 'ماعز', 'price': 150.0},
    {'name': 'عملية تجبير', 'species': 'خراف', 'price': 80.0},
    {'name': 'عملية تخدير وخياطة جروح', 'species': 'قطط', 'price': 250.0},
  ];
  List<Map<String, dynamic>> get surgeriesCatalog =>
      List.unmodifiable(_surgeriesCatalog);

  void addSurgeryCatalogItem(String name, String species, double price) {
    final cleaned = name.trim();
    if (cleaned.isEmpty || price < 0 || !price.isFinite) return;
    _surgeriesCatalog.add({
      'name': cleaned,
      'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
      'price': price,
    });
    notifyListeners();
  }

  void updateSurgeryCatalogItem(int index, String name, String species, double price) {
    final cleaned = name.trim();
    if (index >= 0 &&
        index < _surgeriesCatalog.length &&
        cleaned.isNotEmpty &&
        price >= 0 &&
        price.isFinite) {
      _surgeriesCatalog[index] = {
        'name': cleaned,
        'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
        'price': price,
      };
      notifyListeners();
    }
  }

  void deleteSurgeryCatalogItem(int index) {
    if (index >= 0 && index < _surgeriesCatalog.length) {
      _surgeriesCatalog.removeAt(index);
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // SUPPLIERS STATE & CRUD
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, String>> _suppliersList = [
    {
      'name': 'محمد خالد أبو السعود',
      'company': 'المتحدة للأدوية البيطرية',
      'phone': '0501234567',
      'email': 'm.alsaud@unitedvet.com'
    },
    {
      'name': 'أحمد علي الحربي',
      'company': 'ألفا للخدمات البيطرية',
      'phone': '0547654321',
      'email': 'ahmed@alphavet.sa'
    },
    {
      'name': 'سعيد عبد الله الغامدي',
      'company': 'مؤسسة الغامدي الطبية',
      'phone': '0569876543',
      'email': 'info@ghamdivet.com'
    },
  ];

  List<Map<String, String>> get suppliersList => List.unmodifiable(_suppliersList);

  void addSupplier(String name, String company, String phone, String email, {String address = '', String status = 'نشط'}) {
    final cleanedName = name.trim();
    if (cleanedName.isNotEmpty) {
      _suppliersList.add({
        'name': cleanedName,
        'company': company.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'address': address.trim(),
        'status': status,
      });
      notifyListeners();
    }
  }

  void updateSupplier(
    int index,
    String name,
    String company,
    String phone,
    String email, {
    String? address,
    String? status,
  }) {
    final cleanedName = name.trim();
    if (index >= 0 && index < _suppliersList.length && cleanedName.isNotEmpty) {
      final old = _suppliersList[index];
      final oldName = old['name'] ?? '';
      _suppliersList[index] = {
        'name': cleanedName,
        'company': company.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'address': (address ?? old['address'] ?? '').trim(),
        'status': status ?? old['status'] ?? 'نشط',
      };

      // Update supplier name in pharmacy products, main warehouse & purchase requisitions if changed
      if (oldName != cleanedName) {
        for (var product in _pharmacyProductsList) {
          if (product['supplier'] == oldName) {
            product['supplier'] = cleanedName;
          }
        }
        for (var item in _mainWarehouseInventoryList) {
          if (item['supplier'] == oldName) {
            item['supplier'] = cleanedName;
          }
        }
        for (var pr in _purchaseRequisitionsList) {
          if (pr['supplier'] == oldName) {
            pr['supplier'] = cleanedName;
          }
          final prItems = pr['items'];
          if (prItems is List) {
            for (final it in prItems) {
              if (it is Map && it['supplier'] == oldName) {
                it['supplier'] = cleanedName;
              }
            }
          }
        }
      }
      notifyListeners();
    }
  }

  /// قائمة الموردين النشطين فقط (تستبعد الموردين المحظورين من أوامر الشراء الجديدة)
  List<Map<String, dynamic>> get activeSuppliersList =>
      _suppliersList.where((s) => s['status']?.toString() != 'محظور').toList();

  /// قائمة أصناف الصيدلية المفعّلة فقط (تستبعد الأصناف الموقوفة isActive == false)
  List<Map<String, dynamic>> get activePharmacyProductsList =>
      _pharmacyProductsList.where((p) => p['isActive'] != false).toList();

  /// فحص انتهاء الصلاحية بدقة (تاريخ سابق لليوم الحالي)
  static bool isDateExpired(String? rawDate) {
    final trimmed = (rawDate ?? '').trim();
    if (trimmed.isEmpty) return false;
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final expDate = DateTime(parsed.year, parsed.month, parsed.day);
    return expDate.isBefore(todayStart);
  }

  void toggleSupplierStatus(int index) {
    if (index >= 0 && index < _suppliersList.length) {
      final current = _suppliersList[index]['status'] ?? 'نشط';
      _suppliersList[index]['status'] = current == 'محظور' ? 'نشط' : 'محظور';
      notifyListeners();
    }
  }

  void deleteSupplier(int index) {
    if (index >= 0 && index < _suppliersList.length) {
      final supplierName = _suppliersList[index]['name'] ?? '';
      _suppliersList.removeAt(index);
      
      // Update pharmacy products that were linked to this supplier
      for (var product in _pharmacyProductsList) {
        if (product['supplier'] == supplierName) {
          product['supplier'] = 'غير محدد';
        }
      }
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PHARMACY PRODUCTS STATE & CRUD
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pharmacyProductsList = [
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'supplier': 'محمد خالد أبو السعود',
      'sku': 'LIP-ATV-20MG-30',
      'barcode': '6281001000011',
      'category': 'مسكنات وخافضات حرارة',
      'unitDosage': '25 مللي جرام',
      'purchasePrice': 150.0,
      'sellingPrice': 170.0,
      'isActive': true,
    },
    {
      'name': 'اموكسيسيلين',
      'activeIngredients': 'أموكسيسيلين',
      'supplier': 'أحمد علي الحربي',
      'sku': 'AMX-500MG-20',
      'barcode': '6281001000028',
      'category': 'مضادات حيوية',
      'unitDosage': '500 مللي جرام',
      'purchasePrice': 80.0,
      'sellingPrice': 100.0,
      'isActive': true,
    },
    {
      'name': 'ايبروفين',
      'activeIngredients': 'ايبروفين',
      'supplier': 'محمد خالد أبو السعود',
      'sku': 'IBU-400MG-30',
      'barcode': '6281001000035',
      'category': 'مسكنات ومطهرات',
      'unitDosage': '400 مللي جرام',
      'purchasePrice': 45.0,
      'sellingPrice': 60.0,
      'isActive': true,
    },
    {
      'name': 'بنسلين',
      'activeIngredients': 'بنسلين جي',
      'supplier': 'محمد خالد أبو السعود',
      'sku': 'PEN-1MU-10',
      'barcode': '6281001000042',
      'category': 'مضادات حيوية',
      'unitDosage': '1,000,000 وحدة',
      'purchasePrice': 120.0,
      'sellingPrice': 150.0,
      'isActive': true,
    },
  ];

  List<Map<String, dynamic>> get pharmacyProductsList => List.unmodifiable(_pharmacyProductsList);

  void addPharmacyProduct(
    String name,
    String activeIngredients,
    String supplier,
    String sku,
    double purchasePrice,
    double sellingPrice,
    bool isActive, {
    String? barcode,
    String category = 'أدوية بيطرية',
    String unitDosage = 'عبوة',
  }) {
    final cleanedName = name.trim();
    if (cleanedName.isNotEmpty) {
      final cleanedSku = sku.trim().isNotEmpty ? sku.trim() : UniqueIdGenerator.next('PRD');
      final cleanedBarcode = normalizeBarcode(barcode ?? '').isNotEmpty
          ? normalizeBarcode(barcode!)
          : generateEan13Barcode('$cleanedName-$cleanedSku');
      _pharmacyProductsList.add({
        'name': cleanedName,
        'activeIngredients': activeIngredients.trim(),
        'supplier': supplier.trim().isNotEmpty ? supplier.trim() : 'غير محدد',
        'sku': cleanedSku,
        'barcode': cleanedBarcode,
        'category': category.trim().isNotEmpty ? category.trim() : 'أدوية بيطرية',
        'unitDosage': unitDosage.trim().isNotEmpty ? unitDosage.trim() : 'عبوة',
        'purchasePrice': purchasePrice,
        'sellingPrice': sellingPrice,
        'isActive': isActive,
      });
      notifyListeners();
    }
  }

  void updatePharmacyProduct(
    int index,
    String name,
    String activeIngredients,
    String supplier,
    String sku,
    double purchasePrice,
    double sellingPrice,
    bool isActive, {
    String? barcode,
    String? category,
    String? unitDosage,
  }) {
    final cleanedName = name.trim();
    if (index >= 0 && index < _pharmacyProductsList.length && cleanedName.isNotEmpty) {
      final oldItem = _pharmacyProductsList[index];
      final oldSku = (oldItem['sku'] ?? '').toString().trim();
      final oldBarcode = (oldItem['barcode'] ?? '').toString().trim();
      final oldName = (oldItem['name'] ?? '').toString().trim();
      final cleanedSku = sku.trim().isNotEmpty ? sku.trim() : (oldSku.isNotEmpty ? oldSku : 'N/A');
      final cleanedBarcode = normalizeBarcode(barcode ?? '').isNotEmpty
          ? normalizeBarcode(barcode!)
          : (oldBarcode.isNotEmpty ? oldBarcode : generateEan13Barcode('$cleanedName-$cleanedSku'));
      final cleanedCategory = (category ?? oldItem['category'] ?? 'أدوية بيطرية').toString().trim();
      final cleanedDosage = (unitDosage ?? oldItem['unitDosage'] ?? 'عبوة').toString().trim();
      final cleanedSupplier = supplier.trim().isNotEmpty ? supplier.trim() : 'غير محدد';
      _pharmacyProductsList[index] = {
        'name': cleanedName,
        'activeIngredients': activeIngredients.trim(),
        'supplier': cleanedSupplier,
        'sku': cleanedSku,
        'barcode': cleanedBarcode,
        'category': cleanedCategory,
        'unitDosage': cleanedDosage,
        'purchasePrice': purchasePrice,
        'sellingPrice': sellingPrice,
        'isActive': isActive,
      };
      final lookupSku = (cleanedSku != 'N/A') ? cleanedSku : (oldSku != 'N/A' ? oldSku : null);
      final mwIdx = _findInventoryIndex(
        _mainWarehouseInventoryList,
        barcode: cleanedBarcode.isNotEmpty ? cleanedBarcode : oldBarcode,
        sku: lookupSku,
        name: oldName.isNotEmpty ? oldName : cleanedName,
      );
      if (mwIdx != -1) {
        _mainWarehouseInventoryList[mwIdx]['name'] = cleanedName;
        if (cleanedSku != 'N/A') _mainWarehouseInventoryList[mwIdx]['sku'] = cleanedSku;
        if (cleanedBarcode.isNotEmpty) _mainWarehouseInventoryList[mwIdx]['barcode'] = cleanedBarcode;
        if (purchasePrice > 0) _mainWarehouseInventoryList[mwIdx]['costPrice'] = purchasePrice;
        if (sellingPrice > 0) _mainWarehouseInventoryList[mwIdx]['sellingPrice'] = sellingPrice;
        _mainWarehouseInventoryList[mwIdx]['supplier'] = cleanedSupplier;
      }
      final phIdx = _findInventoryIndex(
        _pharmacyInventoryList,
        barcode: cleanedBarcode.isNotEmpty ? cleanedBarcode : oldBarcode,
        sku: lookupSku,
        name: oldName.isNotEmpty ? oldName : cleanedName,
      );
      if (phIdx != -1) {
        _pharmacyInventoryList[phIdx]['name'] = cleanedName;
        if (cleanedSku != 'N/A') _pharmacyInventoryList[phIdx]['sku'] = cleanedSku;
        if (cleanedBarcode.isNotEmpty) _pharmacyInventoryList[phIdx]['barcode'] = cleanedBarcode;
        if (sellingPrice > 0) _pharmacyInventoryList[phIdx]['sellingPrice'] = sellingPrice;
        if (purchasePrice > 0) _pharmacyInventoryList[phIdx]['costPrice'] = purchasePrice;
      }
      notifyListeners();
    }
  }

  void deletePharmacyProduct(int index) {
    if (index >= 0 && index < _pharmacyProductsList.length) {
      _pharmacyProductsList.removeAt(index);
      notifyListeners();
    }
  }

  void toggleProductStatus(int index) {
    if (index >= 0 && index < _pharmacyProductsList.length) {
      _pharmacyProductsList[index]['isActive'] = !(_pharmacyProductsList[index]['isActive'] ?? false);
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // MEDICAL TESTS STATE & CRUD
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _medicalTestsList = [
    {'name': 'تحليل فصيلة دم', 'species': 'إبل', 'price': 23.0},
    {'name': 'تحليل فصيلة دم', 'species': 'ماعز', 'price': 23.0},
    {'name': 'تحليل فصيلة دم', 'species': 'خراف', 'price': 23.0},
    {'name': 'تحليل فصيلة دم', 'species': 'قطط', 'price': 23.0},
    {'name': 'تحليل صورة دم كاملة (CBC)', 'species': 'إبل', 'price': 50.0},
  ];

  List<Map<String, dynamic>> get medicalTestsList => List.unmodifiable(_medicalTestsList);

  void addMedicalTest(String name, String species, double price) {
    final cleanedName = name.trim();
    if (cleanedName.isNotEmpty) {
      _medicalTestsList.add({
        'name': cleanedName,
        'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
        'price': price,
      });
      notifyListeners();
    }
  }

  void updateMedicalTest(int index, String name, String species, double price) {
    final cleanedName = name.trim();
    if (index >= 0 && index < _medicalTestsList.length && cleanedName.isNotEmpty) {
      _medicalTestsList[index] = {
        'name': cleanedName,
        'species': species.trim().isNotEmpty ? species.trim() : 'غير محدد',
        'price': price,
      };
      notifyListeners();
    }
  }

  void deleteMedicalTest(int index) {
    if (index >= 0 && index < _medicalTestsList.length) {
      _medicalTestsList.removeAt(index);
      notifyListeners();
    }
  }

  void syncMedicalTestFromLabDef({
    String? oldNameAr,
    required String newNameAr,
    required String species,
    required double price,
  }) {
    final cleanedNew = newNameAr.trim();
    if (cleanedNew.isEmpty) return;
    final cleanOld = (oldNameAr ?? '').trim();
    final idx = _medicalTestsList.indexWhere((t) {
      final n = (t['name'] ?? '').toString().trim();
      return (cleanOld.isNotEmpty && n == cleanOld) || n == cleanedNew;
    });
    if (idx != -1) {
      _medicalTestsList[idx] = {
        'name': cleanedNew,
        'species': species.trim().isNotEmpty ? species.trim() : (_medicalTestsList[idx]['species'] ?? 'الكل'),
        'price': price,
      };
    } else {
      _medicalTestsList.add({
        'name': cleanedNew,
        'species': species.trim().isNotEmpty ? species.trim() : 'الكل',
        'price': price,
      });
    }
    notifyListeners();
  }

  void deleteMedicalTestByName(String name) {
    final clean = name.trim().toLowerCase();
    if (clean.isEmpty) return;
    final before = _medicalTestsList.length;
    _medicalTestsList.removeWhere((t) => (t['name'] ?? '').toString().trim().toLowerCase() == clean);
    if (_medicalTestsList.length != before) {
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PHARMACY INVENTORY STATE
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pharmacyInventoryList = [
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'category': 'مسكنات وخافضات حرارة',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'barcode': '6281001000011',
      'availableQty': 95,
      'reorderPoint': 150,
      'costPrice': 150.0,
      'sellingPrice': 170.0,
      'batchNo': 'BATCH-9812',
      'expiryDate': '2027-11-15',
    },
    {
      'name': 'اموكسيسيلين',
      'activeIngredients': 'أموكسيسيلين',
      'category': 'مضادات حيوية',
      'minStockLevel': 10,
      'unitDosage': '500 مللي جرام',
      'sku': 'AMX-500MG-20',
      'barcode': '6281001000028',
      'availableQty': 50,
      'reorderPoint': 30,
      'costPrice': 80.0,
      'sellingPrice': 100.0,
      'batchNo': 'BATCH-4410',
      'expiryDate': '2026-12-30',
    },
    {
      'name': 'ايبروفين',
      'activeIngredients': 'ايبروفين',
      'category': 'مسكنات ومطهرات',
      'minStockLevel': 15,
      'unitDosage': '400 مللي جرام',
      'sku': 'IBU-400MG-30',
      'barcode': '6281001000035',
      'availableQty': 120,
      'reorderPoint': 50,
      'costPrice': 45.0,
      'sellingPrice': 60.0,
      'batchNo': 'BATCH-2201',
      'expiryDate': '2027-09-10',
    },
    {
      'name': 'بنسلين',
      'activeIngredients': 'بنسلين جي',
      'category': 'مضادات حيوية',
      'minStockLevel': 5,
      'unitDosage': '1,000,000 وحدة',
      'sku': 'PEN-1MU-10',
      'barcode': '6281001000042',
      'availableQty': 25,
      'reorderPoint': 15,
      'costPrice': 120.0,
      'sellingPrice': 150.0,
      'batchNo': 'BATCH-1102',
      'expiryDate': '2026-08-30',
    },
    {
      'name': 'ميترونيدازول',
      'activeIngredients': 'ميترونيدازول',
      'category': 'مضادات حيوية وطفيليات',
      'minStockLevel': 10,
      'unitDosage': '250 مللي جرام',
      'sku': 'MET-250MG-20',
      'barcode': '6281001000059',
      'availableQty': 80,
      'reorderPoint': 40,
      'costPrice': 30.0,
      'sellingPrice': 45.0,
      'batchNo': 'BATCH-9812',
      'expiryDate': '2028-12-15',
    },
    {
      'name': 'سيفالكسين',
      'activeIngredients': 'سيفالكسين',
      'category': 'مضادات حيوية',
      'minStockLevel': 10,
      'unitDosage': '500 مللي جرام',
      'sku': 'CEF-500MG-20',
      'barcode': '6281001000066',
      'availableQty': 60,
      'reorderPoint': 30,
      'costPrice': 65.0,
      'sellingPrice': 90.0,
      'batchNo': 'BATCH-6601',
      'expiryDate': '2027-09-30',
    },
    {
      'name': 'دوكسيسايكلين',
      'activeIngredients': 'دوكسيسايكلين',
      'category': 'مضادات حيوية',
      'minStockLevel': 10,
      'unitDosage': '100 مللي جرام',
      'sku': 'DOX-100MG-20',
      'barcode': '6281001000073',
      'availableQty': 45,
      'reorderPoint': 25,
      'costPrice': 55.0,
      'sellingPrice': 80.0,
      'batchNo': 'BATCH-7703',
      'expiryDate': '2027-10-15',
    },
  ];

  List<Map<String, dynamic>> get pharmacyInventoryList => List.unmodifiable(_pharmacyInventoryList);

  /// مطابقة ذكية للأصناف بالباركود أو SKU أو الاسم بين دليل الأدوية والمخزن الرئيسي ومخزون الصيدلية
  String _canonicalMedKey(String raw) {
    final s = stripScopeSuffix(raw).trim().toLowerCase();
    if (s.contains('panadol') || s.contains('بانادول') || s.contains('بنادول')) return 'panadol';
    if (s.contains('amoxicillin') || s.contains('amoxil') || s.contains('اموكسيسيلين') || s.contains('أموكسيسيلين')) return 'amoxicillin';
    if (s.contains('ibuprofen') || s.contains('ايبروفين') || s.contains('إيبوبروفين') || s.contains('بروفين')) return 'ibuprofen';
    if (s.contains('penicillin') || s.contains('بنسلين')) return 'penicillin';
    if (s.contains('metronidazole') || s.contains('ميترونيدازول') || s.contains('فلاجيل')) return 'metronidazole';
    if (s.contains('cefalexin') || s.contains('سيفالكسين')) return 'cefalexin';
    if (s.contains('doxycycline') || s.contains('دوكسيسايكلين')) return 'doxycycline';
    if (s.contains('فيتامين') && s.contains('حيوان')) return 'vet_vitamins';
    return s;
  }

  int _findInventoryIndex(
    List<Map<String, dynamic>> list, {
    String? barcode,
    String? sku,
    required String name,
  }) {
    final cleanBarcode = normalizeBarcode(barcode ?? '').toLowerCase();
    if (cleanBarcode.isNotEmpty && cleanBarcode != 'n/a') {
      final byBarcode = list.indexWhere((e) {
        if (normalizeBarcode((e['barcode'] ?? '').toString()).toLowerCase() == cleanBarcode) return true;
        final rawBatches = e['batches'];
        if (rawBatches is List) {
          return rawBatches.any((b) =>
              b is Map && normalizeBarcode((b['barcode'] ?? '').toString()).toLowerCase() == cleanBarcode);
        }
        return false;
      });
      if (byBarcode != -1) return byBarcode;
    }

    final cleanSku = (sku ?? '').trim().toLowerCase();
    if (cleanSku.isNotEmpty && cleanSku != 'n/a') {
      final bySku = list.indexWhere((e) => (e['sku'] ?? '').toString().trim().toLowerCase() == cleanSku);
      if (bySku != -1) return bySku;
    }

    final cleanName = stripScopeSuffix(name).trim().toLowerCase();
    if (cleanName.isNotEmpty) {
      final byExact = list.indexWhere((e) => stripScopeSuffix((e['name'] ?? '').toString()).trim().toLowerCase() == cleanName);
      if (byExact != -1) return byExact;

      final key = _canonicalMedKey(cleanName);
      if (key.isNotEmpty) {
        return list.indexWhere((e) => _canonicalMedKey((e['name'] ?? '').toString()) == key);
      }
    }
    return -1;
  }

  String _computeStockStatus(int qty, int minLevel, [String? existingStatus]) {
    if (qty <= 0) return 'غير متوفر';
    if (qty < minLevel) return 'منخفض';
    if (existingStatus == 'منتهي الصلاحية قريباً') return existingStatus!;
    return 'متوفر';
  }

  /// استرجاع كامل تفاصيل الدواء والمخزون من خلال قراءة الباركود (أو SKU)
  Map<String, dynamic>? findMedicineByBarcode(String rawCode) {
    final code = normalizeBarcode(rawCode);
    if (code.isEmpty) return null;

    int phIdx = _findInventoryIndex(_pharmacyInventoryList, barcode: code, sku: code, name: '');
    int mwIdx = _findInventoryIndex(_mainWarehouseInventoryList, barcode: code, sku: code, name: '');
    int prIdx = _findInventoryIndex(_pharmacyProductsList, barcode: code, sku: code, name: '');

    if (phIdx == -1 && mwIdx == -1 && prIdx == -1) return null;

    final seedItem = phIdx != -1
        ? _pharmacyInventoryList[phIdx]
        : (mwIdx != -1 ? _mainWarehouseInventoryList[mwIdx] : _pharmacyProductsList[prIdx]);
    final refName = (seedItem['name'] ?? '').toString();
    final refSku = seedItem['sku']?.toString();

    if (phIdx == -1 && refName.isNotEmpty) {
      phIdx = _findInventoryIndex(_pharmacyInventoryList, sku: refSku, name: refName);
    }
    if (mwIdx == -1 && refName.isNotEmpty) {
      mwIdx = _findInventoryIndex(_mainWarehouseInventoryList, sku: refSku, name: refName);
    }
    if (prIdx == -1 && refName.isNotEmpty) {
      prIdx = _findInventoryIndex(_pharmacyProductsList, sku: refSku, name: refName);
    }

    final ph = phIdx != -1 ? _pharmacyInventoryList[phIdx] : null;
    final mw = mwIdx != -1 ? _mainWarehouseInventoryList[mwIdx] : null;
    final pr = prIdx != -1 ? _pharmacyProductsList[prIdx] : null;

    final name = (ph?['name'] ?? pr?['name'] ?? mw?['name'] ?? refName).toString();
    final resolvedBarcode = (ph?['barcode'] ?? mw?['barcode'] ?? pr?['barcode'] ?? code).toString();
    final resolvedSku = (ph?['sku'] ?? pr?['sku'] ?? mw?['sku'] ?? '').toString();
    final sellingPrice = getProductSellingPrice(name, barcode: resolvedBarcode, sku: resolvedSku, fallback: 0.0);
    final purchasePrice = getProductCostPrice(name, barcode: resolvedBarcode, sku: resolvedSku, fallback: 0.0);

    return {
      'name': name,
      'barcode': resolvedBarcode,
      'sku': resolvedSku,
      'activeIngredients': (ph?['activeIngredients'] ?? pr?['activeIngredients'] ?? mw?['activeIngredients'] ?? '').toString(),
      'category': (mw?['category'] ?? ph?['category'] ?? pr?['category'] ?? 'أدوية بيطرية').toString(),
      'unitDosage': (ph?['unitDosage'] ?? pr?['unitDosage'] ?? mw?['unit'] ?? 'عبوة').toString(),
      'unit': (mw?['unit'] ?? ph?['unitDosage'] ?? 'علبة').toString(),
      'supplier': (pr?['supplier'] ?? mw?['supplier'] ?? 'غير محدد').toString(),
      'batchNo': (ph?['batchNo'] ?? mw?['batchNo'] ?? '').toString(),
      'expiryDate': (ph?['expiryDate'] ?? mw?['expiryDate'] ?? '').toString(),
      'pharmacyQty': ph != null ? SafeCast.toInt(ph['availableQty']) : 0,
      'warehouseQty': mw != null ? SafeCast.toInt(mw['mainQty']) : 0,
      'sellingPrice': sellingPrice,
      'purchasePrice': purchasePrice,
      'inPharmacy': ph != null,
      'inWarehouse': mw != null,
      'inCatalog': pr != null,
    };
  }

  /// توحيد باركود كل صنف عند الحفظ أو الاستعادة القديمة
  void _ensureDefaultBarcodes() {
    for (int i = 0; i < _pharmacyProductsList.length; i++) {
      final p = _pharmacyProductsList[i];
      if ((p['barcode'] ?? '').toString().trim().isEmpty) {
        p['barcode'] = generateEan13Barcode('${p['sku']}-${p['name']}-$i');
      }
    }
    for (int i = 0; i < _pharmacyInventoryList.length; i++) {
      final ph = _pharmacyInventoryList[i];
      if ((ph['barcode'] ?? '').toString().trim().isEmpty) {
        final matchPr = _findInventoryIndex(_pharmacyProductsList, sku: ph['sku']?.toString(), name: (ph['name'] ?? '').toString());
        final matchMw = _findInventoryIndex(_mainWarehouseInventoryList, sku: ph['sku']?.toString(), name: (ph['name'] ?? '').toString());
        ph['barcode'] = (matchPr != -1 ? _pharmacyProductsList[matchPr]['barcode'] : null) ??
            (matchMw != -1 ? _mainWarehouseInventoryList[matchMw]['barcode'] : null) ??
            generateEan13Barcode('${ph['sku']}-${ph['name']}-$i');
      }
    }
    for (int i = 0; i < _mainWarehouseInventoryList.length; i++) {
      final mw = _mainWarehouseInventoryList[i];
      if ((mw['barcode'] ?? '').toString().trim().isEmpty) {
        final matchPr = _findInventoryIndex(_pharmacyProductsList, sku: mw['sku']?.toString(), name: (mw['name'] ?? '').toString());
        final matchPh = _findInventoryIndex(_pharmacyInventoryList, sku: mw['sku']?.toString(), name: (mw['name'] ?? '').toString());
        mw['barcode'] = (matchPr != -1 ? _pharmacyProductsList[matchPr]['barcode'] : null) ??
            (matchPh != -1 ? _pharmacyInventoryList[matchPh]['barcode'] : null) ??
            generateEan13Barcode('${mw['sku']}-${mw['name']}-$i');
      }
    }
  }

  double getProductSellingPrice(String name, {String? barcode, String? sku, double fallback = 50.0}) {
    final pIdx = _findInventoryIndex(_pharmacyProductsList, barcode: barcode, sku: sku, name: name);
    if (pIdx != -1) {
      final v = (_pharmacyProductsList[pIdx]['sellingPrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    final phIdx = _findInventoryIndex(_pharmacyInventoryList, barcode: barcode, sku: sku, name: name);
    if (phIdx != -1) {
      final v = (_pharmacyInventoryList[phIdx]['sellingPrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    final mwIdx = _findInventoryIndex(_mainWarehouseInventoryList, barcode: barcode, sku: sku, name: name);
    if (mwIdx != -1) {
      final v = (_mainWarehouseInventoryList[mwIdx]['sellingPrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    return fallback;
  }

  double getProductCostPrice(String name, {String? barcode, String? sku, double fallback = 0.0}) {
    final mwIdx = _findInventoryIndex(_mainWarehouseInventoryList, barcode: barcode, sku: sku, name: name);
    if (mwIdx != -1) {
      final v = (_mainWarehouseInventoryList[mwIdx]['costPrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    final phIdx = _findInventoryIndex(_pharmacyInventoryList, barcode: barcode, sku: sku, name: name);
    if (phIdx != -1) {
      final v = (_pharmacyInventoryList[phIdx]['costPrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    final pIdx = _findInventoryIndex(_pharmacyProductsList, barcode: barcode, sku: sku, name: name);
    if (pIdx != -1) {
      final v = (_pharmacyProductsList[pIdx]['purchasePrice'] as num?)?.toDouble() ?? 0.0;
      if (v > 0) return v;
    }
    return fallback;
  }

  int getPharmacyAvailableQty(String name, {String? barcode, String? sku}) {
    final idx = _findInventoryIndex(_pharmacyInventoryList, barcode: barcode, sku: sku, name: name);
    if (idx == -1) return 0;
    return (_pharmacyInventoryList[idx]['availableQty'] as num?)?.toInt() ?? 0;
  }

  int getMainWarehouseAvailableQty(String name, {String? barcode, String? sku}) {
    final idx = _findInventoryIndex(_mainWarehouseInventoryList, barcode: barcode, sku: sku, name: name);
    if (idx == -1) return 0;
    return (_mainWarehouseInventoryList[idx]['mainQty'] as num?)?.toInt() ?? 0;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // BARCODE SCANNER DEVICES REGISTRY & SCAN LOG (تعريف أجهزة الماسح الضوئي وسجل القراءات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _barcodeScanners = [
    {
      'id': 'SCN-PHM-01',
      'name': 'ماسح الصيدلية الرئيسي (Honeywell Xenon 1950)',
      'department': 'pharmacy',
      'connectionType': 'USB HID (لوحة مفاتيح)',
      'portOrAddress': 'USB-HID-01',
      'prefix': '',
      'suffix': 'Enter',
      'status': 'متصل وجاهز',
      'isDefault': true,
      'requireScanOnDispense': false,
      'autoAddOnScan': true,
      'totalScans': 142,
      'lastScannedCode': '6281001000011',
      'lastScannedAt': '2026-08-27T09:15:00',
    },
    {
      'id': 'SCN-MW-01',
      'name': 'ماسح استلام المخزن الرئيسي (Zebra DS2208)',
      'department': 'warehouse',
      'connectionType': 'Bluetooth / USB HID',
      'portOrAddress': 'COM3 / BT-01',
      'prefix': '',
      'suffix': 'Enter',
      'status': 'متصل وجاهز',
      'isDefault': true,
      'requireScanOnDispense': false,
      'autoAddOnScan': true,
      'totalScans': 89,
      'lastScannedCode': '6281001000028',
      'lastScannedAt': '2026-08-27T08:40:00',
    },
  ];

  final List<Map<String, dynamic>> _barcodeScanLogs = [
    {
      'id': 'SCN-LOG-001',
      'timestamp': '2026-08-27T09:15:00',
      'barcode': '6281001000011',
      'itemName': 'بانادول',
      'action': 'صرف صيدلية',
      'qty': 2,
      'referenceId': '1231-0981-1209-6709',
      'scannerId': 'SCN-PHM-01',
      'scannerName': 'ماسح الصيدلية الرئيسي (Honeywell Xenon 1950)',
      'status': 'مطابق',
      'operatorName': 'د. سارة الصيدلانية',
    },
  ];

  List<Map<String, dynamic>> get barcodeScanners => List.unmodifiable(_barcodeScanners);
  List<Map<String, dynamic>> get barcodeScanLogs => List.unmodifiable(_barcodeScanLogs);

  Map<String, dynamic>? getActiveScannerForDepartment(String department) {
    final deptScanners = _barcodeScanners.where((s) => s['department'] == department).toList();
    if (deptScanners.isEmpty) {
      return _barcodeScanners.isNotEmpty ? _barcodeScanners.first : null;
    }
    for (final s in deptScanners) {
      if (s['isDefault'] == true && s['status'] == 'متصل وجاهز') return s;
    }
    for (final s in deptScanners) {
      if (s['status'] == 'متصل وجاهز') return s;
    }
    for (final s in deptScanners) {
      if (s['isDefault'] == true) return s;
    }
    return deptScanners.first;
  }

  String cleanScannedCode(String rawInput, {String? scannerId, String? department}) {
    String code = rawInput.replaceAll(RegExp(r'[\r\n\t]+'), '').trim();
    Map<String, dynamic>? scanner;
    if (scannerId != null) {
      final idx = _barcodeScanners.indexWhere((s) => s['id'] == scannerId);
      if (idx != -1) scanner = _barcodeScanners[idx];
    } else if (department != null) {
      scanner = getActiveScannerForDepartment(department);
    }
    if (scanner != null) {
      final prefix = (scanner['prefix'] ?? '').toString();
      if (prefix.isNotEmpty && code.startsWith(prefix)) {
        code = code.substring(prefix.length);
      }
      final suffix = (scanner['suffix'] ?? '').toString();
      if (suffix.isNotEmpty && suffix != 'Enter' && suffix != 'Tab' && code.endsWith(suffix)) {
        code = code.substring(0, code.length - suffix.length);
      }
    }
    return code.trim();
  }

  void logBarcodeEvent({
    required String barcode,
    required String itemName,
    required String action,
    required int qty,
    required String referenceId,
    String? scannerId,
    String status = 'مطابق',
    String operatorName = 'مستخدم النظام',
  }) {
    Map<String, dynamic>? scanner;
    if (scannerId != null) {
      final idx = _barcodeScanners.indexWhere((s) => s['id'] == scannerId);
      if (idx != -1) scanner = _barcodeScanners[idx];
    } else {
      final dept = action.contains('مورد') || action.contains('مخزن') ? 'warehouse' : 'pharmacy';
      scanner = getActiveScannerForDepartment(dept);
    }
    final nowIso = DateTime.now().toIso8601String();
    if (scanner != null) {
      scanner['totalScans'] = SafeCast.toInt(scanner['totalScans']) + 1;
      scanner['lastScannedCode'] = barcode;
      scanner['lastScannedAt'] = nowIso;
    }
    _barcodeScanLogs.insert(0, {
      'id': UniqueIdGenerator.next('SCNLOG'),
      'timestamp': nowIso,
      'barcode': barcode,
      'itemName': itemName,
      'action': action,
      'qty': qty,
      'referenceId': referenceId,
      'scannerId': scanner?['id'] ?? 'MANUAL',
      'scannerName': scanner?['name'] ?? 'إدخال يدوي',
      'status': status,
      'operatorName': operatorName,
    });
    if (_barcodeScanLogs.length > 250) {
      _barcodeScanLogs.removeRange(250, _barcodeScanLogs.length);
    }
  }

  String addBarcodeScanner({
    required String name,
    required String department,
    required String connectionType,
    required String portOrAddress,
    String prefix = '',
    String suffix = 'Enter',
    bool isDefault = false,
    bool requireScanOnDispense = false,
    bool autoAddOnScan = true,
  }) {
    final id = UniqueIdGenerator.next(department == 'pharmacy' ? 'SCN-PHM' : (department == 'warehouse' ? 'SCN-MW' : 'SCN-LAB'));
    if (isDefault) {
      for (final s in _barcodeScanners) {
        if (s['department'] == department) s['isDefault'] = false;
      }
    }
    _barcodeScanners.insert(0, {
      'id': id,
      'name': name.trim(),
      'department': department,
      'connectionType': connectionType,
      'portOrAddress': portOrAddress.trim().isNotEmpty ? portOrAddress.trim() : 'USB-HID',
      'prefix': prefix,
      'suffix': suffix,
      'status': 'متصل وجاهز',
      'isDefault': isDefault || _barcodeScanners.where((s) => s['department'] == department).isEmpty,
      'requireScanOnDispense': requireScanOnDispense,
      'autoAddOnScan': autoAddOnScan,
      'totalScans': 0,
      'lastScannedCode': '',
      'lastScannedAt': '',
    });
    notifyListeners();
    return id;
  }

  void updateBarcodeScanner(
    String id, {
    required String name,
    required String department,
    required String connectionType,
    required String portOrAddress,
    String prefix = '',
    String suffix = 'Enter',
    bool requireScanOnDispense = false,
    bool autoAddOnScan = true,
  }) {
    final idx = _barcodeScanners.indexWhere((s) => s['id'] == id);
    if (idx == -1) return;
    _barcodeScanners[idx]['name'] = name.trim();
    _barcodeScanners[idx]['department'] = department;
    _barcodeScanners[idx]['connectionType'] = connectionType;
    _barcodeScanners[idx]['portOrAddress'] = portOrAddress.trim();
    _barcodeScanners[idx]['prefix'] = prefix;
    _barcodeScanners[idx]['suffix'] = suffix;
    _barcodeScanners[idx]['requireScanOnDispense'] = requireScanOnDispense;
    _barcodeScanners[idx]['autoAddOnScan'] = autoAddOnScan;
    notifyListeners();
  }

  void toggleScannerConnection(String id) {
    final idx = _barcodeScanners.indexWhere((s) => s['id'] == id);
    if (idx == -1) return;
    final curr = _barcodeScanners[idx]['status'] == 'متصل وجاهز';
    _barcodeScanners[idx]['status'] = curr ? 'غير متصل' : 'متصل وجاهز';
    notifyListeners();
  }

  void setDefaultScanner(String id) {
    final idx = _barcodeScanners.indexWhere((s) => s['id'] == id);
    if (idx == -1) return;
    final dept = _barcodeScanners[idx]['department'];
    for (final s in _barcodeScanners) {
      if (s['department'] == dept) {
        s['isDefault'] = s['id'] == id;
      }
    }
    notifyListeners();
  }

  void deleteBarcodeScanner(String id) {
    _barcodeScanners.removeWhere((s) => s['id'] == id);
    notifyListeners();
  }

  void updatePharmacyItemReorderLevel(int index, int newReorderPoint) {
    if (index >= 0 && index < _pharmacyInventoryList.length) {
      _pharmacyInventoryList[index]['reorderPoint'] = newReorderPoint;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // BRANCH SUPPLY ORDERS STATE (إمداد الصيدليات من المخزن الرئيسي)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _supplyOrdersList = [
    {
      'id': '1231-0981-1209-6709',
      'date': '2 - 8 - 2026',
      'branchName': 'صيدلية المبادئ البيطرية',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'department': 'pharmacy',
      'status': 'معلق',
      'items': [
        {
          'id': 1,
          'name': 'Amoxicillin',
          'sku': 'MW-AMX-250',
          'barcode': '6281001000028',
          'qty': 250,
          'unit': 'وحدة',
          'batchNo': 'BATCH-4410',
          'expiryDate': '2026-12-30',
        },
      ]
    },
    {
      'id': '1231-0981-1209-6710',
      'date': '2 - 8 - 2026',
      'branchName': 'صيدلية المبادئ البيطرية',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'department': 'pharmacy',
      'status': 'معلق',
      'items': [
        {
          'id': 1,
          'name': 'Panadol',
          'sku': 'MW-PAN-500',
          'barcode': '6281001000011',
          'qty': 150,
          'unit': 'علبة',
          'batchNo': 'BATCH-9812',
          'expiryDate': '2027-11-15',
        },
        {
          'id': 2,
          'name': 'Ibuprofen',
          'sku': 'MW-IBU-400',
          'barcode': '6281001000035',
          'qty': 30,
          'unit': 'عبوة',
          'batchNo': 'BATCH-2201',
          'expiryDate': '2026-09-10',
        },
      ]
    },
    {
      'id': '1231-0981-1209-6711',
      'date': '2 - 8 - 2026',
      'branchName': 'صيدلية المبادئ البيطرية',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'department': 'pharmacy',
      'status': 'تم الصرف',
      'items': [
        {
          'id': 1,
          'name': 'Penicillin',
          'sku': 'MW-PEN-INJ',
          'barcode': '6281001000042',
          'qty': 10,
          'unit': 'حقنة',
          'batchNo': 'BATCH-1102',
          'expiryDate': '2026-08-30',
        },
      ]
    },
  ];

  List<Map<String, dynamic>> get supplyOrdersList => List.unmodifiable(_supplyOrdersList);
  List<Map<String, dynamic>> get lowStockPharmacyItems => _pharmacyInventoryList
      .where((i) => ((i['availableQty'] as num?)?.toInt() ?? 0) <= ((i['reorderPoint'] as num?)?.toInt() ?? 0))
      .toList();
  List<Map<String, dynamic>> get pendingSupplyOrders =>
      _supplyOrdersList.where((o) => o['status'] == 'معلق').toList();
  List<Map<String, dynamic>> get labSupplyOrders =>
      _supplyOrdersList.where((o) => o['department'] == 'lab').toList();
  List<Map<String, dynamic>> get pendingLabSupplyOrders =>
      _supplyOrdersList.where((o) => o['status'] == 'معلق' && o['department'] == 'lab').toList();
  List<Map<String, dynamic>> get dispatchedLabSupplyOrders =>
      _supplyOrdersList.where((o) => o['status'] == 'تم الصرف' && o['department'] == 'lab').toList();

  void addSupplyOrder(
    String orderId,
    String branchName,
    String branchLocation,
    String branchPhone,
    List<Map<String, dynamic>> items, {
    String department = 'pharmacy',
  }) {
    if (_supplyOrdersList.any((order) => order['id'] == orderId)) {
      throw Exception('رقم طلب الإمداد $orderId مسجّل مسبقاً');
    }
    _supplyOrdersList.insert(0, {
      'id': orderId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'branchName': branchName,
      'branchLocation': branchLocation,
      'branchPhone': branchPhone,
      'department': department,
      'status': 'معلق',
      'items': items.map(Map<String, dynamic>.of).toList(),
    });
    notifyListeners();
  }

  /// صرف طلبية الإمداد من المخزن الرئيسي مع التحقق الفعلي وخصم الكميات
  /// يُرجع null عند النجاح أو رسالة خطأ عند عدم توفر رصيد كافٍ
  String? dispatchSupplyOrder(String orderId, {void Function(double totalCost)? postTransfer}) {
    final idx = _supplyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) return 'الطلبية غير موجودة';
    if (_supplyOrdersList[idx]['status'] != 'معلق') return 'تم صرف هذه الطلبية مسبقاً';

    final items = (_supplyOrdersList[idx]['items'] as List).cast<Map<String, dynamic>>();
    if (items.isEmpty) return 'طلب الإمداد لا يحتوي على أصناف';

    // التحقق أولاً من توفر كل الأصناف بالمخزن الرئيسي مع تجميع الكميات المكررة لنفس الصنف
    final Map<int, int> requiredByMwIdx = {};
    for (final it in items) {
      final qty = SafeCast.toInt(it['qty']);
      if (qty <= 0) {
        return 'الكمية المطلوبة للصنف "${it['name']}" غير صالحة';
      }
      final mwIdx = _findInventoryIndex(
        _mainWarehouseInventoryList,
        barcode: it['barcode']?.toString(),
        sku: it['sku']?.toString(),
        name: (it['name'] ?? '').toString(),
      );
      if (mwIdx == -1) {
        return 'الصنف "${it['name']}" غير مسجل في المخزن الرئيسي';
      }
      requiredByMwIdx[mwIdx] = (requiredByMwIdx[mwIdx] ?? 0) + qty;
    }
    for (final entry in requiredByMwIdx.entries) {
      final mwItemCheck = _mainWarehouseInventoryList[entry.key];
      final totalQty = entry.value;
      final available = SafeCast.toInt(mwItemCheck['mainQty']);
      if (available < totalQty) {
        return 'الكمية المتاحة من "${mwItemCheck['name']}" في المخزن الرئيسي ($available) أقل من المطلوب ($totalQty)';
      }
      // التحقق من توفر كمية صالحة (غير منتهية الصلاحية) وفق FEFO
      final rawCheckBatches = mwItemCheck['batches'];
      if (rawCheckBatches is List && rawCheckBatches.isNotEmpty) {
        final validBatchQty = rawCheckBatches
            .whereType<Map>()
            .where((b) => !isDateExpired(b['expiryDate']?.toString()))
            .fold<int>(0, (s, b) => s + SafeCast.toInt(b['qty']));
        if (validBatchQty < totalQty) {
          return 'الكمية الصالحة (غير منتهية الصلاحية) من "${mwItemCheck['name']}" ($validBatchQty) أقل من المطلوب ($totalQty)';
        }
      } else if (isDateExpired(mwItemCheck['expiryDate']?.toString())) {
        return 'لا يمكن صرف الصنف "${mwItemCheck['name']}" لانتهاء صلاحيته (${mwItemCheck['expiryDate']})';
      }
    }

    final stockAfterDispatch = <int, Map<String, dynamic>>{};
    final dispatchedItems = <Map<String, dynamic>>[];
    // تجهيز الخصم وفق أقرب صلاحية صالحة قبل ترحيل التحويل المخزني.
    for (final item in items) {
      final it = Map<String, dynamic>.of(item);
      final qty = SafeCast.toInt(it['qty']);
      final mwIdx = _findInventoryIndex(
        _mainWarehouseInventoryList,
        barcode: it['barcode']?.toString(),
        sku: it['sku']?.toString(),
        name: (it['name'] ?? '').toString(),
      );
      if (mwIdx != -1) {
        final mwItem = stockAfterDispatch.putIfAbsent(mwIdx, () => Map<String, dynamic>.of(_mainWarehouseInventoryList[mwIdx]));
        final newQty = SafeCast.toInt(mwItem['mainQty']) - qty;
        final minLevel = SafeCast.toInt(mwItem['minStockLevel'], 50);
        mwItem['mainQty'] = newQty;
        mwItem['status'] = _computeStockStatus(newQty, minLevel, mwItem['status']?.toString());

        String dispatchedBatch = (mwItem['batchNo'] ?? it['batchNo'] ?? '').toString();
        String dispatchedExpiry = (mwItem['expiryDate'] ?? it['expiryDate'] ?? '').toString();
        double dispatchedCost = SafeCast.toDouble(mwItem['costPrice']);
        final allocations = <Map<String, dynamic>>[];
        var lineCost = qty * dispatchedCost;

        final rawBatches = mwItem['batches'];
        if (rawBatches is List && rawBatches.isNotEmpty) {
          final batches = rawBatches.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
          batches.sort((a, b) => (a['expiryDate'] ?? '9999-12-31').toString().compareTo((b['expiryDate'] ?? '9999-12-31').toString()));
          int remain = qty;
          double totalBatchCost = 0.0;
          int deductedTotal = 0;
          String? firstBatch;
          String? firstExp;
          for (final b in batches) {
            if (isDateExpired(b['expiryDate']?.toString())) continue;
            final bQty = SafeCast.toInt(b['qty']);
            if (bQty <= 0 || remain <= 0) continue;
            final take = remain <= bQty ? remain : bQty;
            b['qty'] = bQty - take;
            remain -= take;
            deductedTotal += take;
            totalBatchCost += take * SafeCast.toDouble(b['costPrice'], dispatchedCost);
            allocations.add({...b, 'qty': take, 'costPrice': SafeCast.toDouble(b['costPrice'], dispatchedCost)});
            firstBatch ??= (b['batchNo'] ?? '').toString();
            firstExp ??= (b['expiryDate'] ?? '').toString();
          }
          batches.removeWhere((b) => SafeCast.toInt(b['qty']) <= 0);
          mwItem['batches'] = batches;
          if (firstBatch != null && firstBatch.isNotEmpty) dispatchedBatch = firstBatch;
          if (firstExp != null && firstExp.isNotEmpty) dispatchedExpiry = firstExp;
          if (deductedTotal > 0) {
            lineCost = totalBatchCost;
            dispatchedCost = SafeCast.roundMoney(totalBatchCost / deductedTotal);
          }
        } else {
          allocations.add({'batchNo': dispatchedBatch, 'expiryDate': dispatchedExpiry, 'qty': qty, 'costPrice': dispatchedCost});
        }

        it['sku'] = mwItem['sku'];
        it['barcode'] = (it['barcode'] ?? mwItem['barcode'] ?? '').toString();
        it['activeIngredients'] = (mwItem['activeIngredients'] ?? it['activeIngredients'] ?? '').toString();
        it['category'] = (mwItem['category'] ?? it['category'] ?? 'أدوية بيطرية').toString();
        it['unitDosage'] = (mwItem['unitDosage'] ?? mwItem['unit'] ?? it['unit'] ?? 'عبوة').toString();
        it['batchNo'] = dispatchedBatch;
        it['expiryDate'] = dispatchedExpiry;
        it['costPrice'] = dispatchedCost;
        it['lineCost'] = SafeCast.roundMoney(lineCost);
        it['shipmentLots'] = allocations;
        it['sellingPrice'] = mwItem['sellingPrice'] ?? 0.0;
        dispatchedItems.add(it);
      }
    }

    final transferCost = SafeCast.roundMoney(dispatchedItems.fold<double>(0,
        (total, item) => total + SafeCast.toDouble(item['lineCost'])));
    postTransfer?.call(transferCost);
    for (final entry in stockAfterDispatch.entries) {
      _mainWarehouseInventoryList[entry.key].addAll(entry.value);
    }
    _supplyOrdersList[idx]['items'] = dispatchedItems;
    _supplyOrdersList[idx]['status'] = 'تم الصرف';
    _supplyOrdersList[idx]['dispatchedAt'] = DateTime.now().toIso8601String();
    notifyListeners();
    return null;
  }

  /// حساب تكلفة طلبية الإمداد لأغراض القيد التحليلي
  double calculateSupplyOrderCost(String orderId) {
    final idx = _supplyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) return 0.0;
    final items = (_supplyOrdersList[idx]['items'] as List?) ?? [];
    double total = 0.0;
    for (final it in items) {
      if (it['lineCost'] is num) {
        total += SafeCast.toDouble(it['lineCost']);
        continue;
      }
      final qty = (it['qty'] as num?)?.toInt() ?? 0;
      final unitCost = (it['costPrice'] as num?)?.toDouble() ??
          getProductCostPrice(
            (it['name'] ?? '').toString(),
            barcode: it['barcode']?.toString(),
            sku: it['sku']?.toString(),
          );
      total += qty * unitCost;
    }
    return total;
  }

  /// تأكيد استلام طلبية الإمداد بالصيدلية أو المختبر وإرجاع تفاصيل الطلبية المستلمة
  Map<String, dynamic>? confirmSupplyOrderReceipt(
    String orderId, {
    String? receivedBy,
    void Function(List<Map<String, dynamic>> items)? receiveLabItems,
  }) {
    final idx = _supplyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1 || _supplyOrdersList[idx]['status'] != 'تم الصرف') return null;

    final department = (_supplyOrdersList[idx]['department'] ?? 'pharmacy').toString();
    final items = ((_supplyOrdersList[idx]['items'] as List?) ?? []).cast<Map<String, dynamic>>();

    if (department == 'lab') {
      if (receiveLabItems == null) throw Exception('يلزم تسجيل الشحنة في مخزون المختبر قبل تأكيد الاستلام');
      receiveLabItems(items);
    } else {
      for (final it in items) {
        final qty = (it['qty'] as num?)?.toInt() ?? 0;
        if (qty <= 0) continue;

        final itemName = (it['name'] ?? '').toString();
        final itemSku = it['sku']?.toString();
        final itemBarcode = (it['barcode'] ?? '').toString().trim();
        final pIdx = _findInventoryIndex(
          _pharmacyInventoryList,
          barcode: itemBarcode,
          sku: itemSku,
          name: itemName,
        );
        final mwIdx = _findInventoryIndex(
          _mainWarehouseInventoryList,
          barcode: itemBarcode,
          sku: itemSku,
          name: itemName,
        );
        final mwItem = mwIdx != -1 ? _mainWarehouseInventoryList[mwIdx] : null;
        final resolvedBarcode = itemBarcode.isNotEmpty
            ? itemBarcode
            : (mwItem?['barcode']?.toString().trim() ?? '');

        if (pIdx != -1) {
          final pharmItem = _pharmacyInventoryList[pIdx];
          final prevQty = SafeCast.toInt(pharmItem['availableQty']);
          pharmItem['availableQty'] = prevQty + qty;
          final inBatch = (it['batchNo'] ?? '').toString().trim();
          final inExp = (it['expiryDate'] ?? '').toString().trim();
          final inCost = SafeCast.toDouble(it['costPrice']);
          final inSell = SafeCast.toDouble(it['sellingPrice'], SafeCast.toDouble(mwItem?['sellingPrice']));
          if (resolvedBarcode.isNotEmpty && (pharmItem['barcode'] ?? '').toString().trim().isEmpty) {
            pharmItem['barcode'] = resolvedBarcode;
          }
          if (inBatch.isNotEmpty) {
            pharmItem['batchNo'] = inBatch;
          }
          if (inExp.isNotEmpty) {
            pharmItem['expiryDate'] = inExp;
          }
          if (inSell > 0) {
            pharmItem['sellingPrice'] = inSell;
          }
          if (inCost > 0) {
            final oldCost = SafeCast.toDouble(pharmItem['costPrice'], inCost);
            pharmItem['costPrice'] = prevQty + qty > 0
                ? SafeCast.roundMoney(((prevQty * oldCost) + (qty * inCost)) / (prevQty + qty))
                : inCost;
          }
        } else {
          final fallbackBarcode = resolvedBarcode.isNotEmpty
              ? resolvedBarcode
              : generateEan13Barcode('$itemName-${itemSku ?? orderId}');
          _pharmacyInventoryList.insert(0, {
            'name': mwItem?['name'] ?? itemName,
            'activeIngredients': it['activeIngredients'] ?? mwItem?['activeIngredients'] ?? itemName,
            'category': it['category'] ?? mwItem?['category'] ?? 'أدوية بيطرية',
            'minStockLevel': 10,
            'unitDosage': it['unitDosage'] ?? it['unit'] ?? mwItem?['unit'] ?? 'عبوة',
            'sku': mwItem?['sku'] ?? itemSku ?? UniqueIdGenerator.next('PHM'),
            'barcode': fallbackBarcode,
            'availableQty': qty,
            'reorderPoint': 25,
            'costPrice': it['costPrice'] ?? mwItem?['costPrice'] ?? 0.0,
            'sellingPrice': it['sellingPrice'] ?? mwItem?['sellingPrice'] ?? 0.0,
            'batchNo': it['batchNo'] ?? mwItem?['batchNo'] ?? '',
            'expiryDate': it['expiryDate'] ?? mwItem?['expiryDate'] ?? '',
          });
        }
        if (resolvedBarcode.isNotEmpty) {
          logBarcodeEvent(
            barcode: resolvedBarcode,
            itemName: itemName,
            action: 'تحويل مخزني',
            qty: qty,
            referenceId: orderId,
            status: 'تم الاستلام بالصيدلية',
          );
        }
      }
    }

    _supplyOrdersList[idx]['status'] = 'تم الاستلام بالفرع';
    _supplyOrdersList[idx]['receivedAt'] = DateTime.now().toIso8601String();
    final resolvedReceiver = (receivedBy ?? '').trim();
    if (resolvedReceiver.isNotEmpty) {
      _supplyOrdersList[idx]['receivedBy'] = resolvedReceiver;
    } else if (department == 'lab') {
      _supplyOrdersList[idx]['receivedBy'] = 'دكتور المختبر البيطري';
    }
    notifyListeners();
    return {
      'orderId': orderId,
      'department': department,
      'receivedBy': _supplyOrdersList[idx]['receivedBy'],
      'items': items,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // MAIN WAREHOUSE PURCHASE REQUISITIONS & ORDERS STATE (دورة الشراء وتغذية المخزن الرئيسي)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _purchaseRequisitionsList = [
    {
      'id': 'PR-2026-0801',
      'date': '2 - 8 - 2026',
      'requestedBy': 'مسؤول المخزن الرئيسي',
      'status': 'بانتظار موافقة المدير',
      'notes': 'نقص حاد في مخزون البانادول والأموكسيسيلين بالمخزن الرئيسي',
      'items': [
        {
          'name': 'بانادول 500 ملغ أقراص',
          'sku': 'MW-PAN-500',
          'barcode': '6281001000011',
          'activeIngredients': 'باراسيتامول - كافيين',
          'category': 'مسكنات وخافضات حرارة',
          'unit': 'علبة',
          'unitDosage': '500 مللي جرام',
          'requestedQty': 500,
          'supplier': 'محمد خالد أبو السعود',
          'purchaseCost': 150.0,
          'sellingPrice': 170.0,
          'batchNo': '',
          'expiryDate': '',
        },
        {
          'name': 'أموكسيسيلين 250 ملغ',
          'sku': 'MW-AMX-250',
          'barcode': '6281001000028',
          'activeIngredients': 'أموكسيسيلين تريسهيدرات',
          'category': 'مضادات حيوية',
          'unit': 'علبة',
          'unitDosage': '250 مللي جرام',
          'requestedQty': 300,
          'supplier': 'أحمد علي الحربي',
          'purchaseCost': 80.0,
          'sellingPrice': 110.0,
          'batchNo': '',
          'expiryDate': '',
        },
      ]
    },
    {
      'id': 'PR-2026-0802',
      'date': '1 - 8 - 2026',
      'requestedBy': 'مسؤول المخزن الرئيسي',
      'status': 'تم الاعتماد - تحويل للمحاسب',
      'managerApprovedBy': 'المدير العام',
      'notes': 'طلب شراء دوري لتغذية المستودع المركزي',
      'items': [
        {
          'name': 'إيبوبروفين شرابات مطهرة',
          'sku': 'MW-IBU-400',
          'barcode': '6281001000035',
          'activeIngredients': 'إيبوبروفين 400 ملغ',
          'category': 'مسكنات ومطهرات',
          'unit': 'عبوة',
          'unitDosage': '400 مللي جرام',
          'requestedQty': 400,
          'supplier': 'سعيد عبد الله الغامدي',
          'purchaseCost': 45.0,
          'sellingPrice': 65.0,
          'batchNo': '',
          'expiryDate': '',
        },
      ]
    },
    {
      'id': 'PR-2026-0803',
      'date': '28 - 7 - 2026',
      'requestedBy': 'مسؤول المخزن الرئيسي',
      'status': 'تم استلام الشحنة وتدريجها',
      'managerApprovedBy': 'المدير العام',
      'accountantApprovedBy': 'محاسب المشتريات',
      'poNumber': 'PO-2026-0803',
      'notes': 'طلب مكتمل وتم إدراج الدفعات بالمخزن الرئيسي',
      'items': [
        {
          'name': 'ميترونيدازول',
          'sku': 'MET-250MG-20',
          'barcode': '6281001000059',
          'activeIngredients': 'ميترونيدازول',
          'category': 'مضادات حيوية وطفيليات',
          'unit': 'علبة',
          'unitDosage': '250 مللي جرام',
          'requestedQty': 200,
          'supplier': 'محمد خالد أبو السعود',
          'purchaseCost': 30.0,
          'sellingPrice': 45.0,
          'batchNo': 'BATCH-9812',
          'expiryDate': '2028-12-15',
        },
      ]
    },
  ];

  List<Map<String, dynamic>> get purchaseRequisitionsList => List.unmodifiable(_purchaseRequisitionsList);

  void addPurchaseRequisition(String notes, List<Map<String, dynamic>> items, {String requestedBy = 'مسؤول المخزن الرئيسي'}) {
    final newId = 'PR-2026-08${(_purchaseRequisitionsList.length + 1).toString().padLeft(2, '0')}';
    _purchaseRequisitionsList.insert(0, {
      'id': newId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'requestedBy': requestedBy,
      'status': 'بانتظار موافقة المدير',
      'notes': notes,
      'items': items,
    });
    notifyListeners();
  }

  void approvePurchaseRequisitionByManager(
    String requisitionId,
    List<Map<String, dynamic>> updatedItems, {
    String approvedBy = 'المدير العام',
  }) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      final currentStatus = (_purchaseRequisitionsList[idx]['status'] ?? '').toString();
      if (currentStatus == 'تم استلام الشحنة وتدريجها' ||
          currentStatus == 'تم إصدار أمر الشراء (PO)' ||
          currentStatus == 'مرفوض') {
        throw Exception('لا يمكن اعتماد طلب الشراء في حالته الحالية ($currentStatus)');
      }
      _purchaseRequisitionsList[idx]['items'] = updatedItems;
      _purchaseRequisitionsList[idx]['status'] = 'تم الاعتماد - تحويل للمحاسب';
      _purchaseRequisitionsList[idx]['managerApprovedBy'] = approvedBy;
      _purchaseRequisitionsList[idx]['managerApprovedAt'] = DateTime.now().toIso8601String();
      notifyListeners();
    }
  }

  void rejectPurchaseRequisition(
    String requisitionId, {
    required String rejectedBy,
    required String reason,
  }) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      final currentStatus = (_purchaseRequisitionsList[idx]['status'] ?? '').toString();
      if (currentStatus == 'تم استلام الشحنة وتدريجها') {
        throw Exception('لا يمكن رفض طلب شراء تم استلام شحنته وتدريجها بالفعل');
      }
      _purchaseRequisitionsList[idx]['status'] = 'مرفوض';
      _purchaseRequisitionsList[idx]['rejectedBy'] = rejectedBy;
      _purchaseRequisitionsList[idx]['rejectionReason'] = reason;
      notifyListeners();
    }
  }

  void issuePurchaseOrderAccountant(
    String requisitionId, {
    String issuedBy = 'محاسب المشتريات',
    String paymentTerms = 'آجل (ذمم دائنة)',
  }) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      final currentStatus = (_purchaseRequisitionsList[idx]['status'] ?? '').toString();
      if (currentStatus == 'تم استلام الشحنة وتدريجها' ||
          currentStatus == 'مرفوض' ||
          currentStatus == 'تم إصدار أمر الشراء (PO)') {
        throw Exception('لا يمكن إصدار أمر شراء لهذا الطلب في حالته الحالية ($currentStatus)');
      }
      _purchaseRequisitionsList[idx]['status'] = 'تم إصدار أمر الشراء (PO)';
      _purchaseRequisitionsList[idx]['poNumber'] = 'PO-${requisitionId.replaceFirst('PR-', '')}';
      _purchaseRequisitionsList[idx]['accountantApprovedBy'] = issuedBy;
      _purchaseRequisitionsList[idx]['accountantApprovedAt'] = DateTime.now().toIso8601String();
      _purchaseRequisitionsList[idx]['paymentTerms'] = paymentTerms;
      notifyListeners();
    }
  }

  /// استلام الشحنة وتدريجها فعلياً في المخزن الرئيسي ودليل الأدوية بالتكلفة المرجحة وتعدد التشغيلات
  /// استلام شحنة أمر الشراء بالمخزن الرئيسي وإدراجها في المخزون العام + مزامنة الباركود ودليل الأدوية
  /// يُرجع ملخص التكلفة والموردين وشروط السداد للترحيل المحاسبي الآلي
  Map<String, dynamic> receiveAndStockPurchaseShipment(
    String requisitionId,
    List<Map<String, dynamic>> finalStockedItems, {
    String receivedBy = 'أمين المخزن الرئيسي',
    String? scannerId,
  }) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx == -1) {
      return {'ok': false, 'error': 'لم يتم العثور على أمر الشراء المطلوب'};
    }
    final reqStatus = (_purchaseRequisitionsList[idx]['status'] ?? '').toString();
    if (reqStatus != 'تم إصدار أمر الشراء (PO)') {
      return {
        'ok': false,
        'error': reqStatus == 'تم استلام الشحنة وتدريجها'
            ? 'تم استلام هذه الشحنة وتدريجها مسبقاً'
            : 'يجب إصدار أمر الشراء (PO) من المحاسب قبل استلام الشحنة ($reqStatus)',
      };
    }

    final paymentTerms = (_purchaseRequisitionsList[idx]['paymentTerms'] ?? 'آجل (ذمم دائنة)').toString();
    final nowIso = DateTime.now().toIso8601String();

    _purchaseRequisitionsList[idx]['items'] = finalStockedItems;
    _purchaseRequisitionsList[idx]['status'] = 'تم استلام الشحنة وتدريجها';
    _purchaseRequisitionsList[idx]['receivedBy'] = receivedBy;
    _purchaseRequisitionsList[idx]['receivedAt'] = nowIso;

    final stockSummary = _processSupplierStockItems(
      finalStockedItems,
      nowIso: nowIso,
      referenceId: requisitionId,
      scannerId: scannerId,
      operatorName: receivedBy,
    );

    notifyListeners();
    return {
      'ok': true,
      'requisitionId': requisitionId,
      'totalCost': stockSummary['totalCost'],
      'supplierSubtotals': stockSummary['supplierSubtotals'],
      'paymentTerms': paymentTerms,
      'primarySupplier': stockSummary['primarySupplier'],
      'enrolledCount': stockSummary['enrolledCount'],
    };
  }

  /// استلام وتدريج شحنة مباشرة من المورد بالباركود وكامل تفاصيل العلاج وإدراجها بالمخزن الرئيسي والدليل
  Map<String, dynamic> receiveDirectSupplierShipmentWithBarcodes({
    required String supplierName,
    required List<Map<String, dynamic>> items,
    String paymentTerms = 'آجل (ذمم دائنة)',
    String notes = 'استلام مباشر من المورد بالباركود وكامل تفاصيل العلاج',
    String receivedBy = 'أمين المخزن الرئيسي',
    String? scannerId,
  }) {
    if (items.isEmpty) {
      return {'ok': false, 'error': 'يجب إدخال صنف واحد على الأقل للاستلام'};
    }
    final nowIso = DateTime.now().toIso8601String();
    final poId = 'PR-DIR-${100 + _purchaseRequisitionsList.length + 1}';

    final normalizedItems = items.map((it) {
      final map = Map<String, dynamic>.from(it);
      if ((map['supplier'] ?? '').toString().trim().isEmpty) {
        map['supplier'] = supplierName.trim().isNotEmpty ? supplierName.trim() : 'مورد عام';
      }
      return map;
    }).toList();

    _purchaseRequisitionsList.insert(0, {
      'id': poId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'requestedBy': receivedBy,
      'status': 'تم استلام الشحنة وتدريجها',
      'poNumber': 'PO-$poId',
      'paymentTerms': paymentTerms,
      'receivedBy': receivedBy,
      'receivedAt': nowIso,
      'notes': notes,
      'items': normalizedItems,
    });

    final stockSummary = _processSupplierStockItems(
      normalizedItems,
      nowIso: nowIso,
      referenceId: poId,
      scannerId: scannerId,
      operatorName: receivedBy,
    );

    notifyListeners();
    return {
      'ok': true,
      'requisitionId': poId,
      'totalCost': stockSummary['totalCost'],
      'supplierSubtotals': stockSummary['supplierSubtotals'],
      'paymentTerms': paymentTerms,
      'primarySupplier': stockSummary['primarySupplier'],
      'enrolledCount': stockSummary['enrolledCount'],
    };
  }

  /// معالجة موحدة لإدراج أدوية المورد بالباركود والتفاصيل الكاملة في المخزن الرئيسي ودليل الأدوية ومخزون الصيدلية
  Map<String, dynamic> _processSupplierStockItems(
    List<Map<String, dynamic>> items, {
    required String nowIso,
    required String referenceId,
    String? scannerId,
    String operatorName = 'أمين المخزن الرئيسي',
  }) {
    double totalCost = 0.0;
    final Map<String, double> supplierSubtotals = {};
    int enrolledCount = 0;

    for (final item in items) {
      final name = (item['name'] ?? '').toString().trim();
      final sku = (item['sku'] ?? '').toString().trim();
      final rawBarcode = normalizeBarcode((item['barcode'] ?? '').toString());
      final barcode = rawBarcode.isNotEmpty
          ? rawBarcode
          : generateEan13Barcode('$name-$sku-$referenceId');
      item['barcode'] = barcode;

      final qty = SafeCast.toInt(item['receivedQty'] ?? item['requestedQty']);
      final costPrice = SafeCast.toDouble(item['purchaseCost'] ?? item['costPrice']);
      final sellingPrice = item['sellingPrice'] != null && SafeCast.toDouble(item['sellingPrice']) > 0
          ? SafeCast.toDouble(item['sellingPrice'])
          : SafeCast.roundMoney(costPrice * 1.25);
      final supplier = (item['supplier'] ?? 'غير محدد').toString().trim();
      final category = (item['category'] ?? 'أدوية بيطرية').toString().trim();
      final activeIngredients = (item['activeIngredients'] ?? name).toString().trim();
      final unit = (item['unit'] ?? 'علبة').toString().trim();
      final unitDosage = (item['unitDosage'] ?? unit).toString().trim();
      final minStock = SafeCast.toInt(item['minStockLevel'], 50);
      final rawBatch = (item['batchNo'] ?? '').toString().trim();
      final batchNo = rawBatch.isNotEmpty ? rawBatch : UniqueIdGenerator.next('BATCH');
      final rawExp = (item['expiryDate'] ?? '').toString().trim();
      final expiryDate = rawExp.isNotEmpty ? rawExp : '2028-12-31';

      if (qty <= 0 || name.isEmpty) continue;
      enrolledCount++;
      final lineCost = SafeCast.roundMoney(qty * costPrice);
      totalCost = SafeCast.roundMoney(totalCost + lineCost);
      supplierSubtotals[supplier] = SafeCast.roundMoney((supplierSubtotals[supplier] ?? 0.0) + lineCost);

      final mwIdx = _findInventoryIndex(
        _mainWarehouseInventoryList,
        barcode: barcode,
        sku: sku,
        name: name,
      );
      final batchRecord = {
        'batchNo': batchNo,
        'barcode': barcode,
        'expiryDate': expiryDate,
        'qty': qty,
        'costPrice': costPrice,
        'receivedAt': nowIso,
      };
      if (mwIdx != -1) {
        final existing = _mainWarehouseInventoryList[mwIdx];
        final oldQty = SafeCast.toInt(existing['mainQty']);
        final oldCost = SafeCast.toDouble(existing['costPrice']);
        final newQty = oldQty + qty;
        final minLevel = SafeCast.toInt(existing['minStockLevel'], minStock);

        final existingBatches = <Map<String, dynamic>>[];
        if (existing['batches'] is List) {
          for (final b in existing['batches'] as List) {
            if (b is Map) existingBatches.add(Map<String, dynamic>.from(b));
          }
        } else if (oldQty > 0) {
          existingBatches.add({
            'batchNo': (existing['batchNo'] ?? 'OPENING').toString(),
            'barcode': (existing['barcode'] ?? barcode).toString(),
            'expiryDate': (existing['expiryDate'] ?? '2027-12-31').toString(),
            'qty': oldQty,
            'costPrice': oldCost,
          });
        }
        existingBatches.add(batchRecord);

        final weightedCost = (costPrice > 0 && newQty > 0)
            ? SafeCast.roundMoney(((oldQty * oldCost) + (qty * costPrice)) / newQty)
            : oldCost;

        existing['mainQty'] = newQty;
        existing['costPrice'] = weightedCost;
        existing['batches'] = existingBatches;
        existing['barcode'] = barcode;
        if (activeIngredients.isNotEmpty) existing['activeIngredients'] = activeIngredients;
        if (category.isNotEmpty) existing['category'] = category;
        if (unit.isNotEmpty) existing['unit'] = unit;
        if (sellingPrice > 0) existing['sellingPrice'] = sellingPrice;
        if (supplier.isNotEmpty && supplier != 'غير محدد') {
          existing['supplier'] = supplier;
        }
        // اختيار التشغيلة الأقرب انتهاءً (FEFO) غير المنتهية لعرضها على المستوى الأعلى
        final activeBatches = existingBatches
            .where((b) => SafeCast.toInt(b['qty']) > 0 && !isDateExpired(b['expiryDate']?.toString()))
            .toList()
          ..sort((a, b) => (a['expiryDate']?.toString() ?? '9999-12-31')
              .compareTo(b['expiryDate']?.toString() ?? '9999-12-31'));
        final fefoBatch = activeBatches.isNotEmpty ? activeBatches.first : batchRecord;
        existing['batchNo'] = fefoBatch['batchNo']?.toString() ?? batchNo;
        existing['expiryDate'] = fefoBatch['expiryDate']?.toString() ?? expiryDate;
        existing['status'] = _computeStockStatus(newQty, minLevel);
      } else {
        _mainWarehouseInventoryList.insert(0, {
          'sku': sku.isNotEmpty ? sku : UniqueIdGenerator.next('MW'),
          'barcode': barcode,
          'name': name,
          'activeIngredients': activeIngredients.isNotEmpty ? activeIngredients : name,
          'category': category.isNotEmpty ? category : 'أدوية بيطرية',
          'mainQty': qty,
          'minStockLevel': minStock,
          'unit': unit.isNotEmpty ? unit : 'علبة',
          'costPrice': costPrice,
          'sellingPrice': sellingPrice,
          'supplier': supplier,
          'batchNo': batchNo,
          'expiryDate': expiryDate,
          'batches': [batchRecord],
          'status': _computeStockStatus(qty, minStock),
        });
      }

      // مزامنة الباركود والسعر والمادة الفعالة والمورد في دليل الأدوية ومخزون الصيدلية
      final prodIdx = _findInventoryIndex(_pharmacyProductsList, barcode: barcode, sku: sku, name: name);
      if (prodIdx != -1) {
        _pharmacyProductsList[prodIdx]['barcode'] = barcode;
        if (activeIngredients.isNotEmpty) _pharmacyProductsList[prodIdx]['activeIngredients'] = activeIngredients;
        if (category.isNotEmpty) _pharmacyProductsList[prodIdx]['category'] = category;
        if (unitDosage.isNotEmpty) _pharmacyProductsList[prodIdx]['unitDosage'] = unitDosage;
        if (costPrice > 0) _pharmacyProductsList[prodIdx]['purchasePrice'] = costPrice;
        if (sellingPrice > 0) _pharmacyProductsList[prodIdx]['sellingPrice'] = sellingPrice;
        if (supplier.isNotEmpty && supplier != 'غير محدد') {
          _pharmacyProductsList[prodIdx]['supplier'] = supplier;
        }
      } else {
        _pharmacyProductsList.add({
          'name': name,
          'activeIngredients': activeIngredients.isNotEmpty ? activeIngredients : name,
          'category': category.isNotEmpty ? category : 'أدوية بيطرية',
          'unitDosage': unitDosage.isNotEmpty ? unitDosage : unit,
          'supplier': supplier,
          'sku': sku.isNotEmpty ? sku : UniqueIdGenerator.next('PRD'),
          'barcode': barcode,
          'purchasePrice': costPrice,
          'sellingPrice': sellingPrice,
          'isActive': true,
        });
      }

      final pharmIdx = _findInventoryIndex(_pharmacyInventoryList, barcode: barcode, sku: sku, name: name);
      if (pharmIdx != -1) {
        _pharmacyInventoryList[pharmIdx]['barcode'] = barcode;
        if (sellingPrice > 0) _pharmacyInventoryList[pharmIdx]['sellingPrice'] = sellingPrice;
        if (costPrice > 0) _pharmacyInventoryList[pharmIdx]['costPrice'] = costPrice;
        if (activeIngredients.isNotEmpty) _pharmacyInventoryList[pharmIdx]['activeIngredients'] = activeIngredients;
      }

      logBarcodeEvent(
        barcode: barcode,
        itemName: name,
        action: 'استلام مورد',
        qty: qty,
        referenceId: referenceId,
        scannerId: scannerId,
        status: 'تم الإدراج بالباركود',
        operatorName: operatorName,
      );
    }

    return {
      'totalCost': totalCost,
      'supplierSubtotals': supplierSubtotals,
      'primarySupplier': supplierSubtotals.isNotEmpty ? supplierSubtotals.keys.first : 'مورد عام',
      'enrolledCount': enrolledCount,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // MAIN WAREHOUSE INVENTORY STATE (مخزون المخزن الرئيسي)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _mainWarehouseInventoryList = [
    {
      'sku': 'MW-PAN-500',
      'barcode': '6281001000011',
      'name': 'بانادول 500 ملغ أقراص',
      'activeIngredients': 'باراسيتامول - كافيين',
      'category': 'أدوية بشرية وبيطرية',
      'mainQty': 1450,
      'minStockLevel': 200,
      'unit': 'علبة',
      'costPrice': 150.0,
      'sellingPrice': 170.0,
      'supplier': 'محمد خالد أبو السعود',
      'batchNo': 'BATCH-9812',
      'expiryDate': '2027-11-15',
      'status': 'متوفر',
    },
    {
      'sku': 'MW-AMX-250',
      'barcode': '6281001000028',
      'name': 'أموكسيسيلين 250 ملغ',
      'activeIngredients': 'أموكسيسيلين تريسهيدرات',
      'category': 'مضادات حيوية',
      'mainQty': 820,
      'minStockLevel': 150,
      'unit': 'علبة',
      'costPrice': 80.0,
      'sellingPrice': 110.0,
      'supplier': 'أحمد علي الحربي',
      'batchNo': 'BATCH-4410',
      'expiryDate': '2026-12-30',
      'status': 'متوفر',
    },
    {
      'sku': 'MW-IBU-400',
      'barcode': '6281001000035',
      'name': 'إيبوبروفين شرابات مطهرة',
      'activeIngredients': 'إيبوبروفين 400 ملغ',
      'category': 'مسكنات ومطهرات',
      'mainQty': 45,
      'minStockLevel': 100,
      'unit': 'عبوة',
      'costPrice': 45.0,
      'sellingPrice': 65.0,
      'supplier': 'سعيد عبد الله الغامدي',
      'batchNo': 'BATCH-2201',
      'expiryDate': '2027-09-10',
      'status': 'منخفض',
    },
    {
      'sku': 'MW-VET-VIT',
      'barcode': '6281001000080',
      'name': 'فيتامينات متعددة للحيوانات',
      'activeIngredients': 'فيتامين أ، د3، هـ، ب المركب',
      'category': 'مكملات وفيتامينات',
      'mainQty': 310,
      'minStockLevel': 50,
      'unit': 'زجاجة 500 مل',
      'costPrice': 120.0,
      'sellingPrice': 160.0,
      'supplier': 'محمد خالد أبو السعود',
      'batchNo': 'BATCH-3349',
      'expiryDate': '2028-04-20',
      'status': 'متوفر',
    },
    {
      'sku': 'MW-PEN-INJ',
      'barcode': '6281001000042',
      'name': 'بنسلين ممتد المفعول 20 مل',
      'activeIngredients': 'بنسلين G بروكائين',
      'category': 'مضادات حيوية',
      'mainQty': 15,
      'minStockLevel': 80,
      'unit': 'حقنة / فيال',
      'costPrice': 95.0,
      'sellingPrice': 135.0,
      'supplier': 'أحمد علي الحربي',
      'batchNo': 'BATCH-1102',
      'expiryDate': '2026-08-30',
      'status': 'منتهي الصلاحية قريباً',
    },
    {
      'sku': 'AST-REAG',
      'barcode': '6281002000018',
      'name': 'AST Reagent (كاشف إنزيم AST)',
      'activeIngredients': 'كاشف إنزيمات كبد (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 60,
      'minStockLevel': 20,
      'unit': 'عبوة',
      'costPrice': 312.5,
      'sellingPrice': 420.0,
      'supplier': 'BioSystems',
      'batchNo': 'LOT-AST-2026-002',
      'expiryDate': '2027-06-30',
      'status': 'متوفر',
    },
    {
      'sku': 'ALT-REAG',
      'barcode': '6281002000087',
      'name': 'ALT Reagent (كاشف إنزيم ALT)',
      'activeIngredients': 'كاشف إنزيمات كبد (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 50,
      'minStockLevel': 15,
      'unit': 'عبوة',
      'costPrice': 312.5,
      'sellingPrice': 420.0,
      'supplier': 'BioSystems',
      'batchNo': 'LOT-ALT-2026-001',
      'expiryDate': '2027-08-30',
      'status': 'متوفر',
    },
    {
      'sku': 'CREA-REAG',
      'barcode': '6281002000094',
      'name': 'Creatinine Reagent (كاشف الكرياتينين)',
      'activeIngredients': 'كاشف وظائف الكلى (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 50,
      'minStockLevel': 15,
      'unit': 'عبوة',
      'costPrice': 250.0,
      'sellingPrice': 340.0,
      'supplier': 'Randox',
      'batchNo': 'LOT-CREA-2026-003',
      'expiryDate': '2027-07-15',
      'status': 'متوفر',
    },
    {
      'sku': 'CBC-DILUENT',
      'barcode': '6281002000025',
      'name': 'CBC Diluent (مخفف CBC)',
      'activeIngredients': 'محلول تخفيف الدم المخبري (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 40,
      'minStockLevel': 15,
      'unit': 'عبوة',
      'costPrice': 12.5,
      'sellingPrice': 20.0,
      'supplier': 'Mindray',
      'batchNo': 'LOT-DIL-2026-004',
      'expiryDate': '2027-08-15',
      'status': 'متوفر',
    },
    {
      'sku': 'CBC-LYSE',
      'barcode': '6281002000032',
      'name': 'CBC Lyse (محلل CBC)',
      'activeIngredients': 'محلول تحليل خلايا الدم (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 40,
      'minStockLevel': 15,
      'unit': 'عبوة',
      'costPrice': 18.75,
      'sellingPrice': 30.0,
      'supplier': 'Mindray',
      'batchNo': 'LOT-LYS-2026-005',
      'expiryDate': '2027-07-10',
      'status': 'متوفر',
    },
    {
      'sku': 'TSH-REAG',
      'barcode': '6281002000100',
      'name': 'TSH Reagent (كاشف هرمون TSH)',
      'activeIngredients': 'كاشف الهرمونات البيطري (25 تحليل/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 30,
      'minStockLevel': 10,
      'unit': 'عبوة',
      'costPrice': 1125.0,
      'sellingPrice': 1350.0,
      'supplier': 'Siemens',
      'batchNo': 'LOT-TSH-2026-006',
      'expiryDate': '2027-11-30',
      'status': 'متوفر',
    },
    {
      'sku': 'URINE-STRIP',
      'barcode': '6281002000117',
      'name': 'شرائط تحليل البول',
      'activeIngredients': 'شرائط فحص البول المخبري (25 شريط/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 80,
      'minStockLevel': 20,
      'unit': 'عبوة',
      'costPrice': 50.0,
      'sellingPrice': 75.0,
      'supplier': 'Siemens',
      'batchNo': 'LOT-URINE-2026-008',
      'expiryDate': '2028-05-01',
      'status': 'متوفر',
    },
    {
      'sku': 'TUBE-EDTA-3ML',
      'barcode': '6281002000049',
      'name': 'أنابيب EDTA 3 مل',
      'activeIngredients': 'أنابيب سحب دم مخبرية',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 500,
      'minStockLevel': 120,
      'unit': 'أنبوبة',
      'costPrice': 0.85,
      'sellingPrice': 2.0,
      'supplier': 'BD Vacutainer',
      'batchNo': 'LOT-EDTA-01',
      'expiryDate': '2028-01-20',
      'status': 'متوفر',
    },
    {
      'sku': 'TUBE-GEL-5ML',
      'barcode': '6281002000124',
      'name': 'أنابيب جيل فاصل 5 مل',
      'activeIngredients': 'أنابيب فصل مصل الدم المخبرية',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 350,
      'minStockLevel': 80,
      'unit': 'أنبوبة',
      'costPrice': 1.20,
      'sellingPrice': 2.5,
      'supplier': 'BD Vacutainer',
      'batchNo': 'LOT-GEL-05',
      'expiryDate': '2028-04-15',
      'status': 'متوفر',
    },
    {
      'sku': 'TUBE-PLAIN-10ML',
      'barcode': '6281002000056',
      'name': 'أنابيب عادية 10 مل',
      'activeIngredients': 'أنابيب سحب عينات مصل',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 300,
      'minStockLevel': 40,
      'unit': 'أنبوبة',
      'costPrice': 0.65,
      'sellingPrice': 1.5,
      'supplier': 'Greiner Bio-One',
      'batchNo': 'LOT-PLN-03',
      'expiryDate': '2028-03-01',
      'status': 'متوفر',
    },
    {
      'sku': 'CUVETTE-VETSCAN',
      'barcode': '6281002000131',
      'name': 'أكواب VetScan (Rotor)',
      'activeIngredients': 'أكواب وأقراص تحليل كيمياء الدم',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 120,
      'minStockLevel': 25,
      'unit': 'كأس',
      'costPrice': 18.0,
      'sellingPrice': 28.0,
      'supplier': 'Abaxis/Zoetis',
      'batchNo': 'LOT-CUV-04',
      'expiryDate': '2028-09-01',
      'status': 'متوفر',
    },
    {
      'sku': 'PIPETTE-TIPS-1000',
      'barcode': '6281002000063',
      'name': 'رؤوس ماصات ميكروية (Tips)',
      'activeIngredients': 'رؤوس ماصات (100 استخدام/عبوة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 50,
      'minStockLevel': 12,
      'unit': 'عبوة (100 استخدام)',
      'costPrice': 22.0,
      'sellingPrice': 35.0,
      'supplier': 'Eppendorf',
      'batchNo': 'LOT-TIPS-10',
      'expiryDate': '2028-12-31',
      'status': 'متوفر',
    },
    {
      'sku': 'GLOVES-NITRILE-M',
      'barcode': '6281002000070',
      'name': 'قفازات نيتريل متوسطة',
      'activeIngredients': 'قفازات فحص ومختبر (50 استخدام/علبة)',
      'category': 'كواشف ومستهلكات مخبرية',
      'mainQty': 60,
      'minStockLevel': 15,
      'unit': 'علبة (100)',
      'costPrice': 45.0,
      'sellingPrice': 65.0,
      'supplier': 'Ansell',
      'batchNo': 'LOT-GLV-09',
      'expiryDate': '2028-06-30',
      'status': 'متوفر',
    },
  ];

  List<Map<String, dynamic>> get mainWarehouseInventoryList => List.unmodifiable(_mainWarehouseInventoryList);
  List<Map<String, dynamic>> get lowStockMainWarehouseItems => _mainWarehouseInventoryList
      .where((i) => ((i['mainQty'] as num?)?.toInt() ?? 0) <= ((i['minStockLevel'] as num?)?.toInt() ?? 0))
      .toList();

  void addMainWarehouseItem({
    required String name,
    required String category,
    required String activeIngredients,
    required String sku,
    String barcode = '',
    required int mainQty,
    required int minStockLevel,
    required String unit,
    required double costPrice,
    required double sellingPrice,
    required String supplier,
    required String batchNo,
    required String expiryDate,
    void Function(double value)? postOpeningBalance,
  }) {
    final cleanedName = name.trim();
    final cleanedSku = sku.trim().isNotEmpty ? sku.trim() : UniqueIdGenerator.next('MW');
    final cleanedBarcode = normalizeBarcode(barcode).isNotEmpty
        ? normalizeBarcode(barcode)
        : generateEan13Barcode('$cleanedName-$cleanedSku');
    if (cleanedName.isEmpty || mainQty < 0 || !costPrice.isFinite || costPrice < 0) {
      throw Exception('اسم الصنف أو الكمية أو تكلفة الرصيد غير صالحة');
    }
    if (_mainWarehouseInventoryList.any((item) =>
        (item['sku'] ?? '').toString().toLowerCase() == cleanedSku.toLowerCase() ||
        normalizeBarcode(item['barcode']?.toString() ?? '') == cleanedBarcode)) {
      throw Exception('رمز الصنف أو الباركود مسجّل مسبقاً في المخزن الرئيسي');
    }
    postOpeningBalance?.call(SafeCast.roundMoney(mainQty * costPrice));
    _mainWarehouseInventoryList.insert(0, {
      'sku': cleanedSku,
      'barcode': cleanedBarcode,
      'name': cleanedName,
      'category': category.trim().isNotEmpty ? category.trim() : 'أدوية بيطرية',
      'activeIngredients': activeIngredients.trim(),
      'mainQty': mainQty,
      'minStockLevel': minStockLevel,
      'unit': unit.trim().isNotEmpty ? unit.trim() : 'علبة',
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'supplier': supplier.trim(),
      'batchNo': batchNo.trim(),
      'expiryDate': expiryDate.trim(),
      'status': _computeStockStatus(mainQty, minStockLevel),
    });
    notifyListeners();
  }

  void updateMainWarehouseItemDetails(
    int index, {
    required String name,
    required String category,
    required String activeIngredients,
    required String sku,
    String? barcode,
    required int minStockLevel,
    required String unit,
    required double costPrice,
    required double sellingPrice,
    required String supplier,
    required String batchNo,
    required String expiryDate,
  }) {
    if (index < 0 || index >= _mainWarehouseInventoryList.length) return;
    final item = _mainWarehouseInventoryList[index];
    final qty = SafeCast.toInt(item['mainQty']);
    item['name'] = name.trim();
    item['category'] = category.trim().isNotEmpty ? category.trim() : 'أدوية بيطرية';
    item['activeIngredients'] = activeIngredients.trim();
    if (sku.trim().isNotEmpty) item['sku'] = sku.trim();
    if (barcode != null && normalizeBarcode(barcode).isNotEmpty) {
      item['barcode'] = normalizeBarcode(barcode);
    }
    item['minStockLevel'] = minStockLevel;
    item['unit'] = unit.trim().isNotEmpty ? unit.trim() : 'علبة';
    item['costPrice'] = costPrice;
    item['sellingPrice'] = sellingPrice;
    item['supplier'] = supplier.trim();
    item['batchNo'] = batchNo.trim();
    item['expiryDate'] = expiryDate.trim();
    item['status'] = _computeStockStatus(qty, minStockLevel, item['status']?.toString());
    notifyListeners();
  }

  /// تسجيل مرتجع مشتريات للمورد (خصم الكمية من المستودع الرئيسي وإرجاع ملخص التكلفة للترحيل المالي)
  Map<String, dynamic> recordPurchaseReturn({
    required String skuOrName,
    required int returnQty,
    required String supplierName,
    String reason = 'مرتجع مشتريات للمورد',
    double vatRate = 0.15,
  }) {
    if (returnQty <= 0) {
      throw Exception('كمية المرتجع يجب أن تكون أكبر من صفر');
    }
    final idx = _findInventoryIndex(_mainWarehouseInventoryList, sku: skuOrName, name: skuOrName);
    if (idx == -1) {
      throw Exception('لم يتم العثور على الصنف ($skuOrName) في المستودع الرئيسي');
    }
    final item = _mainWarehouseInventoryList[idx];
    final currentQty = SafeCast.toInt(item['mainQty']);
    if (returnQty > currentQty) {
      throw Exception('الكمية المطلوب إرجاعها ($returnQty) تتجاوز الرصيد المتاح ($currentQty)');
    }
    final unitCost = SafeCast.toDouble(item['costPrice']);
    final newQty = currentQty - returnQty;
    item['mainQty'] = newQty;
    final minLevel = SafeCast.toInt(item['minStockLevel'], 10);
    item['status'] = _computeStockStatus(newQty, minLevel);

    final netReturnCost = SafeCast.roundMoney(unitCost * returnQty);
    final vatAmount = SafeCast.roundMoney(netReturnCost * vatRate);
    final grossReturnAmount = SafeCast.roundMoney(netReturnCost + vatAmount);
    notifyListeners();
    return {
      'ok': true,
      'returnId': UniqueIdGenerator.next('RET'),
      'itemName': item['name']?.toString() ?? skuOrName,
      'sku': item['sku']?.toString() ?? '',
      'supplierName': supplierName.trim(),
      'qty': returnQty,
      'unitCost': unitCost,
      'netAmount': netReturnCost,
      'vatAmount': vatAmount,
      'grossAmount': grossReturnAmount,
      'reason': reason,
    };
  }

  void deleteMainWarehouseItem(int index) {
    if (index < 0 || index >= _mainWarehouseInventoryList.length) return;
    if (SafeCast.toInt(_mainWarehouseInventoryList[index]['mainQty']) > 0) {
      throw Exception('سوِّ رصيد الصنف إلى صفر قبل حذفه من المخزن الرئيسي');
    }
    _mainWarehouseInventoryList.removeAt(index);
    notifyListeners();
  }

  Map<String, dynamic>? updateMainWarehouseQty(int index, int newQty, {
    void Function(Map<String, dynamic> adjustment)? postAdjustment,
  }) {
    if (index >= 0 && index < _mainWarehouseInventoryList.length && newQty >= 0) {
      final item = _mainWarehouseInventoryList[index];
      final oldQty = (item['mainQty'] as num?)?.toInt() ?? 0;
      final deltaQty = newQty - oldQty;
      if (deltaQty == 0) return null;
      final unitCost = SafeCast.toDouble(item['costPrice']);
      var costAmount = deltaQty.abs() * unitCost;
      List<Map<String, dynamic>>? updatedBatches;
      // مزامنة سجل التشغيلات (batches) عند التسوية الجردية
      final rawBatches = item['batches'];
      if (rawBatches is List && rawBatches.isNotEmpty) {
        final batches = rawBatches.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
        batches.sort((a, b) => (a['expiryDate'] ?? '9999-12-31').toString().compareTo((b['expiryDate'] ?? '9999-12-31').toString()));
        if (deltaQty < 0) {
          costAmount = 0;
          int remain = deltaQty.abs();
          for (final b in batches) {
            final bq = SafeCast.toInt(b['qty']);
            if (bq <= 0 || remain <= 0) continue;
            final take = remain <= bq ? remain : bq;
            costAmount += take * SafeCast.toDouble(b['costPrice'], unitCost);
            b['qty'] = bq - take;
            remain -= take;
          }
          costAmount += remain * unitCost;
          batches.removeWhere((b) => SafeCast.toInt(b['qty']) <= 0);
        } else {
          costAmount = deltaQty * SafeCast.toDouble(batches.last['costPrice'], unitCost);
          batches.last['qty'] = SafeCast.toInt(batches.last['qty']) + deltaQty;
        }
        updatedBatches = batches;
      }
      final adjustment = <String, dynamic>{
        'itemName': (item['name'] ?? 'صنف مخزني').toString(),
        'deltaQty': deltaQty,
        'isShortage': deltaQty < 0,
        'costAmount': SafeCast.roundMoney(costAmount),
      };
      postAdjustment?.call(adjustment);
      item['mainQty'] = newQty;
      if (updatedBatches != null) item['batches'] = updatedBatches;
      final minLevel = item['minStockLevel'] as int? ?? 50;
      item['status'] = newQty <= 0
          ? 'غير متوفر'
          : newQty <= minLevel
              ? 'منخفض'
              : 'متوفر';
      notifyListeners();

      return adjustment;
    }
    return null;
  }

  /// تسوية كمية مخزون الصيدلية يدوياً وإرجاع فرق التكلفة للترحيل المحاسبي
  Map<String, dynamic>? adjustPharmacyStockQty(int index, int newQty) {
    if (index >= 0 && index < _pharmacyInventoryList.length && newQty >= 0) {
      final item = _pharmacyInventoryList[index];
      final oldQty = (item['availableQty'] as num?)?.toInt() ?? 0;
      final deltaQty = newQty - oldQty;
      item['availableQty'] = newQty;
      notifyListeners();

      if (deltaQty == 0) return null;
      final unitCost = getProductCostPrice(
        (item['name'] ?? '').toString(),
        sku: item['sku']?.toString(),
        fallback: 20.0,
      );
      return {
        'itemName': (item['name'] ?? 'صنف صيدلية').toString(),
        'deltaQty': deltaQty,
        'isShortage': deltaQty < 0,
        'costAmount': double.parse((deltaQty.abs() * unitCost).toStringAsFixed(2)),
      };
    }
    return null;
  }

  /// تحويل كمية من المخزن الرئيسي إلى مخزون الصيدلية وإرجاع التكلفة المنقولة
  double transferStockToPharmacy(int mainWarehouseIndex, int qtyToTransfer, {
    void Function(double totalCost)? postTransfer,
  }) {
    if (mainWarehouseIndex >= 0 && mainWarehouseIndex < _mainWarehouseInventoryList.length && qtyToTransfer > 0) {
      final item = _mainWarehouseInventoryList[mainWarehouseIndex];
      final currentMainQty = SafeCast.toInt(item['mainQty']);
      if (currentMainQty >= qtyToTransfer) {
        final rawBatches = item['batches'];
        if (rawBatches is List && rawBatches.isNotEmpty) {
          final validBatchQty = rawBatches
              .whereType<Map>()
              .where((b) => !isDateExpired(b['expiryDate']?.toString()))
              .fold<int>(0, (s, b) => s + SafeCast.toInt(b['qty']));
          if (validBatchQty < qtyToTransfer) {
            throw Exception('لا يمكن تحويل الصنف "${item['name']}" — الرصيد الصالح غير المنتهي ($validBatchQty) أقل من المطلوب ($qtyToTransfer)');
          }
        } else if (isDateExpired(item['expiryDate']?.toString())) {
          throw Exception('لا يمكن تحويل الصنف "${item['name']}" إلى الصيدلية لانتهاء صلاحيته (${item['expiryDate']})');
        }

        // Deduct from Main Warehouse & update batches (FEFO non-expired)
        final remainingMain = currentMainQty - qtyToTransfer;
        final stockCost = SafeCast.toDouble(item['costPrice']);
        var transferCost = stockCost * qtyToTransfer;
        List<Map<String, dynamic>>? remainingBatches;
        String transferredBatch = (item['batchNo'] ?? '').toString();
        String transferredExpiry = (item['expiryDate'] ?? '').toString();
        if (rawBatches is List && rawBatches.isNotEmpty) {
          transferCost = 0;
          final batches = rawBatches.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList();
          batches.sort((a, b) => (a['expiryDate'] ?? '9999-12-31').toString().compareTo((b['expiryDate'] ?? '9999-12-31').toString()));
          int remain = qtyToTransfer;
          String? firstBatch;
          String? firstExp;
          for (final b in batches) {
            if (isDateExpired(b['expiryDate']?.toString())) continue;
            final bq = SafeCast.toInt(b['qty']);
            if (bq <= 0 || remain <= 0) continue;
            final take = remain <= bq ? remain : bq;
            transferCost += take * SafeCast.toDouble(b['costPrice'], stockCost);
            b['qty'] = bq - take;
            remain -= take;
            firstBatch ??= (b['batchNo'] ?? '').toString();
            firstExp ??= (b['expiryDate'] ?? '').toString();
          }
          batches.removeWhere((b) => SafeCast.toInt(b['qty']) <= 0);
          remainingBatches = batches;
          if (firstBatch != null && firstBatch.isNotEmpty) transferredBatch = firstBatch;
          if (firstExp != null && firstExp.isNotEmpty) transferredExpiry = firstExp;
        }
        transferCost = SafeCast.roundMoney(transferCost);
        postTransfer?.call(transferCost);
        item['mainQty'] = remainingMain;
        if (remainingBatches != null) item['batches'] = remainingBatches;
        final minLevel = SafeCast.toInt(item['minStockLevel'], 50);
        item['status'] = _computeStockStatus(remainingMain, minLevel, item['status']?.toString());

        final unitCost = transferCost / qtyToTransfer;
        final itemBarcode = (item['barcode'] ?? '').toString().trim();
        final resolvedBarcode = itemBarcode.isNotEmpty
            ? itemBarcode
            : generateEan13Barcode('${item['sku']}-${item['name']}');
        // Add/Update in Pharmacy Inventory (match by barcode, SKU, or canonical name)
        final pharmIdx = _findInventoryIndex(
          _pharmacyInventoryList,
          barcode: resolvedBarcode,
          sku: item['sku']?.toString(),
          name: (item['name'] ?? '').toString(),
        );
        if (pharmIdx != -1) {
          final prevQty = SafeCast.toInt(_pharmacyInventoryList[pharmIdx]['availableQty']);
          final oldCost = SafeCast.toDouble(_pharmacyInventoryList[pharmIdx]['costPrice'], unitCost);
          _pharmacyInventoryList[pharmIdx]['availableQty'] = prevQty + qtyToTransfer;
          if ((_pharmacyInventoryList[pharmIdx]['barcode'] ?? '').toString().trim().isEmpty) {
            _pharmacyInventoryList[pharmIdx]['barcode'] = resolvedBarcode;
          }
          if (unitCost > 0 && prevQty + qtyToTransfer > 0) {
            _pharmacyInventoryList[pharmIdx]['costPrice'] =
                SafeCast.roundMoney(((prevQty * oldCost) + (qtyToTransfer * unitCost)) / (prevQty + qtyToTransfer));
          }
          final sellPrice = SafeCast.toDouble(item['sellingPrice']);
          if (sellPrice > 0) {
            _pharmacyInventoryList[pharmIdx]['sellingPrice'] = sellPrice;
          }
          if (transferredBatch.isNotEmpty) {
            _pharmacyInventoryList[pharmIdx]['batchNo'] = transferredBatch;
          }
          if (transferredExpiry.isNotEmpty) {
            _pharmacyInventoryList[pharmIdx]['expiryDate'] = transferredExpiry;
          }
        } else {
          _pharmacyInventoryList.insert(0, {
            'name': item['name'],
            'activeIngredients': item['activeIngredients'],
            'category': item['category'] ?? 'أدوية بيطرية',
            'minStockLevel': 10,
            'unitDosage': item['unit'] ?? 'علبة',
            'sku': item['sku'],
            'barcode': resolvedBarcode,
            'availableQty': qtyToTransfer,
            'reorderPoint': item['minStockLevel'] ?? 25,
            'costPrice': unitCost,
            'sellingPrice': SafeCast.toDouble(item['sellingPrice']),
            'batchNo': transferredBatch,
            'expiryDate': transferredExpiry,
          });
        }
        logBarcodeEvent(
          barcode: resolvedBarcode,
          itemName: (item['name'] ?? '').toString(),
          action: 'تحويل مخزني',
          qty: qtyToTransfer,
          referenceId: (item['sku'] ?? 'TRANSFER').toString(),
          status: 'منقول إلى الصيدلية',
        );
        notifyListeners();
        return transferCost;
      }
    }
    throw Exception('الكمية المطلوبة تتجاوز الرصيد المتاح للتحويل');
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PHARMACY PURCHASE ORDERS & DISPENSING STATE (طلبات الشراء في الصيدلية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pharmacyOrdersList = [
    {
      'id': '1231-0981-1209-6709',
      'prescriptionBarcode': 'RX-1231-0981-1209-6709',
      'date': '12 - 7 - 2026',
      'clientName': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'bookingNo': '16',
      'animalName': 'الكلب دوغلاس',
      'gender': 'ذكر',
      'species': 'كلب',
      'breed': 'كلب بولدوغ',
      'birthDate': '1 / 5 / 2022',
      'age': '4 سنوات',
      'weight': '23 كيلوجرام',
      'color': 'بني مخضر',
      'allergies': 'لا يوجد',
      'source': 'الرسبشن / تحويل عيادة',
      'status': 'قيد الانتظار',
      'vitals': [
        {'id': 1, 'name': 'قياس نبضات القلب', 'val': '172', 'unit': 'BPM', 'cost': 20},
      ],
      'diagnosis': 'عرج في الطرف الخلفي الأيسر منذ 5 أيام بعد القفز من مكان مرتفع.\nالكلب واع وحالته العامة مستقرة.\nوجود عرج متوسط إلى شديد بالطرف الخلفي الأيسر.\nألم عند تحريك مفصل الركبة.\nتورم بسيط حول مفصل الركبة.',
      'medicalOperations': [
        {'id': 1, 'name': 'عملية تنظيف قناة الأذن جراحياً', 'date': '7 - 12 - 2026', 'cost': 1100, 'status': 'عملية معلقة'},
      ],
      'labTests': [
        {'id': 1, 'name': 'تحاليل معمل', 'cost': 56},
      ],
      'prescribedMedicines': [
        {'id': 1, 'name': 'مسكن آلام ريماديل 50 ملغ', 'barcode': '6281001090014', 'qty': 2, 'scannedQty': 0, 'unitPrice': 120.0, 'total': 240.0},
        {'id': 2, 'name': 'مرهم مطهر ومضاد للالتهاب', 'barcode': '6281001090021', 'qty': 1, 'scannedQty': 0, 'unitPrice': 85.0, 'total': 85.0},
      ],
      'grandTotal': 1481.0,
    },
    {
      'id': '1231-0981-1209-6710',
      'prescriptionBarcode': 'RX-1231-0981-1209-6710',
      'date': '12 - 7 - 2026',
      'clientName': 'عبدالله الشمري',
      'phone': '+966 554321098',
      'bookingNo': '17',
      'animalName': 'الفرس أصيلة',
      'gender': 'أنثى',
      'species': 'خيل',
      'breed': 'عربي أصيل',
      'birthDate': '10 / 2 / 2020',
      'age': '6 سنوات',
      'weight': '420 كيلوجرام',
      'color': 'أشقر',
      'allergies': 'لا يوجد',
      'source': 'الرسبشن / تحويل عيادة',
      'status': 'قيد الانتظار',
      'vitals': [
        {'id': 1, 'name': 'قياس الحرارة', 'val': '38.5', 'unit': 'C°', 'cost': 20},
      ],
      'diagnosis': 'التهاب المفاصل الخفيف مع إجهاد عضلي.',
      'medicalOperations': [],
      'labTests': [
        {'id': 1, 'name': 'فحص مسح الدم الكامل', 'cost': 120},
      ],
      'prescribedMedicines': [
        {'id': 1, 'name': 'فيتامينات ومقويات للخيول', 'barcode': '6281001090038', 'qty': 1, 'scannedQty': 0, 'unitPrice': 250.0, 'total': 250.0},
      ],
      'grandTotal': 390.0,
    },
    {
      'id': 'DIR-2026-9901',
      'prescriptionBarcode': 'RX-DIR-2026-9901',
      'date': '12 - 7 - 2026',
      'clientName': 'سلطان المطيري',
      'phone': '+966 501122334',
      'bookingNo': 'مباشر',
      'animalName': 'القطة لوسي',
      'gender': 'أنثى',
      'species': 'قطط',
      'breed': 'شيرازي',
      'birthDate': '12 / 8 / 2023',
      'age': '3 سنوات',
      'weight': '4 كيلوجرام',
      'color': 'أبيض',
      'allergies': 'حساسية من البنسلين',
      'source': 'توجه المريض للصيدلية مباشرة',
      'status': 'تم الصرف',
      'vitals': [],
      'diagnosis': 'طلب دواء وقائي وتطعيمات مباشرة من الصيدلية بدون كشف طبي.',
      'medicalOperations': [],
      'labTests': [],
      'prescribedMedicines': [
        {'id': 1, 'name': 'قطرة عيون ومطهر أذن للقطط', 'barcode': '6281001090045', 'qty': 1, 'scannedQty': 1, 'unitPrice': 60.0, 'total': 60.0},
        {'id': 2, 'name': 'أقراص طاردة للديدان', 'barcode': '6281001090052', 'qty': 1, 'scannedQty': 1, 'unitPrice': 45.0, 'total': 45.0},
      ],
      'grandTotal': 105.0,
    },
  ];

  List<Map<String, dynamic>> get pharmacyOrdersList => List.unmodifiable(_pharmacyOrdersList);

  /// استكمال حقول الباركود و SKU والكمية الممسوحة لكل دواء في الوصفة من مخزون/دليل الصيدلية
  List<Map<String, dynamic>> _normalizePrescribedMedicines(List<Map<String, dynamic>> medicines, {int startId = 1}) {
    final List<Map<String, dynamic>> result = [];
    int seq = startId;
    for (final raw in medicines) {
      final m = Map<String, dynamic>.from(raw);
      final name = (m['name'] ?? '').toString().trim();
      final sku = m['sku']?.toString();
      final barcode = m['barcode']?.toString();
      final phIdx = _findInventoryIndex(_pharmacyInventoryList, barcode: barcode, sku: sku, name: name);
      final prIdx = _findInventoryIndex(_pharmacyProductsList, barcode: barcode, sku: sku, name: name);
      final mwIdx = _findInventoryIndex(_mainWarehouseInventoryList, barcode: barcode, sku: sku, name: name);
      final matched = phIdx != -1
          ? _pharmacyInventoryList[phIdx]
          : (prIdx != -1 ? _pharmacyProductsList[prIdx] : (mwIdx != -1 ? _mainWarehouseInventoryList[mwIdx] : null));
      m['id'] = m['id'] ?? seq;
      seq++;
      final resolvedBarcode = (m['barcode'] ?? '').toString().trim().isNotEmpty
          ? normalizeBarcode(m['barcode'].toString())
          : (matched?['barcode']?.toString().trim() ?? '');
      if (resolvedBarcode.isNotEmpty) m['barcode'] = resolvedBarcode;
      final resolvedSku = (m['sku'] ?? '').toString().trim().isNotEmpty
          ? m['sku'].toString().trim()
          : (matched?['sku']?.toString().trim() ?? '');
      if (resolvedSku.isNotEmpty) m['sku'] = resolvedSku;
      m['scannedQty'] = SafeCast.toInt(m['scannedQty']);
      result.add(m);
    }
    return result;
  }

  String addDirectPharmacyOrder({
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required List<Map<String, dynamic>> medicines,
    String animalScope = 'single',
    int headCount = 1,
    String paymentMethod = 'كاش',
    double paidAmount = 0.0,
  }) {
    final safeHeadCount = headCount < 1 ? 1 : headCount;
    final resolvedAnimalName = formatAnimalScopeDisplay(
      animalScope: animalScope,
      headCount: safeHeadCount,
      baseName: animalName,
      species: species,
    );
    final scopeLabel = scopeBadgeLabel(animalScope, safeHeadCount);
    final normalizedMedicines = _normalizePrescribedMedicines(medicines);

    double total = 0;
    for (var m in normalizedMedicines) {
      total += SafeCast.toDouble(m['total']);
    }

    final year = DateTime.now().year;
    String newId;
    do {
      newId = 'DIR-$year-${++_directOrderSeq}';
    } while (_pharmacyOrdersList.any((o) => o['id'] == newId));

    final linkedInvId = createDirectInvoice(
      clientName: clientName,
      phone: phone,
      animalName: resolvedAnimalName,
      species: species,
      serviceType: 'صرف مستلزمات وصيدلية',
      items: normalizedMedicines
          .map((m) => {
                'name': m['name'],
                if (m['sku'] != null) 'sku': m['sku'],
                if (m['barcode'] != null) 'barcode': m['barcode'],
                'qty': m['qty'],
                'unitPrice': m['unitPrice'],
                'total': m['total'],
                'category': 'صيدلية بيطرية',
                'pharmacyOrderId': newId,
                if (m['perHeadQty'] != null) 'perHeadQty': m['perHeadQty'],
              })
          .toList(),
      notes: 'طلب صيدلية مباشر ($newId) — $scopeLabel',
      paymentMethod: paymentMethod,
      paidAmount: paidAmount,
      linkedOrderId: newId,
      animalScope: animalScope,
      headCount: safeHeadCount,
    );
    final invRow = findInvoiceById(linkedInvId);
    final invPayStatus = (invRow?['paymentStatus'] ?? 'غير مدفوعة').toString();

    _pharmacyOrdersList.insert(0, {
      'id': newId,
      'prescriptionBarcode': 'RX-$newId',
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'clientName': clientName,
      'phone': phone,
      'bookingNo': 'مباشر',
      'animalName': resolvedAnimalName,
      'animalScope': animalScope,
      'headCount': safeHeadCount,
      'scopeLabel': scopeLabel,
      'gender': safeHeadCount > 1 ? 'مختلط / قطيع' : 'غير محدد',
      'species': species,
      'breed': 'غير محدد',
      'birthDate': '-',
      'age': safeHeadCount > 1 ? '$safeHeadCount رأس' : '-',
      'weight': '-',
      'color': '-',
      'allergies': 'لا يوجد',
      'source': 'توجه المريض للصيدلية مباشرة',
      'status': 'قيد الانتظار',
      'paymentStatus': invPayStatus,
      'linkedInvoiceId': linkedInvId,
      'vitals': [],
      'diagnosis': 'شراء مباشر من الصيدلية ($scopeLabel).',
      'medicalOperations': [],
      'labTests': [],
      'prescribedMedicines': normalizedMedicines,
      'grandTotal': total,
    });
    notifyListeners();
    return newId;
  }

  /// تحويل وصفة طبية أو خلطة علاجية من العيادة (VisitDetailScreen) أو الاستقبال إلى طلبات الصيدلية وربطها بنفس الفاتورة أو دمجها بطلب قيد الانتظار
  String addPharmacyOrderFromVisit({
    required String bookingNo,
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required String breed,
    required String diagnosis,
    required List<Map<String, dynamic>> medicines,
    String animalScope = 'single',
    int headCount = 1,
    String? existingInvoiceId,
    bool mergeWithPendingOrder = false,
  }) {
    final safeHeadCount = headCount < 1 ? 1 : headCount;
    final resolvedAnimalName = formatAnimalScopeDisplay(
      animalScope: animalScope,
      headCount: safeHeadCount,
      baseName: animalName,
      species: species,
    );
    final scopeLabel = scopeBadgeLabel(animalScope, safeHeadCount);
    final resolvedSpecies = (species.trim().isEmpty || species.trim() == 'كلب') && inferSpeciesFromText(resolvedAnimalName).isNotEmpty && inferSpeciesFromText(resolvedAnimalName) != 'كلاب'
        ? inferSpeciesFromText(resolvedAnimalName)
        : (species.trim().isNotEmpty ? species.trim() : 'غير محدد');

    // التحقق من إمكانية الدمج مع طلب قيد الانتظار لنفس الفاتورة لتجميع أدوية الوصفة والخلطة في طلب صرف واحد مترابط
    if (mergeWithPendingOrder && existingInvoiceId != null && existingInvoiceId.isNotEmpty) {
      final pendingIdx = _pharmacyOrdersList.indexWhere(
        (o) => o['linkedInvoiceId'] == existingInvoiceId && o['status'] == 'قيد الانتظار',
      );
      if (pendingIdx != -1) {
        final order = _pharmacyOrdersList[pendingIdx];
        final currentList = (order['prescribedMedicines'] as List?)?.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
        final normalizedAdditions = _normalizePrescribedMedicines(medicines, startId: currentList.length + 1);
        double addTotal = 0.0;
        for (final m in normalizedAdditions) {
          addTotal += SafeCast.toDouble(m['total']);
        }
        currentList.addAll(normalizedAdditions);
        order['prescribedMedicines'] = currentList;
        order['grandTotal'] = SafeCast.roundMoney(SafeCast.toDouble(order['grandTotal']) + addTotal);
        order['species'] = resolvedSpecies;
        order['animalName'] = resolvedAnimalName;
        order['animalScope'] = animalScope;
        order['headCount'] = safeHeadCount;
        order['scopeLabel'] = scopeLabel;
        if (breed.trim().isNotEmpty) order['breed'] = breed.trim();
        if (diagnosis.trim().isNotEmpty) {
          final oldDiag = (order['diagnosis'] ?? '').toString().trim();
          if (!oldDiag.contains(diagnosis.trim())) {
            order['diagnosis'] = oldDiag.isEmpty ? diagnosis.trim() : '$oldDiag\n${diagnosis.trim()}';
          }
        }
        final mappedAdditions = normalizedAdditions
            .map((m) => {
                  'name': m['name'],
                  if (m['sku'] != null) 'sku': m['sku'],
                  if (m['barcode'] != null) 'barcode': m['barcode'],
                  'qty': m['qty'],
                  'unitPrice': m['unitPrice'],
                  'total': m['total'],
                  'category': m['isMixture'] == true ? 'خلطة علاجية' : 'صيدلية بيطرية',
                  'pharmacyOrderId': order['id'].toString(),
                  if (m['perHeadQty'] != null) 'perHeadQty': m['perHeadQty'],
                })
            .toList();
        if (_invoicesList.any((inv) => inv['id'] == existingInvoiceId)) {
          appendInvoiceItems(
            existingInvoiceId,
            mappedAdditions,
            note: 'إضافة أدوية/خلطة إلى طلب الصيدلية (${order['id']})',
            linkedOrderId: order['id'].toString(),
          );
        }
        notifyListeners();
        return order['id'].toString();
      }
    }

    final normalizedMedicines = _normalizePrescribedMedicines(medicines);
    double total = 0;
    for (var m in normalizedMedicines) {
      total += SafeCast.toDouble(m['total']);
    }
    String newId;
    do {
      newId = 'PHM-VIS-${++_visitOrderSeq}';
    } while (_pharmacyOrdersList.any((o) => o['id'] == newId));
    final mappedItems = normalizedMedicines
        .map((m) => {
              'name': m['name'],
              if (m['sku'] != null) 'sku': m['sku'],
              if (m['barcode'] != null) 'barcode': m['barcode'],
              'qty': m['qty'],
              'unitPrice': m['unitPrice'],
              'total': m['total'],
              'category': m['isMixture'] == true ? 'خلطة علاجية' : 'صيدلية بيطرية',
              'pharmacyOrderId': newId,
              if (m['perHeadQty'] != null) 'perHeadQty': m['perHeadQty'],
            })
        .toList();

    String linkedInvId;
    if (existingInvoiceId != null &&
        existingInvoiceId.isNotEmpty &&
        _invoicesList.any((inv) => inv['id'] == existingInvoiceId)) {
      linkedInvId = existingInvoiceId;
      appendInvoiceItems(
        existingInvoiceId,
        mappedItems,
        note: 'إضافة وصفة صيدلية ($newId)',
        linkedOrderId: newId,
      );
    } else {
      linkedInvId = createDirectInvoice(
        clientName: clientName,
        phone: phone,
        animalName: resolvedAnimalName,
        species: resolvedSpecies,
        serviceType: 'صرف دوا ومستلزمات صيدلانية',
        items: mappedItems,
        notes: 'وصفة محولة من العيادة - حجز رقم $bookingNo ($newId) — $scopeLabel',
        paymentMethod: 'كاش',
        paidAmount: 0.0,
        linkedOrderId: newId,
        animalScope: animalScope,
        headCount: safeHeadCount,
      );
    }

    final invRow = findInvoiceById(linkedInvId);
    final currentPayStatus = (invRow?['paymentStatus'] ?? 'غير مدفوعة').toString();

    _pharmacyOrdersList.insert(0, {
      'id': newId,
      'prescriptionBarcode': 'RX-$newId',
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'clientName': clientName,
      'phone': phone,
      'bookingNo': bookingNo,
      'animalName': resolvedAnimalName,
      'animalScope': animalScope,
      'headCount': safeHeadCount,
      'scopeLabel': scopeLabel,
      'gender': safeHeadCount > 1 ? 'مختلط / قطيع' : 'غير محدد',
      'species': resolvedSpecies,
      'breed': breed.trim().isNotEmpty ? breed.trim() : 'غير محدد',
      'birthDate': '-',
      'age': safeHeadCount > 1 ? '$safeHeadCount رأس' : '-',
      'weight': '-',
      'color': '-',
      'allergies': 'لا يوجد',
      'source': 'الرسبشن / تحويل عيادة',
      'status': 'قيد الانتظار',
      'paymentStatus': currentPayStatus,
      'linkedInvoiceId': linkedInvId,
      'vitals': [],
      'diagnosis': diagnosis.isNotEmpty ? diagnosis : 'وصفة علاجية محولة من العيادة البيطرية ($scopeLabel)',
      'medicalOperations': [],
      'labTests': [],
      'prescribedMedicines': normalizedMedicines,
      'grandTotal': total,
    });
    notifyListeners();
    return newId;
  }

  /// البحث عن طلب صيدلية مرتبط بفاتورة محددة (مع أولوية للطلب قيد الانتظار)
  Map<String, dynamic>? findPharmacyOrderByInvoiceId(String invoiceId) {
    final clean = invoiceId.trim();
    if (clean.isEmpty) return null;
    final pendingIdx = _pharmacyOrdersList.indexWhere(
      (o) => o['linkedInvoiceId']?.toString() == clean && o['status'] == 'قيد الانتظار',
    );
    if (pendingIdx != -1) return _pharmacyOrdersList[pendingIdx];
    final anyIdx = _pharmacyOrdersList.indexWhere(
      (o) => o['linkedInvoiceId']?.toString() == clean && o['status'] != 'ملغاة',
    );
    return anyIdx != -1 ? _pharmacyOrdersList[anyIdx] : null;
  }

  /// إنشاء طلب صيدلية مفتوح تلقائياً عند إثبات الحضور في الاستقبال لخدمة الصيدلية (سواء صيدلية فقط أو مع خدمات أخرى)
  String ensurePharmacyOrderForReservation({
    required String bookingNo,
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required String linkedInvoiceId,
    String breed = 'غير محدد',
    String animalScope = 'single',
    int headCount = 1,
    bool isPharmacyOnly = false,
  }) {
    final existing = findPharmacyOrderByInvoiceId(linkedInvoiceId);
    if (existing != null) {
      return existing['id'].toString();
    }

    final safeHeadCount = headCount < 1 ? 1 : headCount;
    final resolvedAnimalName = formatAnimalScopeDisplay(
      animalScope: animalScope,
      headCount: safeHeadCount,
      baseName: animalName,
      species: species,
    );
    final scopeLabel = scopeBadgeLabel(animalScope, safeHeadCount);
    final resolvedSpecies = species.trim().isNotEmpty ? species.trim() : 'غير محدد';

    String newId;
    do {
      newId = 'PHM-VIS-${++_visitOrderSeq}';
    } while (_pharmacyOrdersList.any((o) => o['id'] == newId));

    final invRow = findInvoiceById(linkedInvoiceId);
    if (invRow != null && (invRow['linkedOrderId']?.toString().isEmpty ?? true)) {
      invRow['linkedOrderId'] = newId;
    }
    final currentPayStatus = (invRow?['paymentStatus'] ?? 'غير مدفوعة').toString();

    _pharmacyOrdersList.insert(0, {
      'id': newId,
      'prescriptionBarcode': 'RX-$newId',
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'clientName': clientName,
      'phone': phone,
      'bookingNo': bookingNo,
      'animalName': resolvedAnimalName,
      'animalScope': animalScope,
      'headCount': safeHeadCount,
      'scopeLabel': scopeLabel,
      'gender': safeHeadCount > 1 ? 'مختلط / قطيع' : 'غير محدد',
      'species': resolvedSpecies,
      'breed': breed.trim().isNotEmpty ? breed.trim() : 'غير محدد',
      'birthDate': '-',
      'age': safeHeadCount > 1 ? '$safeHeadCount رأس' : '-',
      'weight': '-',
      'color': '-',
      'allergies': 'لا يوجد',
      'source': isPharmacyOnly ? 'طلب صيدلية مباشرة من الاستقبال' : 'حجز استقبال — خدمة صيدلية',
      'isPharmacyOnly': isPharmacyOnly,
      'status': 'قيد الانتظار',
      'paymentStatus': currentPayStatus,
      'linkedInvoiceId': linkedInvoiceId,
      'vitals': [],
      'diagnosis': isPharmacyOnly
          ? 'طلب صيدلية فقط ($scopeLabel) — يُضيف الصيدلي العلاجات مباشرة بدون مرور على الطبيب البيطري.'
          : 'حجز مشمول بخدمة الصيدلية ($scopeLabel) — بانتظار إضافة أو مراجعة العلاجات.',
      'medicalOperations': [],
      'labTests': [],
      'prescribedMedicines': <Map<String, dynamic>>[],
      'grandTotal': 0.0,
    });
    notifyListeners();
    return newId;
  }

  /// مزامنة قائمة أدوية طلب الصيدلية مع الفاتورة المرتبطة وإعادة احتساب الإجماليات والضريبة ورصيد العميل
  void _syncPharmacyOrderToLinkedInvoice(Map<String, dynamic> order, {String? actionNote}) {
    final meds = (order['prescribedMedicines'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        <Map<String, dynamic>>[];

    final double orderNet = SafeCast.roundMoney(
      meds.fold<double>(0.0, (s, m) => s + SafeCast.toDouble(m['total'])),
    );
    order['grandTotal'] = orderNet;

    final orderId = (order['id'] ?? '').toString();
    final linkedInvId = (order['linkedInvoiceId'] ?? '').toString();
    if (linkedInvId.isEmpty) return;

    final invIdx = _invoicesList.indexWhere((inv) => inv['id'] == linkedInvId);
    if (invIdx == -1) return;
    final inv = _invoicesList[invIdx];
    if (inv['paymentStatus'] == 'ملغاة') return;

    final oldGrand = SafeCast.toDouble(inv['grandTotal']);
    final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);
    final existingItems = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);

    // الإبقاء على بنود العيادة والمختبر والعمليات كما هي، واستبدال بنود الصيدلية التابعة لهذا الطلب فقط
    final preservedItems = existingItems.where((it) {
      final itemOrderId = (it['pharmacyOrderId'] ?? '').toString();
      if (itemOrderId.isNotEmpty) {
        return itemOrderId != orderId;
      }
      final cat = (it['category'] ?? '').toString();
      final isPharmCat = cat == 'صيدلية بيطرية' || cat == 'خلطة علاجية' || cat.contains('صيدل');
      return !isPharmCat;
    }).toList();

    final mappedPharmItems = meds.map((m) => <String, dynamic>{
          'name': m['name'],
          if (m['sku'] != null) 'sku': m['sku'],
          if (m['barcode'] != null) 'barcode': m['barcode'],
          'qty': m['qty'],
          'unitPrice': m['unitPrice'],
          'total': m['total'],
          'category': m['isMixture'] == true ? 'خلطة علاجية' : 'صيدلية بيطرية',
          'pharmacyOrderId': orderId,
          if (m['perHeadQty'] != null) 'perHeadQty': m['perHeadQty'],
        }).toList();

    final updatedItems = [...preservedItems, ...mappedPharmItems];
    final deltas = _recalculateInvoiceTotals(inv, updatedItems);
    if (updatedItems.isEmpty) {
      inv['workflowStatus'] = 'قيد الخدمة';
    } else {
      inv['workflowStatus'] = 'جاهزة للتحصيل';
    }
    if ((inv['linkedOrderId']?.toString().isEmpty ?? true) && orderId.isNotEmpty) {
      inv['linkedOrderId'] = orderId;
    }
    if (actionNote != null && actionNote.trim().isNotEmpty) {
      final actions = List<String>.from(inv['completedActions'] as List? ?? const []);
      actions.add(actionNote.trim());
      inv['completedActions'] = actions;
    }

    final newGrand = deltas['grandTotal'] ?? oldGrand;
    final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
    _syncClientInvoiceAdjustment(
      clientName: (inv['clientName'] ?? '').toString(),
      phone: (inv['phone'] ?? '').toString(),
      totalDelta: newGrand - oldGrand,
      remainingDelta: newRemaining - oldRemaining,
    );
    order['paymentStatus'] = (inv['paymentStatus'] ?? 'غير مدفوعة').toString();

    // مزامنة السجل السريري للزيارة المرتبطة حتى يرى الطبيب/ملف المريض آخر تعديلات الصيدلية
    final resIdx = _reservationsVisitsList.indexWhere((r) => r['linkedInvoiceId'] == linkedInvId);
    if (resIdx != -1) {
      _reservationsVisitsList[resIdx]['pharmacyCount'] = meds.length;
    }
  }

  /// إضافة علاج جديد بواسطة الصيدلي إلى طلب الصيدلية والفاتورة المرتبطة
  Map<String, dynamic> addMedicineToPharmacyOrder(
    String orderId,
    Map<String, dynamic> medicine,
  ) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) return {'ok': false, 'error': 'لم يتم العثور على طلب الصيدلية'};
    final order = _pharmacyOrdersList[idx];
    if (order['status'] == 'تم الصرف' || order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'لا يمكن تعديل طلب تم صرفه أو إلغاؤه'};
    }
    final name = (medicine['name'] ?? '').toString().trim();
    final qty = SafeCast.toInt(medicine['qty'], 1);
    if (name.isEmpty || qty <= 0) {
      return {'ok': false, 'error': 'يرجى تحديد اسم الدواء وكمية صالحة أكبر من الصفر'};
    }

    final currentList = (order['prescribedMedicines'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        <Map<String, dynamic>>[];

    final normalized = _normalizePrescribedMedicines([medicine], startId: currentList.length + 1);
    currentList.addAll(normalized);
    order['prescribedMedicines'] = currentList;
    _syncPharmacyOrderToLinkedInvoice(order, actionNote: 'الصيدلية: إضافة علاج ($name × $qty)');
    notifyListeners();
    return {'ok': true, 'orderId': orderId, 'grandTotal': order['grandTotal']};
  }

  /// تعديل علاج (الصنف أو الكمية أو السعر أو الجرعة) بواسطة الصيدلي ومزامنة الفاتورة
  Map<String, dynamic> updateMedicineInPharmacyOrder(
    String orderId,
    int medicineIndex, {
    String? name,
    String? sku,
    String? barcode,
    int? qty,
    double? unitPrice,
    String? dosageInstructions,
  }) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) return {'ok': false, 'error': 'لم يتم العثور على طلب الصيدلية'};
    final order = _pharmacyOrdersList[idx];
    if (order['status'] == 'تم الصرف' || order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'لا يمكن تعديل طلب تم صرفه أو إلغاؤه'};
    }
    final currentList = (order['prescribedMedicines'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        <Map<String, dynamic>>[];
    if (medicineIndex < 0 || medicineIndex >= currentList.length) {
      return {'ok': false, 'error': 'العلاج المحدد غير موجود في الطلب'};
    }

    final item = Map<String, dynamic>.from(currentList[medicineIndex]);
    final oldName = (item['name'] ?? '').toString();
    final newName = (name != null && name.trim().isNotEmpty) ? name.trim() : oldName;
    final newQty = qty ?? SafeCast.toInt(item['qty'], 1);
    if (newQty <= 0) {
      return {'ok': false, 'error': 'الكمية يجب أن تكون أكبر من الصفر'};
    }
    final newUnitPrice = unitPrice ?? SafeCast.toDouble(item['unitPrice']);
    final bool productChanged = newName != oldName;

    item['name'] = newName;
    if (sku != null) item['sku'] = sku;
    if (barcode != null) item['barcode'] = barcode;
    item['qty'] = newQty;
    item['unitPrice'] = newUnitPrice;
    item['total'] = SafeCast.roundMoney(newQty * newUnitPrice);
    if (dosageInstructions != null) {
      item['dosageInstructions'] = dosageInstructions.trim();
    }
    item['scannedQty'] = productChanged
        ? 0
        : SafeCast.toInt(item['scannedQty']).clamp(0, newQty);

    currentList[medicineIndex] = item;
    order['prescribedMedicines'] = currentList;
    _syncPharmacyOrderToLinkedInvoice(order, actionNote: 'الصيدلية: تعديل علاج ($newName × $newQty)');
    notifyListeners();
    return {'ok': true, 'orderId': orderId, 'grandTotal': order['grandTotal']};
  }

  /// حذف علاج بواسطة الصيدلي من طلب الصيدلية ومن الفاتورة المرتبطة
  Map<String, dynamic> removeMedicineFromPharmacyOrder(
    String orderId,
    int medicineIndex,
  ) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) return {'ok': false, 'error': 'لم يتم العثور على طلب الصيدلية'};
    final order = _pharmacyOrdersList[idx];
    if (order['status'] == 'تم الصرف' || order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'لا يمكن حذف علاج من طلب تم صرفه أو إلغاؤه'};
    }
    final currentList = (order['prescribedMedicines'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        <Map<String, dynamic>>[];
    if (medicineIndex < 0 || medicineIndex >= currentList.length) {
      return {'ok': false, 'error': 'العلاج المحدد غير موجود في الطلب'};
    }
    final removed = currentList.removeAt(medicineIndex);
    order['prescribedMedicines'] = currentList;
    _syncPharmacyOrderToLinkedInvoice(
      order,
      actionNote: 'الصيدلية: حذف علاج (${removed['name'] ?? '-'})',
    );
    notifyListeners();
    return {'ok': true, 'orderId': orderId, 'grandTotal': order['grandTotal']};
  }

  /// مزامنة حذف علاج من ملف الزيارة مع طلب الصيدلية قيد الانتظار المرتبط بنفس الفاتورة
  bool removeMedicineFromPendingPharmacyOrderByInvoice(String invoiceId, String medicineName) {
    final cleanInv = invoiceId.trim();
    final cleanName = medicineName.trim().toLowerCase();
    if (cleanInv.isEmpty || cleanName.isEmpty) return false;
    final idx = _pharmacyOrdersList.indexWhere(
      (o) => o['linkedInvoiceId']?.toString() == cleanInv && o['status'] == 'قيد الانتظار',
    );
    if (idx == -1) return false;
    final order = _pharmacyOrdersList[idx];
    final currentList = (order['prescribedMedicines'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        <Map<String, dynamic>>[];
    final medIdx = currentList.indexWhere(
      (m) => (m['name'] ?? '').toString().trim().toLowerCase().contains(cleanName),
    );
    if (medIdx == -1) return false;
    currentList.removeAt(medIdx);
    order['prescribedMedicines'] = currentList;
    order['grandTotal'] = SafeCast.roundMoney(
      currentList.fold<double>(0.0, (s, m) => s + SafeCast.toDouble(m['total'])),
    );
    notifyListeners();
    return true;
  }

  /// البحث عن طلب صيدلية برمز الباركود أو رقم الطلب أو رقم الحجز
  Map<String, dynamic>? findPharmacyOrderByBarcodeOrCode(String rawCode) {
    final code = normalizeBarcode(rawCode).toLowerCase();
    if (code.isEmpty) return null;
    final idx = _pharmacyOrdersList.indexWhere((o) {
      final id = (o['id'] ?? '').toString().trim().toLowerCase();
      final rx = (o['prescriptionBarcode'] ?? 'rx-$id').toString().trim().toLowerCase();
      final booking = (o['bookingNo'] ?? '').toString().trim().toLowerCase();
      return id == code || rx == code || (booking.isNotEmpty && booking != 'مباشر' && booking == code);
    });
    if (idx == -1) return null;
    return _pharmacyOrdersList[idx];
  }

  /// مسح باركود دواء بجهاز الماسح المتصل بالنظام للتحقق منه وتجهيزه للصرف في طلب الصيدلية
  Map<String, dynamic> scanMedicineForPharmacyOrder(
    String orderId,
    String rawBarcode, {
    int qty = 1,
    String? scannerId,
    String operatorName = 'الصيدلي',
  }) {
    final oIdx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (oIdx == -1) {
      return {'ok': false, 'error': 'لم يتم العثور على طلب الصيدلية'};
    }
    final order = _pharmacyOrdersList[oIdx];
    if (order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'الطلب ملغي ولا يمكن مسح أدوية له'};
    }

    Map<String, dynamic>? scanner;
    if (scannerId != null && scannerId.isNotEmpty) {
      final sIdx = _barcodeScanners.indexWhere((s) => s['id'] == scannerId);
      if (sIdx != -1) scanner = _barcodeScanners[sIdx];
    } else {
      scanner = getActiveScannerForDepartment('pharmacy');
    }
    if (scanner == null || scanner['status'] != 'متصل وجاهز') {
      return {
        'ok': false,
        'error': 'جهاز قارئ الباركود غير متصل بالنظام. يرجى توصيله من شاشة تعريف أجهزة الباركود.',
      };
    }

    final cleanCode = cleanScannedCode(rawBarcode, scannerId: scanner['id'].toString(), department: 'pharmacy');
    if (cleanCode.isEmpty) {
      return {'ok': false, 'error': 'قراءة الباركود فارغة'};
    }

    final medicines = (order['prescribedMedicines'] as List?) ?? [];
    Map<String, dynamic>? matchedMed;
    for (final rawM in medicines) {
      if (rawM is! Map) continue;
      final m = rawM as Map<String, dynamic>;
      final mBarcode = normalizeBarcode((m['barcode'] ?? '').toString());
      final mSku = (m['sku'] ?? '').toString().trim();
      final mName = (m['name'] ?? '').toString();
      bool isMatch = mBarcode.isNotEmpty && mBarcode.toLowerCase() == cleanCode.toLowerCase();
      if (!isMatch && mSku.isNotEmpty && mSku.toLowerCase() == cleanCode.toLowerCase()) {
        isMatch = true;
      }
      if (!isMatch) {
        final foundInfo = findMedicineByBarcode(cleanCode);
        if (foundInfo != null) {
          final foundName = (foundInfo['name'] ?? '').toString();
          final foundSku = (foundInfo['sku'] ?? '').toString();
          if (_canonicalMedKey(mName) == _canonicalMedKey(foundName) ||
              (mSku.isNotEmpty && mSku.toLowerCase() == foundSku.toLowerCase())) {
            isMatch = true;
            m['barcode'] = foundInfo['barcode'];
          }
        }
      }
      if (isMatch) {
        final reqQty = SafeCast.toInt(m['qty'], 1);
        final prevScanned = SafeCast.toInt(m['scannedQty']);
        if (prevScanned < reqQty || matchedMed == null) {
          matchedMed = m;
          if (prevScanned < reqQty) break;
        }
      }
    }

    if (matchedMed == null) {
      logBarcodeEvent(
        barcode: cleanCode,
        itemName: 'باركود غير مدرج بالوصفة',
        action: 'فحص طلب',
        qty: 0,
        referenceId: orderId,
        scannerId: scanner['id'].toString(),
        status: 'غير مطابق للطلب',
        operatorName: operatorName,
      );
      notifyListeners();
      return {
        'ok': false,
        'error': 'الباركود ($cleanCode) لا يطابق أي دواء مطلوب في هذا الطلب!',
      };
    }

    final reqQty = SafeCast.toInt(matchedMed['qty'], 1);
    final prevScanned = SafeCast.toInt(matchedMed['scannedQty']);
    if (prevScanned >= reqQty) {
      return {
        'ok': false,
        'error': 'تم مسح كامل الكمية المطلوبة من "${matchedMed['name']}" ($reqQty) مسبقاً.',
      };
    }

    final stepQty = qty < 1 ? 1 : qty;
    final nextScanned = (prevScanned + stepQty).clamp(0, reqQty);
    matchedMed['scannedQty'] = nextScanned;

    logBarcodeEvent(
      barcode: cleanCode,
      itemName: (matchedMed['name'] ?? '').toString(),
      action: 'فحص طلب',
      qty: nextScanned - prevScanned,
      referenceId: orderId,
      scannerId: scanner['id'].toString(),
      status: nextScanned >= reqQty ? 'مكتمل المسح' : 'جاري التجهيز',
      operatorName: operatorName,
    );

    final allVerified = medicines.whereType<Map>().every(
      (m) => SafeCast.toInt(m['scannedQty']) >= SafeCast.toInt(m['qty'], 1),
    );
    notifyListeners();
    return {
      'ok': true,
      'medicineName': matchedMed['name'],
      'barcode': cleanCode,
      'scannedQty': nextScanned,
      'requiredQty': reqQty,
      'allVerified': allVerified,
      'scannerName': scanner['name'],
    };
  }

  /// صرف طلبية الصيدلية مع التحقق من الرصيد والباركود وخصم الكميات الفعلية لكل مكونات الوصفة/الخلطة من مخزون الصيدلية
  /// وإرجاع تفاصيل الصرف والتكلفة لترحيل القيد المحاسبي
  Map<String, dynamic> dispensePharmacyOrder(
    String orderId, {
    bool requireBarcodeVerification = false,
    String? scannerId,
    String operatorName = 'الصيدلي',
  }) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) {
      return {'ok': false, 'error': 'لم يتم العثور على الطلب'};
    }
    final order = _pharmacyOrdersList[idx];
    if (order['status'] == 'تم الصرف') {
      return {'ok': false, 'error': 'تم صرف هذه الفاتورة مسبقاً'};
    }
    if (order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'لا يمكن صرف فاتورة ملغاة'};
    }

    final medicines = (order['prescribedMedicines'] as List?) ?? [];
    if (medicines.isEmpty) {
      return {
        'ok': false,
        'error': 'لا توجد أدوية في الطلب — يرجى إضافة علاج واحد على الأقل قبل الصرف',
      };
    }

    if (requireBarcodeVerification) {
      for (final m in medicines) {
        if (m is! Map) continue;
        final qty = SafeCast.toInt(m['qty']);
        final scannedQty = SafeCast.toInt(m['scannedQty']);
        if (qty > 0 && scannedQty < qty) {
          return {
            'ok': false,
            'error': 'يجب مسح باركود "${m['name']}" بالماسح الضوئي لكامل الكمية ($scannedQty / $qty) قبل الصرف.',
          };
        }
      }
    }

    // التحقق من توفر الرصيد للأصناف المسجلة في مخزون الصيدلية مع تجميع الكميات المكررة
    final Map<int, int> requiredByPharmIdx = {};
    for (final m in medicines) {
      final medName = (m['name'] ?? '').toString();
      final qty = (m['qty'] as num?)?.toInt() ?? 0;
      if (qty <= 0) continue;
      final pIdx = _findInventoryIndex(
        _pharmacyInventoryList,
        barcode: m['barcode']?.toString(),
        sku: m['sku']?.toString(),
        name: medName,
      );
      if (pIdx != -1) {
        requiredByPharmIdx[pIdx] = (requiredByPharmIdx[pIdx] ?? 0) + qty;
      }
    }
    for (final entry in requiredByPharmIdx.entries) {
      final invItem = _pharmacyInventoryList[entry.key];
      final totalQty = entry.value;
      if (isDateExpired(invItem['expiryDate']?.toString())) {
        return {
          'ok': false,
          'error': 'لا يمكن صرف الدواء "${invItem['name']}" لانتهاء صلاحيته (${invItem['expiryDate']})',
        };
      }
      final prodIdx = _findInventoryIndex(
        _pharmacyProductsList,
        barcode: invItem['barcode']?.toString(),
        sku: invItem['sku']?.toString(),
        name: (invItem['name'] ?? '').toString(),
      );
      if (prodIdx != -1 && _pharmacyProductsList[prodIdx]['isActive'] == false) {
        return {
          'ok': false,
          'error': 'لا يمكن صرف الدواء "${invItem['name']}" لأنه موقوف/غير نشط في دليل الأدوية',
        };
      }
      final avail = (invItem['availableQty'] as num?)?.toInt() ?? 0;
      if (avail < totalQty) {
        return {
          'ok': false,
          'error': 'الكمية المتاحة في مخزون الصيدلية من "${invItem['name']}" ($avail) أقل من المطلوب ($totalQty). يرجى إنشاء طلب إمداد من المخزن الرئيسي.',
        };
      }
    }

    double medsSalesTotal = 0.0;
    double medsCogsTotal = 0.0;

    for (final m in medicines) {
      final medName = (m['name'] ?? '').toString();
      final medBarcode = m['barcode']?.toString();
      final qty = SafeCast.toInt(m['qty']);
      final lineTotal = m['total'] != null
          ? SafeCast.toDouble(m['total'])
          : SafeCast.roundMoney(SafeCast.toDouble(m['unitPrice']) * qty);
      medsSalesTotal += lineTotal;

      final pIdx = _findInventoryIndex(
        _pharmacyInventoryList,
        barcode: medBarcode,
        sku: m['sku']?.toString(),
        name: medName,
      );
      double unitCost = getProductCostPrice(medName, barcode: medBarcode, sku: m['sku']?.toString(), fallback: 0.0);
      if (pIdx != -1) {
        final pharmItem = _pharmacyInventoryList[pIdx];
        if (qty > 0) {
          pharmItem['availableQty'] = (SafeCast.toInt(pharmItem['availableQty']) - qty).clamp(0, 100000000);
        }
        final pharmCost = SafeCast.toDouble(pharmItem['costPrice']);
        if (unitCost <= 0 && pharmCost > 0) {
          unitCost = pharmCost;
        }
        final usedBarcode = (medBarcode ?? pharmItem['barcode'] ?? '').toString().trim();
        if (usedBarcode.isNotEmpty) {
          logBarcodeEvent(
            barcode: usedBarcode,
            itemName: pharmItem['name'].toString(),
            action: 'صرف صيدلية',
            qty: qty,
            referenceId: orderId,
            scannerId: scannerId,
            status: 'تم الصرف والخصم',
            operatorName: operatorName,
          );
        }
      }
      if (unitCost > 0) {
        medsCogsTotal += unitCost * qty;
      } else if (pIdx == -1 && lineTotal > 0) {
        // Only estimate COGS for uncatalogued custom compound prescriptions
        medsCogsTotal += lineTotal * 0.65;
      }
    }

    order['status'] = 'تم الصرف';
    order['dispensedAt'] = DateTime.now().toIso8601String();
    order['dispensedBy'] = operatorName;

    final double grandTotal = medsSalesTotal > 0 ? medsSalesTotal : SafeCast.toDouble(order['grandTotal']);
    final linkedInvId = order['linkedInvoiceId']?.toString();
    Map<String, dynamic>? linkedInv;
    if (linkedInvId != null && linkedInvId.isNotEmpty) {
      markInvoiceCompletedAction(linkedInvId, 'تم صرف الأدوية من الصيدلية');
      linkedInv = findInvoiceById(linkedInvId);
    }
    notifyListeners();

    return {
      'ok': true,
      'orderId': orderId,
      'clientName': order['clientName'] ?? 'عميل الصيدلية',
      'totalSales': SafeCast.roundMoney(grandTotal),
      'totalCogs': SafeCast.roundMoney(medsCogsTotal),
      'linkedInvoiceId': linkedInvId,
      'linkedInvoicePaymentStatus': linkedInv?['paymentStatus']?.toString(),
      'linkedInvoicePaidAmount': SafeCast.toDouble(linkedInv?['paidAmount']),
      'isPaid': order['paymentStatus'] == 'مدفوعة' || linkedInv?['paymentStatus'] == 'مدفوعة',
    };
  }

  int _restorePharmacyOrderStock(Map<String, dynamic> order) {
    if (order['status'] != 'تم الصرف') return 0;
    final medicines = (order['prescribedMedicines'] as List?) ?? [];
    int restoredUnits = 0;
    for (final m in medicines) {
      final qty = (m['qty'] as num?)?.toInt() ?? 0;
      if (qty <= 0) continue;
      final pIdx = _findInventoryIndex(
        _pharmacyInventoryList,
        barcode: m['barcode']?.toString(),
        sku: m['sku']?.toString(),
        name: (m['name'] ?? '').toString(),
      );
      if (pIdx != -1) {
        _pharmacyInventoryList[pIdx]['availableQty'] =
            ((_pharmacyInventoryList[pIdx]['availableQty'] as num?)?.toInt() ?? 0) + qty;
        restoredUnits += qty;
      }
    }
    return restoredUnits;
  }

  bool pharmacyCancellationKeepsInvoice(
    Map<String, dynamic> order,
    Map<String, dynamic> invoice,
  ) => _itemsAfterPharmacyCancellation(order, invoice).isNotEmpty;

  List<Map<String, dynamic>> _itemsAfterPharmacyCancellation(
    Map<String, dynamic> order,
    Map<String, dynamic> invoice,
  ) {
    final items = List<Map<String, dynamic>>.from(invoice['items'] as List? ?? const []);
    final medicineNames = ((order['prescribedMedicines'] as List?) ?? const [])
        .whereType<Map>()
        .map((medicine) => (medicine['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toSet();
    return items.where((item) {
      final itemOrderId = item['pharmacyOrderId']?.toString().trim() ?? '';
      if (itemOrderId.isNotEmpty) return itemOrderId != order['id'];
      final category = (item['category'] ?? '').toString();
      final name = (item['name'] ?? '').toString().trim();
      return item['isPharmacyItem'] != true &&
          !category.contains('صيدل') &&
          !name.startsWith('علاج صيدلي:') &&
          !medicineNames.contains(name);
    }).toList();
  }

  Map<String, dynamic> cancelPharmacyOrder(String orderId, {bool cancelLinkedInvoice = true}) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx == -1) {
      return {'ok': false, 'error': 'لم يتم العثور على طلب الصيدلية'};
    }
    final order = _pharmacyOrdersList[idx];
    if (order['status'] == 'ملغاة') {
      return {'ok': false, 'error': 'الطلب ملغي مسبقاً'};
    }

    final restoredUnits = _restorePharmacyOrderStock(order);
    order['status'] = 'ملغاة';
    order['paymentStatus'] = 'ملغاة';
    order['cancelledAt'] = DateTime.now().toIso8601String();

    final linkedInv = order['linkedInvoiceId']?.toString();
    Map<String, dynamic>? invCancelInfo;
    if (cancelLinkedInvoice && linkedInv != null && linkedInv.isNotEmpty) {
      final invIdx = _invoicesList.indexWhere((inv) => inv['id'] == linkedInv);
      if (invIdx != -1) {
        final inv = _invoicesList[invIdx];
        final items = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);
        final remainingNonPharmacy = _itemsAfterPharmacyCancellation(order, inv);
        if (remainingNonPharmacy.length == items.length && items.isNotEmpty) {
          invCancelInfo = {'partialInvoiceAdjustment': true};
        } else if (remainingNonPharmacy.isNotEmpty) {
          // فاتورة متعددة الخدمات (عيادة/مختبر + صيدلية): نلغي بنود الصيدلية فقط ونحافظ على باقي الفاتورة
          final oldGrand = SafeCast.toDouble(inv['grandTotal']);
          final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);
          final oldCredit = SafeCast.toDouble(inv['creditBalance']);
          final deltas = _recalculateInvoiceTotals(inv, remainingNonPharmacy);
          final newGrand = deltas['grandTotal'] ?? oldGrand;
          final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
          final newCredit = SafeCast.toDouble(inv['creditBalance']);
          final refundDue = SafeCast.roundMoney((newCredit - oldCredit).clamp(0.0, double.infinity));
          _syncClientInvoiceAdjustment(
            clientName: (inv['clientName'] ?? '').toString(),
            phone: (inv['phone'] ?? '').toString(),
            totalDelta: newGrand - oldGrand,
            remainingDelta: newRemaining - oldRemaining,
          );
          inv['notes'] = '${inv['notes'] ?? ''}\n[إلغاء صرف الصيدلية $orderId]: تم خصم بنود الأدوية فقط مع بقاء خدمات العيادة/المختبر'.trim();
          invCancelInfo = {
            'ok': true,
            'partialInvoiceAdjustment': true,
            'removedGrossAmount': SafeCast.roundMoney((oldGrand - newGrand).clamp(0.0, double.infinity)),
            'clientName': inv['clientName'],
            'paidAmount': refundDue,
            'paymentMethod': inv['paymentMethod'] ?? 'كاش',
          };
        } else {
          invCancelInfo = cancelInvoice(linkedInv, syncLinkedOrder: false);
        }
      }
    }
    notifyListeners();
    return {
      'ok': true,
      'orderId': orderId,
      'linkedInvoiceId': linkedInv,
      'partialInvoiceAdjustment': invCancelInfo?['partialInvoiceAdjustment'] == true,
      'removedGrossAmount': invCancelInfo?['removedGrossAmount'] ?? 0.0,
      'clientName': order['clientName'] ?? invCancelInfo?['clientName'] ?? 'عميل الصيدلية',
      'paidAmount': invCancelInfo?['paidAmount'] ?? 0.0,
      'paymentMethod': invCancelInfo?['paymentMethod'] ?? 'كاش',
      'restoredUnits': restoredUnits,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // INVOICES & PAYMENT COLLECTION STATE (إدارة تحصيل الفواتير والخزينة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _invoicesList = [
    {
      'id': 'INV-2026-2608169',
      'date': '2026-08-16',
      'time': '04:43 PM',
      'clientName': 'فالح المطيري',
      'phone': '+966555194060',
      'region': 'حفر الباطن',
      'barcode': '2608169',
      'animalName': 'ناقة - الوضحى',
      'species': 'الإبل',
      'serviceType': 'تحاليل مختبر بيطري شاملة',
      'items': [
        {'name': 'فحص صورة الدم الشاملة (Hematology - CBC)', 'qty': 1, 'unitPrice': 150.0, 'total': 150.0},
        {'name': 'وظائف الكبد والكلى والعضلات والأملاح والبنكرياس (BioChemistry)', 'qty': 1, 'unitPrice': 220.0, 'total': 220.0},
        {'name': 'فحص طفيليات الدم المجهرية (Blood Parasites)', 'qty': 1, 'unitPrice': 80.0, 'total': 80.0},
      ],
      'subtotal': 450.0,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 67.5,
      'grandTotal': 517.5,
      'paidAmount': 517.5,
      'remainingAmount': 0.0,
      'paymentStatus': 'مدفوعة',
      'paymentMethod': 'مدى / شبكة',
      'notes': 'تقرير مختبر المبادئ البيطري العام #2608169 - استلام مختبر مباشر',
      'paymentHistory': [
        {
          'receiptNo': 'REC-2608169',
          'date': '2026-08-16 04:43 PM',
          'amount': 517.5,
          'method': 'مدى / شبكة',
          'cashier': 'استقبال مختبر المبادئ'
        }
      ],
    },
    {
      'id': 'INV-2026-26031413',
      'date': '2026-08-22',
      'time': '11:30 AM',
      'clientName': 'رطان أبو محمد',
      'phone': '+966503981144',
      'region': 'حفر الباطن',
      'barcode': '26031413',
      'animalName': 'فحل (ذكر)',
      'species': 'الأغنام والماعز',
      'serviceType': 'باقة فحوصات الفحول (مالطية + سائل منوي + تزريع)',
      'items': [
        {'name': 'فحص الحمى المالطية (Brucella Test)', 'qty': 1, 'unitPrice': 120.0, 'total': 120.0},
        {'name': 'فحص السائل المنوي والخصوبة (AndroScope CASA / Semen)', 'qty': 1, 'unitPrice': 260.0, 'total': 260.0},
        {'name': 'التزريع البكتيري والحساسية (Culture & Sensitivity)', 'qty': 1, 'unitPrice': 240.0, 'total': 240.0},
      ],
      'subtotal': 620.0,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 93.0,
      'grandTotal': 713.0,
      'paidAmount': 713.0,
      'remainingAmount': 0.0,
      'paymentStatus': 'مدفوعة',
      'paymentMethod': 'تحويل بنكي',
      'notes': 'تقرير فحوصات الفحل الشامل #26031413 - طلب أطباء',
      'paymentHistory': [
        {
          'receiptNo': 'REC-26031413',
          'date': '2026-08-22 11:30 AM',
          'amount': 713.0,
          'method': 'تحويل بنكي',
          'cashier': 'استقبال مختبر المبادئ'
        }
      ],
    },
    {
      'id': 'INV-2026-1001',
      'date': '2026-08-27',
      'time': '09:30 AM',
      'clientName': 'عبدالرحمن بن سعد الشمري',
      'phone': '0551234567',
      'region': 'حفر الباطن',
      'barcode': 'SMP-1001',
      'animalName': 'الفرس شاهينة',
      'species': 'خيل',
      'serviceType': 'عملية جراحية وفحوصات',
      'items': [
        {'name': 'كشف وطوارئ عيادة بيطرية', 'qty': 1, 'unitPrice': 150.0, 'total': 150.0},
        {'name': 'عملية خياطة وتنظيف جرح عميق', 'qty': 1, 'unitPrice': 800.0, 'total': 800.0},
        {'name': 'تحليل مسح دم شامل (CBC)', 'qty': 1, 'unitPrice': 120.0, 'total': 120.0},
        {'name': 'مضاد حيوي ومسكن آلام تزريق', 'qty': 2, 'unitPrice': 90.0, 'total': 180.0},
      ],
      'subtotal': 1250.0,
      'discount': 50.0,
      'taxRate': 0.15,
      'taxAmount': 180.0,
      'grandTotal': 1380.0,
      'paidAmount': 0.0,
      'remainingAmount': 1380.0,
      'paymentStatus': 'غير مدفوعة',
      'paymentMethod': 'غير محدد',
      'notes': 'تحويل من قسم الطوارئ - بانتظار تحصيل المبلغ من العميل',
      'paymentHistory': [],
    },
    {
      'id': 'INV-2026-1002',
      'date': '2026-08-27',
      'time': '10:15 AM',
      'clientName': 'فهد بن عبدالله العتيبي',
      'phone': '0509876543',
      'animalName': 'البعير شاهين',
      'species': 'إبل',
      'serviceType': 'تحاليل مخبرية وعلاج',
      'items': [
        {'name': 'فحص فصائل ووظائف الكبد للإبل', 'qty': 1, 'unitPrice': 350.0, 'total': 350.0},
        {'name': 'مجموعة فيتامينات ومقويات بالوريد', 'qty': 1, 'unitPrice': 250.0, 'total': 250.0},
      ],
      'subtotal': 600.0,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 90.0,
      'grandTotal': 690.0,
      'paidAmount': 300.0,
      'remainingAmount': 390.0,
      'paymentStatus': 'مدفوعة جزئياً',
      'paymentMethod': 'كاش',
      'notes': 'تم دفع 300 ريال كاش مسبقاً والمتبقي 390 ريال',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8801',
          'date': '2026-08-27 10:15 AM',
          'amount': 300.0,
          'method': 'كاش',
          'cashier': 'أحمد موظف الاستقبال'
        }
      ],
    },
    {
      'id': 'INV-2026-1003',
      'date': '2026-08-27',
      'time': '08:45 AM',
      'clientName': 'خالد محمد المطيري',
      'phone': '0543218765',
      'animalName': 'القطة لولو',
      'species': 'قطط',
      'serviceType': 'صرف مستلزمات وصيدلية',
      'items': [
        {'name': 'قطرة عيون ومطهر أذن للقطط', 'qty': 1, 'unitPrice': 65.0, 'total': 65.0},
        {'name': 'أقراص طاردة للديدان (4 حبات)', 'qty': 1, 'unitPrice': 45.0, 'total': 45.0},
        {'name': 'شامبو طبقي مضاد للفطريات', 'qty': 1, 'unitPrice': 90.0, 'total': 90.0},
      ],
      'subtotal': 200.0,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 30.0,
      'grandTotal': 230.0,
      'paidAmount': 230.0,
      'remainingAmount': 0.0,
      'paymentStatus': 'مدفوعة',
      'paymentMethod': 'مدى / شبكة',
      'notes': 'شراء مباشر من الصيدلية - تم السداد بالكامل عبر نقطة البيع',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8802',
          'date': '2026-08-27 08:45 AM',
          'amount': 230.0,
          'method': 'مدى / شبكة',
          'cashier': 'أحمد موظف الاستقبال'
        }
      ],
    },
    {
      'id': 'INV-2026-1004',
      'date': '2026-08-26',
      'time': '04:20 PM',
      'clientName': 'سعود بن سلطان الدوسري',
      'phone': '0567788990',
      'animalName': 'مجموعة أغنام (20 رأس)',
      'species': 'خراف',
      'serviceType': 'تطعيمات وفحوصات حقلية',
      'items': [
        {'name': 'جرعات تطعيم معوي وتنفسي (20 رأس)', 'qty': 20, 'unitPrice': 25.0, 'total': 500.0},
        {'name': 'زيارة حقلية وكشف موقعي', 'qty': 1, 'unitPrice': 300.0, 'total': 300.0},
      ],
      'subtotal': 800.0,
      'discount': 100.0,
      'taxRate': 0.15,
      'taxAmount': 105.0,
      'grandTotal': 805.0,
      'paidAmount': 805.0,
      'remainingAmount': 0.0,
      'paymentStatus': 'مدفوعة',
      'paymentMethod': 'تحويل بنكي',
      'notes': 'تم التحويل على حساب البنك الراجحي باسم المنشأة',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8790',
          'date': '2026-08-26 04:30 PM',
          'amount': 805.0,
          'method': 'تحويل بنكي',
          'cashier': 'سارة محاسب الخزينة'
        }
      ],
    },
    {
      'id': 'INV-2026-1005',
      'date': '2026-08-26',
      'time': '11:10 AM',
      'clientName': 'شركة المراعي الخضراء للمواشي',
      'phone': '0114567890',
      'animalName': 'قطيع إبل ومواشي',
      'species': 'إبل',
      'serviceType': 'عقد خدمات بيطرية دورية',
      'items': [
        {'name': 'مسح مخبري شامل لطفيليات الدم', 'qty': 5, 'unitPrice': 200.0, 'total': 1000.0},
        {'name': 'أدوية ومضادات حيوية بالجملة', 'qty': 10, 'unitPrice': 180.0, 'total': 1800.0},
      ],
      'subtotal': 2800.0,
      'discount': 200.0,
      'taxRate': 0.15,
      'taxAmount': 390.0,
      'grandTotal': 2990.0,
      'paidAmount': 1000.0,
      'remainingAmount': 1990.0,
      'paymentStatus': 'مدفوعة جزئياً',
      'paymentMethod': 'آجل',
      'notes': 'عميل آجل - دفعة أولى 1000 ريال والباقي يستحق خلال 30 يوم',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8785',
          'date': '2026-08-26 11:15 AM',
          'amount': 1000.0,
          'method': 'تحويل بنكي',
          'cashier': 'سارة محاسب الخزينة'
        }
      ],
    },
    {
      'id': 'INV-2026-840',
      'date': '2026-07-10',
      'time': '01:00 PM',
      'branch': 'فرع الرياض الرئيسي',
      'clientName': 'الشيخ منصور بن فهد آل سعود',
      'phone': '0501234567',
      'animalName': 'الفرس الكحيلة',
      'species': 'خيل',
      'serviceType': 'علاج وتطعيم الخيل + صيدلية',
      'items': [
        {'name': 'علاج وتحصين خيل أصيلة', 'qty': 1, 'unitPrice': 12608.70, 'total': 12608.70},
      ],
      'subtotal': 12608.70,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 1891.30,
      'grandTotal': 14500.0,
      'paidAmount': 2000.0,
      'remainingAmount': 12500.0,
      'paymentStatus': 'مدفوعة جزئياً',
      'paymentMethod': 'آجل',
      'notes': 'رصيد افتتاحي مفتوح للعميل',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8401',
          'date': '2026-07-10 01:15 PM',
          'amount': 2000.0,
          'method': 'تحويل بنكي',
          'cashier': 'أحمد موظف الاستقبال'
        }
      ],
    },
    {
      'id': 'INV-2026-880',
      'date': '2026-08-20',
      'time': '03:15 PM',
      'branch': 'فرع جدة',
      'clientName': 'م. طارق بن زياد الدوسري',
      'phone': '0543210987',
      'animalName': 'قطيع المزرعة (أغنام)',
      'species': 'خراف',
      'serviceType': 'فحوصات وتحصين قطيع أغنام',
      'items': [
        {'name': 'برنامج وقاية قطيع 40 رأس', 'qty': 40, 'unitPrice': 138.04, 'total': 5521.74},
      ],
      'subtotal': 5521.74,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 828.26,
      'grandTotal': 6350.0,
      'paidAmount': 2000.0,
      'remainingAmount': 4350.0,
      'paymentStatus': 'مدفوعة جزئياً',
      'paymentMethod': 'آجل',
      'notes': 'دفعة أولى مع جدولة الباقي',
      'paymentHistory': [
        {
          'receiptNo': 'REC-8800',
          'date': '2026-08-20 03:20 PM',
          'amount': 2000.0,
          'method': 'بطاقة مدى / شبكة',
          'cashier': 'أحمد موظف الاستقبال'
        }
      ],
    },
    {
      'id': 'INV-2026-720',
      'date': '2026-06-15',
      'time': '10:00 AM',
      'branch': 'فرع الدمام',
      'clientName': 'سلطان بن حمد العتيبي',
      'phone': '0532109876',
      'animalName': 'الجمل ظبيان',
      'species': 'إبل',
      'serviceType': 'فحص ومتابعة إبل السباقات',
      'items': [
        {'name': 'علاج ومتابعة إبل', 'qty': 1, 'unitPrice': 11217.39, 'total': 11217.39},
      ],
      'subtotal': 11217.39,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': 1682.61,
      'grandTotal': 12900.0,
      'paidAmount': 4000.0,
      'remainingAmount': 8900.0,
      'paymentStatus': 'مدفوعة جزئياً',
      'paymentMethod': 'آجل',
      'notes': 'متأخرة +60 يوم',
      'paymentHistory': [
        {
          'receiptNo': 'REC-7201',
          'date': '2026-06-15 10:15 AM',
          'amount': 4000.0,
          'method': 'تحويل بنكي',
          'cashier': 'سارة محاسب الخزينة'
        }
      ],
    },
  ];

  List<Map<String, dynamic>> get invoicesList => List.unmodifiable(_invoicesList);

  // Financial Metrics & KPI Getters
  double get totalCollectedToday {
    double total = 0.0;
    final todayStr = SafeCast.formatDate(DateTime.now());
    for (final inv in _invoicesList) {
      if (inv['paymentStatus'] == 'ملغاة') continue;
      if (inv['paymentHistory'] != null) {
        for (final pay in (inv['paymentHistory'] as List)) {
          final payDate = pay['date']?.toString() ?? '';
          if (payDate.startsWith(todayStr)) {
            total += SafeCast.toDouble(pay['amount']);
          }
        }
      }
    }
    return SafeCast.roundMoney(total);
  }

  double get totalUnpaidAmount {
    double total = 0.0;
    for (final inv in _invoicesList) {
      if (inv['paymentStatus'] != 'ملغاة') {
        total += SafeCast.toDouble(inv['remainingAmount']);
      }
    }
    return SafeCast.roundMoney(total);
  }

  int get unpaidInvoicesCount {
    return _invoicesList
        .where((inv) =>
            inv['paymentStatus'] == 'غير مدفوعة' ||
            inv['paymentStatus'] == 'آجل / سداد لاحق')
        .length;
  }

  int get partialInvoicesCount {
    return _invoicesList.where((inv) => inv['paymentStatus'] == 'مدفوعة جزئياً').length;
  }

  double get totalVatCollectedToday {
    final todayStr = SafeCast.formatDate(DateTime.now());
    double total = 0.0;
    for (final inv in _invoicesList) {
      if (inv['paymentStatus'] == 'ملغاة') continue;
      final invDate = (inv['date'] ?? '').toString().trim();
      final grand = SafeCast.toDouble(inv['grandTotal']);
      final tax = SafeCast.toDouble(inv['taxAmount']);
      if (grand <= 0 || tax <= 0) continue;

      final history = (inv['paymentHistory'] as List?)?.whereType<Map>().toList() ?? const [];
      if (history.isNotEmpty) {
        double paidToday = 0.0;
        for (final h in history) {
          final hDate = (h['date'] ?? '').toString().trim();
          if (hDate.startsWith(todayStr)) {
            paidToday += SafeCast.toDouble(h['amount']);
          }
        }
        if (paidToday > 0) {
          final ratio = (paidToday / grand).clamp(0.0, 1.0);
          total += SafeCast.roundMoney(tax * ratio);
        }
      } else if (invDate.startsWith(todayStr)) {
        final paid = SafeCast.toDouble(inv['paidAmount']);
        if (paid > 0) {
          final ratio = (paid / grand).clamp(0.0, 1.0);
          total += SafeCast.roundMoney(tax * ratio);
        }
      }
    }
    return SafeCast.roundMoney(total);
  }

  // Invoice Collection CRUD Actions
  void collectInvoicePayment(
    String invoiceId,
    double paymentAmount,
    String method, {
    String notes = '',
    String cashier = 'موظف التحصيل',
    String? depositAccount,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) return;
    final inv = _invoicesList[idx];
    if (inv['paymentStatus'] == 'ملغاة') {
      throw Exception('لا يمكن التحصيل على فاتورة ملغاة ($invoiceId)');
    }
    final cleanPayment = SafeCast.roundMoney(paymentAmount);
    if (cleanPayment <= 0 || !cleanPayment.isFinite) {
      throw Exception('مبلغ التحصيل يجب أن يكون أكبر من الصفر');
    }

    final currentPaid = SafeCast.toDouble(inv['paidAmount']);
    final grandTotal = SafeCast.toDouble(inv['grandTotal']);
    final remainingBefore = SafeCast.toDouble(inv['remainingAmount']);
    if (remainingBefore <= 0.005) {
      throw Exception('الفاتورة $invoiceId مسددة بالكامل ولا يوجد رصيد متبقٍ للتحصيل');
    }
    final appliedPayment = cleanPayment > remainingBefore
        ? remainingBefore
        : cleanPayment;
    final newPaid = SafeCast.roundMoney(currentPaid + appliedPayment);
    final newRemaining = SafeCast.roundMoney((grandTotal - newPaid).clamp(0.0, grandTotal));

    inv['paidAmount'] = newPaid;
    inv['remainingAmount'] = newRemaining;
    inv['paymentMethod'] = method;

    if (newRemaining <= 0) {
      inv['paymentStatus'] = 'مدفوعة';
    } else {
      inv['paymentStatus'] = 'مدفوعة جزئياً';
    }

    if (notes.trim().isNotEmpty) {
      inv['notes'] = '${inv['notes']}\n[تحديث التحصيل]: ${notes.trim()}';
    }

    final receiptNo = UniqueIdGenerator.next('REC');
    final now = DateTime.now();
    final nowStr =
        '${SafeCast.formatDate(now)} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    inv.putIfAbsent('paymentHistory', () => <Map<String, dynamic>>[]);
    (inv['paymentHistory'] as List).add({
      'receiptNo': receiptNo,
      'date': nowStr,
      'amount': appliedPayment,
      'method': method,
      'cashier': cashier,
      if (depositAccount != null) 'depositAccount': depositAccount,
    });

    // تحديث مديونية ونقاط ولاء العميل المرتبط
    final clientName = inv['clientName']?.toString() ?? '';
    final phone = inv['phone']?.toString() ?? '';
    final cIdx = _clientsList.indexWhere((c) =>
        (clientName.isNotEmpty && c['name']?.toString().trim() == clientName.trim()) ||
        (phone.trim().isNotEmpty && phone != '-' && c['phone']?.toString().trim() == phone.trim()));
    if (cIdx != -1) {
      final c = _clientsList[cIdx];
      c['debtBalance'] = SafeCast.roundMoney(
        (SafeCast.toDouble(c['debtBalance']) - appliedPayment).clamp(0.0, double.infinity),
      );
      final pts = (appliedPayment / _sarPerPoint).round();
      if (pts > 0) {
        c['loyaltyPoints'] = SafeCast.toInt(c['loyaltyPoints']) + pts;
        _loyaltyLedger.insert(0, {
          'clientId': c['id'],
          'date': SafeCast.formatDate(now),
          'type': 'اكتساب نقاط',
          'points': '+$pts',
          'reason': 'سداد فاتورة رقم $invoiceId',
        });
      }
    }

    _syncPharmacyInvoicePayment(invoiceId, inv);
    notifyListeners();
  }

  void _syncPharmacyInvoicePayment(String invoiceId, Map<String, dynamic> inv) {
    final linkedOrderId = inv['linkedOrderId']?.toString();
    for (final o in _pharmacyOrdersList) {
      if (o['linkedInvoiceId']?.toString() == invoiceId ||
          (linkedOrderId != null && linkedOrderId.isNotEmpty && o['id']?.toString() == linkedOrderId)) {
        o['paymentStatus'] = inv['paymentStatus'];
      }
    }

  }

  String createDirectInvoice({
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required String serviceType,
    required List<Map<String, dynamic>> items,
    double discount = 0.0,
    double taxRate = 0.15,
    String notes = '',
    String paymentMethod = 'كاش',
    double paidAmount = 0.0,
    String? linkedOrderId,
    String animalScope = 'single',
    int headCount = 1,
  }) {
    final safeHeadCount = headCount < 1 ? 1 : headCount;
    final resolvedAnimalName = formatAnimalScopeDisplay(
      animalScope: animalScope,
      headCount: safeHeadCount,
      baseName: animalName,
      species: species,
    );
    final scopeLabel = scopeBadgeLabel(animalScope, safeHeadCount);

    double subtotal = 0.0;
    for (var item in items) {
      subtotal += SafeCast.toDouble(item['total']);
    }
    subtotal = SafeCast.roundMoney(subtotal);
    final safeDiscount = SafeCast.roundMoney(discount.clamp(0.0, subtotal));
    final taxableAmount = SafeCast.roundMoney((subtotal - safeDiscount).clamp(0.0, double.infinity));
    final taxAmount = SafeCast.roundMoney(taxableAmount * taxRate);
    final grandTotal = SafeCast.roundMoney(taxableAmount + taxAmount);
    final actualPaid = SafeCast.roundMoney(paidAmount.clamp(0.0, grandTotal));
    final remaining = SafeCast.roundMoney((grandTotal - actualPaid).clamp(0.0, grandTotal));

    String status = 'غير مدفوعة';
    if (actualPaid >= grandTotal && grandTotal > 0) {
      status = 'مدفوعة';
    } else if (actualPaid > 0) {
      status = 'مدفوعة جزئياً';
    }

    final now = DateTime.now();
    String newId;
    do {
      newId = 'INV-${now.year}-${++_invoiceSeq}';
    } while (_invoicesList.any((i) => i['id'] == newId));
    final nowStr = SafeCast.formatDate(now);
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final paymentHistory = <Map<String, dynamic>>[];
    if (actualPaid > 0) {
      paymentHistory.add({
        'receiptNo': 'REC-${++_receiptSeq}',
        'date': '$nowStr $timeStr',
        'amount': actualPaid,
        'method': paymentMethod,
        'cashier': 'أحمد موظف الاستقبال',
      });
    }

    _invoicesList.insert(0, {
      'id': newId,
      'date': nowStr,
      'time': timeStr,
      'clientName': clientName,
      'phone': phone,
      'animalName': resolvedAnimalName,
      'animalScope': animalScope,
      'headCount': safeHeadCount,
      'scopeLabel': scopeLabel,
      'species': species,
      'serviceType': serviceType,
      'items': items,
      'subtotal': subtotal,
      'discount': safeDiscount,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'grandTotal': grandTotal,
      'paidAmount': actualPaid,
      'remainingAmount': remaining,
      'paymentStatus': status,
      'paymentMethod': actualPaid > 0 ? paymentMethod : 'غير محدد',
      'workflowStatus': (subtotal <= 0 && items.isEmpty) ? 'قيد الخدمة' : 'جاهزة للتحصيل',
      'completedActions': <String>[],
      'deferredPaymentAllowed': false,
      'paymentDueDate': null,
      'notes': notes,
      'paymentHistory': paymentHistory,
      if (linkedOrderId != null) 'linkedOrderId': linkedOrderId,
    });

    if (grandTotal > 0 || actualPaid > 0) {
      _syncClientStats(
        clientName: clientName,
        phone: phone,
        total: grandTotal,
        paid: actualPaid,
      );
    }

    notifyListeners();
    return newId;
  }

  /// سجل العمليات والولادة المنفذة أو المجدولة في العيادة البيطرية
  final List<Map<String, dynamic>> _clinicOperationsLog = [];
  List<Map<String, dynamic>> get clinicOperationsLog => List.unmodifiable(_clinicOperationsLog);

  void markInvoiceCompletedAction(
    String invoiceId,
    String actionLabel, {
    bool finalizeWorkflow = true,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) return;
    final inv = _invoicesList[idx];
    final list = List<String>.from(inv['completedActions'] as List? ?? const []);
    final clean = actionLabel.trim();
    if (clean.isNotEmpty && !list.contains(clean)) {
      list.add(clean);
    }
    inv['completedActions'] = list;
    if (finalizeWorkflow) {
      inv['workflowStatus'] = 'جاهزة للتحصيل';
    }
    notifyListeners();
  }

  void setInvoiceDeferredPayment(
    String invoiceId, {
    required bool deferred,
    String? dueDate,
    String? note,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) return;
    final inv = _invoicesList[idx];
    if (inv['paymentStatus'] == 'ملغاة') return;
    inv['deferredPaymentAllowed'] = deferred;
    if (dueDate != null && dueDate.trim().isNotEmpty) {
      inv['paymentDueDate'] = dueDate.trim();
    }
    if (deferred) {
      final paid = (inv['paidAmount'] as num?)?.toDouble() ?? 0.0;
      final total = (inv['grandTotal'] as num?)?.toDouble() ?? 0.0;
      if (paid <= 0 && total > 0) {
        inv['paymentStatus'] = 'آجل / سداد لاحق';
        inv['paymentMethod'] = 'آجل';
      } else if (paid > 0 && paid < total) {
        inv['paymentStatus'] = 'مدفوعة جزئياً';
      }
      if (note != null && note.trim().isNotEmpty) {
        final existingNotes = (inv['notes'] ?? '').toString().trim();
        inv['notes'] = existingNotes.isEmpty ? note.trim() : '$existingNotes\n• ${note.trim()}';
      }
    } else if (inv['paymentStatus'] == 'آجل / سداد لاحق') {
      inv['paymentStatus'] = 'غير مدفوعة';
      inv.remove('paymentDueDate');
    }
    _syncPharmacyInvoicePayment(invoiceId, inv);
    notifyListeners();
  }

  /// تسجيل عملية جراحية أو ولادة في قسم العمليات للعيادة البيطرية وربطها بنفس الفاتورة مع دعم السداد في أيام أخرى
  String recordClinicOperation({
    String? existingInvoiceId,
    dynamic visitId,
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required String operationName,
    required String status, // 'جارية / متابعة' | 'تمت العملية'
    required int headCount,
    required double unitPrice,
    required double totalPrice,
    String animalScope = 'single',
    bool deferPaymentToOtherDays = false,
    String? paymentDueDate,
    String? doctorName,
    String? notes,
  }) {
    final safeHeads = headCount < 1 ? 1 : headCount;
    final resolvedScope = safeHeads > 1 && animalScope == 'single' ? 'herd' : animalScope;
    final itemName = 'عملية / ولادة: $operationName${safeHeads > 1 ? " ($safeHeads رأس)" : ""}';

    String targetInvoiceId = existingInvoiceId?.trim() ?? '';
    if (targetInvoiceId.isEmpty || findInvoiceById(targetInvoiceId) == null) {
      targetInvoiceId = createDirectInvoice(
        clientName: clientName,
        phone: phone,
        animalName: animalName,
        species: species,
        serviceType: 'العيادة البيطرية — قسم العمليات والولادة',
        items: [
          {
            'name': itemName,
            'category': 'العمليات والولادة',
            'qty': safeHeads,
            'unitPrice': double.parse((totalPrice / safeHeads).toStringAsFixed(2)),
            'total': totalPrice,
          },
        ],
        notes: notes ?? 'عملية بيطرية ($operationName)',
        animalScope: resolvedScope,
        headCount: safeHeads,
      );
    } else {
      appendInvoiceItems(
        targetInvoiceId,
        [
          {
            'name': itemName,
            'category': 'العمليات والولادة',
            'qty': safeHeads,
            'unitPrice': double.parse((totalPrice / safeHeads).toStringAsFixed(2)),
            'total': totalPrice,
          },
        ],
        note: notes ?? 'إضافة $itemName على نفس الفاتورة',
      );
    }

    if (status == 'تمت العملية') {
      markInvoiceCompletedAction(
        targetInvoiceId,
        'تمت عملية: $operationName${safeHeads > 1 ? " ($safeHeads رأس)" : ""}',
      );
    } else {
      markInvoiceCompletedAction(
        targetInvoiceId,
        'عملية قيد المتابعة: $operationName',
      );
    }

    if (deferPaymentToOtherDays) {
      setInvoiceDeferredPayment(
        targetInvoiceId,
        deferred: true,
        dueDate: paymentDueDate,
        note: 'سداد العملية في أيام أخرى${paymentDueDate != null && paymentDueDate.isNotEmpty ? " (استحقاق: $paymentDueDate)" : ""}',
      );
    }

    if (visitId != null) {
      recordVisitClinicalUpdate(
        visitId: visitId,
        linkedInvoiceId: targetInvoiceId,
        operationsCount: 1,
        latestDiagnosis: operationName,
      );
    }

    final opId = 'OP-${1000 + _clinicOperationsLog.length + 1}';
    _clinicOperationsLog.insert(0, {
      'id': opId,
      'invoiceId': targetInvoiceId,
      'visitId': visitId,
      'clientName': clientName,
      'phone': phone,
      'animalName': animalName,
      'species': species,
      'operationName': operationName,
      'status': status,
      'headCount': safeHeads,
      'animalScope': resolvedScope,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'deferPaymentToOtherDays': deferPaymentToOtherDays,
      'paymentDueDate': paymentDueDate,
      'doctorName': doctorName ?? 'طبيب العيادة البيطرية',
      'date': DateTime.now().toIso8601String().split('T').first,
      'notes': notes ?? '',
    });

    notifyListeners();
    return targetInvoiceId;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // UNIFIED RECEPTION RESERVATIONS & CLINIC VISITS REGISTRY
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _reservationsVisitsList = [
    {
      'id': 1,
      'customerName': 'محمد خالد ابن سلمان',
      'phone': '0518276354',
      'status': 'معلق',
      'services': ['خدمة العيادة'],
      'service': 'عيادة',
      'animal': 'لوسي',
      'animalName': 'لوسي',
      'species': 'قطط',
      'animalCount': 1,
      'selectionMode': 'single',
      'date': '2026-08-27',
    },
    {
      'id': 2,
      'customerName': 'م. طارق بن زياد الدوسري',
      'phone': '0543210987',
      'status': 'تم الحضور',
      'services': ['خدمة المختبر', 'خدمة العيادة'],
      'service': 'مختبر',
      'animal': 'قطيع المزرعة (أغنام) (قطيع من 40 رأس)',
      'animalName': 'قطيع المزرعة (أغنام) (قطيع من 40 رأس)',
      'species': 'خراف',
      'animalCount': 40,
      'selectionMode': 'herd',
      'date': '2026-08-27',
    },
    {
      'id': 3,
      'customerName': 'خالد محمد المطيري',
      'phone': '0543218765',
      'status': 'تم الحضور',
      'services': ['خدمة الصيدلية'],
      'service': 'صيدلية',
      'animal': 'القطة لولو',
      'animalName': 'القطة لولو',
      'species': 'قطط',
      'animalCount': 1,
      'selectionMode': 'single',
      'linkedInvoiceId': 'INV-2026-1003',
      'date': '2026-08-27',
    },
    {
      'id': 4,
      'customerName': 'محمد خالد ابن سلمان',
      'phone': '0518276354',
      'status': 'معلق',
      'services': ['خدمة العيادة', 'خدمة المختبر'],
      'service': 'عيادة ومختبر',
      'animal': 'جميع حيوانات العميل (عدد 17 رأس)',
      'animalName': 'جميع حيوانات العميل (عدد 17 رأس)',
      'species': 'متعدد الفصائل',
      'animalCount': 17,
      'selectionMode': 'all',
      'date': '2026-08-27',
    },
  ];

  List<Map<String, dynamic>> get reservationsVisitsList => List.unmodifiable(_reservationsVisitsList);

  Map<String, dynamic>? findInvoiceById(String invoiceId) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) return null;
    return _invoicesList[idx];
  }

  Map<String, dynamic>? findReservationByInvoiceId(String invoiceId) {
    final idx = _reservationsVisitsList.indexWhere((r) => r['linkedInvoiceId'] == invoiceId);
    if (idx == -1) return null;
    return _reservationsVisitsList[idx];
  }

  void addReservationVisit(Map<String, dynamic> reservation) {
    final row = Map<String, dynamic>.from(reservation);
    row['date'] ??= SafeCast.formatDate(DateTime.now());
    row['service'] ??= 'عيادة';
    _reservationsVisitsList.insert(0, row);
    notifyListeners();
  }

  void cancelReservation(dynamic reservationId, {String reason = ''}) {
    final idx = _reservationsVisitsList.indexWhere((r) => r['id'] == reservationId);
    if (idx == -1) return;
    _reservationsVisitsList[idx]['status'] = 'ملغي';
    if (reason.trim().isNotEmpty) {
      _reservationsVisitsList[idx]['cancelReason'] = reason.trim();
    }
    notifyListeners();
  }

  void updateReservationCheckIn({
    required dynamic reservationId,
    required List<String> services,
    required String linkedInvoiceId,
  }) {
    final idx = _reservationsVisitsList.indexWhere((r) => r['id'] == reservationId);
    if (idx != -1) {
      final wasAlreadyCheckedIn = _reservationsVisitsList[idx]['status'] == 'تم الحضور';
      _reservationsVisitsList[idx]['status'] = 'تم الحضور';
      _reservationsVisitsList[idx]['services'] = services;
      _reservationsVisitsList[idx]['service'] = services.isNotEmpty ? services.first.replaceAll('خدمة ', '') : 'عيادة';
      _reservationsVisitsList[idx]['linkedInvoiceId'] = linkedInvoiceId;
      if (!wasAlreadyCheckedIn) {
        final cName = (_reservationsVisitsList[idx]['customerName'] ?? _reservationsVisitsList[idx]['client'] ?? _reservationsVisitsList[idx]['clientName'] ?? '').toString().trim();
        final cPhone = (_reservationsVisitsList[idx]['phone'] ?? '').toString().trim();
        final cIdx = _clientsList.indexWhere((c) =>
            (cName.isNotEmpty && c['name']?.toString().trim() == cName) ||
            (cPhone.isNotEmpty && c['phone']?.toString().trim() == cPhone));
        if (cIdx != -1) {
          final nextVisits = SafeCast.toInt(_clientsList[cIdx]['visitsCount']) + 1;
          _clientsList[cIdx]['visitsCount'] = nextVisits;
          _clientsList[cIdx]['totalVisits'] = SafeCast.toInt(_clientsList[cIdx]['totalVisits']) + 1;
        }
      }
      notifyListeners();
    }
  }

  /// تعديل رصيد مديونية وإنفاق العميل بدقة عند تغيير بنود الفاتورة باستخدام فرق المتبقي الفعلي
  void _syncClientInvoiceAdjustment({
    required String clientName,
    required String phone,
    required double totalDelta,
    required double remainingDelta,
  }) {
    if (totalDelta.abs() <= 0.01 && remainingDelta.abs() <= 0.01) return;
    final cleanName = clientName.trim();
    final cleanPhone = phone.trim();
    final idx = _clientsList.indexWhere((c) =>
        (cleanName.isNotEmpty && c['name']?.toString().trim() == cleanName) ||
        (cleanPhone.isNotEmpty && cleanPhone != '-' && c['phone']?.toString().trim() == cleanPhone));
    if (idx == -1) return;
    final c = _clientsList[idx];
    c['totalSpent'] = SafeCast.roundMoney((SafeCast.toDouble(c['totalSpent']) + totalDelta).clamp(0.0, double.infinity));
    c['debtBalance'] = SafeCast.roundMoney((SafeCast.toDouble(c['debtBalance']) + remainingDelta).clamp(0.0, double.infinity));
  }

  Map<String, dynamic> getVisitClinicalRecord(dynamic visitId, {String? linkedInvoiceId}) {
    final idx = _reservationsVisitsList.indexWhere(
      (r) => (visitId != null && r['id'] == visitId) || (linkedInvoiceId != null && linkedInvoiceId.isNotEmpty && r['linkedInvoiceId'] == linkedInvoiceId),
    );
    if (idx == -1) return <String, dynamic>{};
    final raw = _reservationsVisitsList[idx]['clinicalRecord'];
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }

  void recordVisitClinicalUpdate({
    required dynamic visitId,
    String? linkedInvoiceId,
    int? vitalsCount,
    int? diagnosesCount,
    int? operationsCount,
    int? labTestsCount,
    int? pharmacyCount,
    String? latestDiagnosis,
    Map<String, dynamic>? clinicalRecord,
  }) {
    final idx = _reservationsVisitsList.indexWhere(
      (r) => (visitId != null && r['id'] == visitId) || (linkedInvoiceId != null && r['linkedInvoiceId'] == linkedInvoiceId),
    );
    if (idx == -1) return;
    final row = _reservationsVisitsList[idx];
    if (linkedInvoiceId != null && linkedInvoiceId.isNotEmpty) {
      row['linkedInvoiceId'] = linkedInvoiceId;
    }
    if (vitalsCount != null) row['vitalsCount'] = vitalsCount;
    if (diagnosesCount != null) row['diagnosesCount'] = diagnosesCount;
    if (operationsCount != null) row['operationsCount'] = operationsCount;
    if (labTestsCount != null) row['labTestsCount'] = labTestsCount;
    if (pharmacyCount != null) row['pharmacyCount'] = pharmacyCount;
    if (latestDiagnosis != null && latestDiagnosis.trim().isNotEmpty) {
      row['latestDiagnosis'] = latestDiagnosis.trim();
    }
    if (clinicalRecord != null) {
      final merged = Map<String, dynamic>.from(
        row['clinicalRecord'] is Map ? row['clinicalRecord'] as Map : const <String, dynamic>{},
      );
      merged.addAll(clinicalRecord);
      row['clinicalRecord'] = merged;
    }
    row['clinicCompleted'] = true;
    final resolvedInvId = row['linkedInvoiceId']?.toString();
    if (resolvedInvId != null && resolvedInvId.isNotEmpty) {
      markInvoiceCompletedAction(resolvedInvId, 'تم الكشف الطبي بالعيادة', finalizeWorkflow: false);
    }
    notifyListeners();
  }

  Map<String, dynamic> removeInvoiceItemByMatchWithDelta(
    String invoiceId, {
    String? itemName,
    String? labOrderId,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) return {'removed': false, 'netDelta': 0.0, 'vatDelta': 0.0};
    final inv = _invoicesList[idx];
    if (inv['paymentStatus'] == 'ملغاة') {
      return {'removed': false, 'netDelta': 0.0, 'vatDelta': 0.0};
    }
    final oldGrand = SafeCast.toDouble(inv['grandTotal']);
    final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);
    final items = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);
    final remIdx = items.indexWhere((it) {
      if (labOrderId != null && labOrderId.isNotEmpty && it['labOrderId']?.toString() == labOrderId) {
        return true;
      }
      if (itemName != null && itemName.isNotEmpty && (it['name'] ?? '').toString().contains(itemName)) {
        return true;
      }
      return false;
    });
    if (remIdx == -1) return {'removed': false, 'netDelta': 0.0, 'vatDelta': 0.0};
    final removedItem = items.removeAt(remIdx);
    final deltas = _recalculateInvoiceTotals(inv, items);
    final newGrand = deltas['grandTotal'] ?? oldGrand;
    final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
    _syncClientInvoiceAdjustment(
      clientName: (inv['clientName'] ?? '').toString(),
      phone: (inv['phone'] ?? '').toString(),
      totalDelta: newGrand - oldGrand,
      remainingDelta: newRemaining - oldRemaining,
    );
    notifyListeners();
    return {
      'removed': true,
      'removedName': (removedItem['name'] ?? '').toString(),
      'netDelta': deltas['netDelta'] ?? 0.0,
      'vatDelta': deltas['vatDelta'] ?? 0.0,
    };
  }

  bool removeInvoiceItemByMatch(String invoiceId, {String? itemName, String? labOrderId}) {
    return removeInvoiceItemByMatchWithDelta(
          invoiceId,
          itemName: itemName,
          labOrderId: labOrderId,
        )['removed'] ==
        true;
  }

  Map<String, double> _recalculateInvoiceTotals(
    Map<String, dynamic> inv,
    List<Map<String, dynamic>> items,
  ) {
    final prevSubtotal = SafeCast.toDouble(inv['subtotal']);
    final prevVat = SafeCast.toDouble(inv['taxAmount']);
    final rawDiscount = SafeCast.toDouble(inv['discount']);
    final taxRate = inv['taxRate'] != null ? SafeCast.toDouble(inv['taxRate']) : 0.15;

    final newSubtotal = SafeCast.roundMoney(
      items.fold<double>(0.0, (s, it) => s + SafeCast.toDouble(it['total'])),
    );
    final effectiveDiscount = SafeCast.roundMoney(rawDiscount.clamp(0.0, newSubtotal));
    final oldTaxable = (prevSubtotal - rawDiscount).clamp(0.0, double.infinity);
    final newTaxable = (newSubtotal - effectiveDiscount).clamp(0.0, double.infinity);
    final newVat = SafeCast.roundMoney(newTaxable * taxRate);
    final newGrandTotal = SafeCast.roundMoney(newTaxable + newVat);
    final paidAmount = SafeCast.toDouble(inv['paidAmount']);
    final remaining = SafeCast.roundMoney((newGrandTotal - paidAmount).clamp(0.0, double.infinity));
    final creditBalance = paidAmount > newGrandTotal
        ? SafeCast.roundMoney(paidAmount - newGrandTotal)
        : 0.0;

    inv['items'] = items;
    inv['subtotal'] = newSubtotal;
    inv['discount'] = effectiveDiscount;
    inv['taxAmount'] = newVat;
    inv['grandTotal'] = newGrandTotal;
    inv['remainingAmount'] = remaining;
    inv['creditBalance'] = creditBalance;
    if (newSubtotal > 0) {
      inv['workflowStatus'] = 'جاهزة للتحصيل';
    }
    if (inv['paymentStatus'] != 'ملغاة') {
      if (paidAmount >= newGrandTotal && (newGrandTotal > 0 || paidAmount > 0)) {
        inv['paymentStatus'] = 'مدفوعة';
      } else if (paidAmount > 0) {
        inv['paymentStatus'] = 'مدفوعة جزئياً';
      } else {
        inv['paymentStatus'] =
            inv['deferredPaymentAllowed'] == true ? 'آجل / سداد لاحق' : 'غير مدفوعة';
      }
    }

    return {
      'netDelta': SafeCast.roundMoney(newTaxable - oldTaxable),
      'vatDelta': SafeCast.roundMoney(newVat - prevVat),
      'newVat': newVat,
      'grandTotal': newGrandTotal,
    };
  }

  Map<String, double> appendInvoiceItems(
    String invoiceId,
    List<Map<String, dynamic>> newItems, {
    String? note,
    String? linkedOrderId,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1 || newItems.isEmpty || _invoicesList[idx]['paymentStatus'] == 'ملغاة') {
      return {'addedSubtotal': 0.0, 'addedVat': 0.0};
    }

    final inv = _invoicesList[idx];
    final oldGrandTotal = SafeCast.toDouble(inv['grandTotal']);
    final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);
    final items = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);
    double addedSubtotal = 0.0;
    for (final it in newItems) {
      addedSubtotal += SafeCast.toDouble(it['total']);
      items.add(Map<String, dynamic>.from(it));
    }

    final deltas = _recalculateInvoiceTotals(inv, items);
    final newGrandTotal = deltas['grandTotal'] ?? oldGrandTotal;
    final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
    _syncClientInvoiceAdjustment(
      clientName: (inv['clientName'] ?? '').toString(),
      phone: (inv['phone'] ?? '').toString(),
      totalDelta: newGrandTotal - oldGrandTotal,
      remainingDelta: newRemaining - oldRemaining,
    );
    if (note != null && note.trim().isNotEmpty) {
      final existingNotes = (inv['notes'] ?? '').toString().trim();
      inv['notes'] = existingNotes.isEmpty ? note.trim() : '$existingNotes\n• ${note.trim()}';
    }
    if (linkedOrderId != null && linkedOrderId.isNotEmpty) {
      inv['linkedOrderId'] = linkedOrderId;
    }

    notifyListeners();
    return {
      'addedSubtotal': SafeCast.roundMoney((deltas['netDelta'] ?? addedSubtotal).clamp(0.0, double.infinity)),
      'addedVat': SafeCast.roundMoney((deltas['vatDelta'] ?? 0.0).clamp(0.0, double.infinity)),
    };
  }

  /// تعديل سعر بند التحليل في الفاتورة المركزية عند تعديل الطبيب لسعر التحاليل للحيوان أو القطيع
  void updateInvoiceLabCharge(
    String invoiceId,
    double newLabTotal, {
    String? description,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1 || newLabTotal < 0 || _invoicesList[idx]['paymentStatus'] == 'ملغاة') return;
    final inv = _invoicesList[idx];
    final oldGrandTotal = SafeCast.toDouble(inv['grandTotal']);
    final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);
    final items = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);

    int labIdx = items.indexWhere((it) {
      if (it['isLabItem'] == true || it['labOrderId'] != null) return true;
      final n = (it['name'] ?? '').toString();
      return n.contains('تحليل') || n.contains('تحاليل') || n.contains('مختبر') || n.contains('فحص');
    });
    if (labIdx == -1 && items.length == 1) {
      labIdx = 0;
    }

    if (labIdx != -1) {
      final existing = Map<String, dynamic>.from(items[labIdx]);
      final qty = SafeCast.toInt(existing['qty'], 1).clamp(1, 100000);
      existing['total'] = newLabTotal;
      existing['unitPrice'] = SafeCast.roundMoney(newLabTotal / qty);
      if (description != null && description.isNotEmpty) {
        existing['name'] = description;
      }
      items[labIdx] = existing;
    } else {
      final qty = SafeCast.toInt(inv['headCount'], 1).clamp(1, 100000);
      items.add({
        'name': description ?? 'تحاليل مختبر بيطري (معدل من الطبيب)',
        'category': 'المختبر البيطري',
        'isLabItem': true,
        'qty': qty,
        'unitPrice': SafeCast.roundMoney(newLabTotal / qty),
        'total': newLabTotal,
      });
    }

    final deltas = _recalculateInvoiceTotals(inv, items);
    final newGrandTotal = deltas['grandTotal'] ?? oldGrandTotal;
    final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
    _syncClientInvoiceAdjustment(
      clientName: (inv['clientName'] ?? '').toString(),
      phone: (inv['phone'] ?? '').toString(),
      totalDelta: newGrandTotal - oldGrandTotal,
      remainingDelta: newRemaining - oldRemaining,
    );
    notifyListeners();
  }

  /// مزامنة جميع تحاليل المختبر (بأسعارها وأعداد رؤوسها مثل 80 رأساً) وإدماجها في الفاتورة المركزية بالاستقبال
  Map<String, dynamic> syncLabOrdersIntoInvoice(
    String invoiceId,
    List<LabSampleOrder> invoiceLabOrders, {
    bool preview = false,
  }) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1 || invoiceLabOrders.isEmpty || _invoicesList[idx]['paymentStatus'] == 'ملغاة') {
      return {'changed': false, 'netDelta': 0.0, 'vatDelta': 0.0};
    }

    final inv = preview ? Map<String, dynamic>.of(_invoicesList[idx]) : _invoicesList[idx];
    final oldGrandTotal = SafeCast.toDouble(inv['grandTotal']);
    final oldRemaining = SafeCast.toDouble(inv['remainingAmount']);

    final existingItems = List<Map<String, dynamic>>.from(inv['items'] as List? ?? const []);
    final nonLabItems = existingItems.where((it) {
      if (it['isLabItem'] == true || it['labOrderId'] != null || it['isBookingLabPlaceholder'] == true) {
        return false;
      }
      final n = (it['name'] ?? '').toString();
      final cat = (it['category'] ?? '').toString();
      final isExplicitBookingLabPlaceholder =
          cat == 'المختبر البيطري' ||
          n.startsWith('خدمات المختبر') ||
          n.startsWith('تحاليل الحجز') ||
          n.startsWith('تحليل مختبر:') ||
          invoiceLabOrders.any((o) => o.barcode.trim().isNotEmpty && n.contains('[${o.barcode}]'));
      return !isExplicitBookingLabPlaceholder;
    }).toList();

    // استبعاد العينات المرفوضة حتى لا يتم تحصيل رسوم عينة مرفوضة على العميل
    final billableLabOrders = invoiceLabOrders.where((o) =>
        o.invoiceId == invoiceId && o.status != SampleStatus.rejected && !o.isIntakePlaceholder).toList();

    final labItems = billableLabOrders.map((o) {
      final heads = (o.patientInfo?.headCount ?? 1).clamp(1, 100000);
      final perHead = SafeCast.roundMoney(o.testPrice / heads);
      return {
        'name': 'تحليل: ${o.testCategory} ($heads رأس) [${o.barcode}]',
        'category': 'المختبر البيطري',
        'qty': heads,
        'unitPrice': perHead,
        'total': o.testPrice,
        'labOrderId': o.id,
        'barcode': o.barcode,
        'isLabItem': true,
      };
    }).toList();

    final mergedItems = [...nonLabItems, ...labItems];
    final maxOrderHeads = billableLabOrders.fold<int>(
      1,
      (m, o) => (o.patientInfo?.headCount ?? 1) > m ? (o.patientInfo?.headCount ?? 1) : m,
    );
    final existingHeads = SafeCast.toInt(inv['headCount'], 1);
    if (maxOrderHeads > existingHeads) {
      inv['headCount'] = maxOrderHeads;
      final scope = (inv['animalScope'] ?? 'herd').toString();
      inv['animalScope'] = scope == 'single' ? 'herd' : scope;
      inv['scopeLabel'] = scopeBadgeLabel(inv['animalScope'].toString(), maxOrderHeads);
    }

    final deltas = _recalculateInvoiceTotals(inv, mergedItems);
    final approvedLabCats = billableLabOrders
        .where((o) => o.status == SampleStatus.approved)
        .map((o) => 'تم اعتماد تحليل: ${o.testCategory}')
        .toSet();
    if (approvedLabCats.isNotEmpty) {
      final completedList = List<String>.from(inv['completedActions'] as List? ?? const []);
      for (final label in approvedLabCats) {
        if (!completedList.contains(label)) completedList.add(label);
      }
      inv['completedActions'] = completedList;
    }

    final newGrandTotal = deltas['grandTotal'] ?? oldGrandTotal;
    final newRemaining = SafeCast.toDouble(inv['remainingAmount']);
    if (!preview) {
      _syncClientInvoiceAdjustment(
        clientName: (inv['clientName'] ?? '').toString(),
        phone: (inv['phone'] ?? '').toString(),
        totalDelta: newGrandTotal - oldGrandTotal,
        remainingDelta: newRemaining - oldRemaining,
      );
      _syncPharmacyInvoicePayment(invoiceId, inv);
      notifyListeners();
    }
    return {
      'changed': true,
      'netDelta': deltas['netDelta'] ?? 0.0,
      'vatDelta': deltas['vatDelta'] ?? 0.0,
      'grandTotal': newGrandTotal,
    };
  }

  Map<String, dynamic> cancelInvoice(String invoiceId, {bool syncLinkedOrder = true}) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx == -1) {
      return {'ok': false, 'error': 'لم يتم العثور على الفاتورة'};
    }
    final inv = _invoicesList[idx];
    if (inv['paymentStatus'] == 'ملغاة') {
      return {'ok': false, 'error': 'الفاتورة ملغاة مسبقاً'};
    }

    final paidAmount = (inv['paidAmount'] as num?)?.toDouble() ?? 0.0;
    final grandTotal = (inv['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final remBefore = (inv['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    final paymentMethod = (inv['paymentMethod'] ?? 'كاش').toString();
    final clientName = (inv['clientName'] ?? 'عميل').toString();
    final phone = (inv['phone'] ?? '').toString();
    final linkedOrderId = inv['linkedOrderId']?.toString();

    inv['paymentStatus'] = 'ملغاة';
    inv['remainingAmount'] = 0.0;
    inv['notes'] = '${inv['notes'] ?? ''}\n[إلغاء الفاتورة]: تم إلغاء الفاتورة وعكس القيود بتاريخ ${DateTime.now().toIso8601String().split('T').first}'.trim();

    // عكس أثر الفاتورة على إحصائيات وديون ونقاط العميل
    final cIdx = _clientsList.indexWhere((c) =>
        (clientName.isNotEmpty && c['name']?.toString().trim() == clientName.trim()) ||
        (phone.trim().isNotEmpty && phone != '-' && c['phone']?.toString().trim() == phone.trim()));
    if (cIdx != -1) {
      final c = _clientsList[cIdx];
      c['totalSpent'] = SafeCast.roundMoney((SafeCast.toDouble(c['totalSpent']) - grandTotal).clamp(0.0, double.infinity));
      c['debtBalance'] = SafeCast.roundMoney((SafeCast.toDouble(c['debtBalance']) - remBefore).clamp(0.0, double.infinity));
      c['invoicesCount'] = (SafeCast.toInt(c['invoicesCount']) - 1).clamp(0, 1000000);
      final ptsRev = (paidAmount / _sarPerPoint).round();
      c['loyaltyPoints'] = (SafeCast.toInt(c['loyaltyPoints']) - ptsRev).clamp(0, 10000000);
    }

    int restoredUnits = 0;
    if (syncLinkedOrder) {
      final linkedOrders = _pharmacyOrdersList
          .where((o) =>
              o['id'] == linkedOrderId || o['linkedInvoiceId'] == invoiceId)
          .map((o) => o['id'].toString())
          .toList();
      for (final oid in linkedOrders) {
        final orderRes = cancelPharmacyOrder(oid, cancelLinkedInvoice: false);
        restoredUnits += (orderRes['restoredUnits'] as int?) ?? 0;
      }
    }

    for (final res in _reservationsVisitsList) {
      if (res['linkedInvoiceId'] == invoiceId) {
        res['status'] = 'ملغي';
      }
    }

    notifyListeners();
    return {
      'ok': true,
      'invoiceId': invoiceId,
      'clientName': clientName,
      'paidAmount': paidAmount,
      'paymentMethod': paymentMethod,
      'linkedOrderId': linkedOrderId,
      'restoredUnits': restoredUnits,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PACKAGES, CLIENT SUBSCRIPTIONS & LOYALTY LEDGER + HIVE PERSISTENCE
  // ──────────────────────────────────────────────────────────────────────────
  double _sarPerPoint = 100.0;
  double _pointsPerSar = 10.0;
  double _allocatedLoyaltyBudget = 50000.0;

  double get sarPerPoint => _sarPerPoint;
  double get pointsPerSar => _pointsPerSar;
  double get allocatedLoyaltyBudget => _allocatedLoyaltyBudget;

  final List<Map<String, dynamic>> _packagesCatalog = [
    {
      'id': 'PKG-01',
      'title': 'باقة المزرعة وكبار العملاء (VIP)',
      'category': 'باقات المزارع والقطعان',
      'price': 5000,
      'duration': '12 شهر',
      'iconKey': 'premium',
      'colorHex': 0xFF7A0C0C,
      'tag': 'الأكثر طلباً 🌟',
      'description': 'الباقة الكبرى لمربّي الخيل والإبل والقطعان الكبيرة مع تغطية ميدانية وفحوصات مختبرية شاملة.',
      'features': [
        'زيارات ميدانية غير محدودة للطوارئ',
        'خصم 20% على أدوية ومستلزمات الصيدلية',
        'فحوصات LIS مخصصة وغير محدودة',
        'أولوية الاستجابة والخدمة الفورية 24/7',
      ],
    },
    {
      'id': 'PKG-02',
      'title': 'باقة الفحص الدوري الشامل للقطعان',
      'category': 'باقات الفحوصات والمختبر',
      'price': 3200,
      'duration': '12 شهر',
      'iconKey': 'health',
      'colorHex': 0xFF1E88E5,
      'tag': 'شاملة 🩺',
      'description': 'تجربة متكاملة للفحص الشامل السنوي للدم والكيمياء الحيوية ورعاية حيوية متواصلة.',
      'features': [
        '12 فحص صورة دم شاملة (CBC)',
        '12 فحص كيمياء الدم ووظائف الكبد والكلى',
        'فحص طفيليات الدم والمعوية للقطيع',
        'فحص نقص العناصر والمعادن الحيوية',
      ],
    },
    {
      'id': 'PKG-03',
      'title': 'باقة الوقاية من المالطية والبروسيلا',
      'category': 'باقات المزارع والقطعان',
      'price': 2400,
      'duration': '12 شهر',
      'iconKey': 'science',
      'colorHex': 0xFFD32F2F,
      'tag': 'وقائية 🛡️',
      'description': 'تحليل متخصص للكشف المبكر عن مرض المالطية والبروسيلا والحد من الإجهاضات بالقطاع.',
      'features': [
        'فحص السيرولوجي للبروسيلا الدورية',
        'عزل وتزريع العينات المشتبهة مجاناً',
        'إصدار شهادة خلو المزرعة المعتمدة',
        'برنامج استشاري وقائي مخصص للقطيع',
      ],
    },
    {
      'id': 'PKG-04',
      'title': 'باقة الصقور والطيور النادرة',
      'category': 'باقات الطيور والصقور',
      'price': 2800,
      'duration': '6 أشهر',
      'iconKey': 'pets',
      'colorHex': 0xFFED6C02,
      'tag': 'موسمية 🦅',
      'description': 'باقة خاصة بموسم الصيد والسباقات تشمل الفحص التنفسي وفحوصات الدم والميكروبات للطيور.',
      'features': [
        'فحص مناظير وميكروبات الجهاز التنفسي',
        'تحليل صورة الدم والرداد وطفيليات الرئة',
        'خصم 15% على الفيتامينات والمقويات',
        'شهادة لياقة الصقر الطبية قبل المقياض',
      ],
    },
    {
      'id': 'PKG-05',
      'title': 'باقة رعاية الهجن والخيل العربي',
      'category': 'باقات الخيل والإبل',
      'price': 4500,
      'duration': '12 شهر',
      'iconKey': 'trophy',
      'colorHex': 0xFF2E7D32,
      'tag': 'سباقات 🐪',
      'description': 'دعم ومتابعة أداء الهجن والخيل الأصيلة وتجهيزها للسباقات والمهرجانات.',
      'features': [
        'متابعة حمض اللاكتيك وإنزيمات العضلات',
        'فحص جهود اللياقة وتخطيط القلب',
        'جدولة التغذية والمكملات الخاصة بالسباق',
        'استجابة فورية لميدان السباقات',
      ],
    },
    {
      'id': 'PKG-06',
      'title': 'باقة الرعاية VIP للحيوانات الأليفة',
      'category': 'باقات العناية بالحيوانات الأليفة',
      'price': 1800,
      'duration': '12 شهر',
      'iconKey': 'favorite',
      'colorHex': 0xFF9C27B0,
      'tag': 'عائلية 🐾',
      'description': 'تغطية شاملة للتطعيمات والفحوصات الدورية والعناية اليومية بالحيوانات الأليفة.',
      'features': [
        'جميع التطعيمات واللقاحات السنوية',
        '4 كشوفات مجانية وفحص صحي كامل',
        'تنظيف أسنان وعناية وقائية شمولية',
        'خصم 15% على خدمات الفندقة والتجميل',
      ],
    },
  ];

  final List<Map<String, dynamic>> _clientSubscriptions = [
    {
      'subId': 'SUB-2026-101',
      'clientId': 'CL-1001',
      'clientName': 'الشيخ منصور بن فهد آل سعود',
      'packageName': 'باقة المزرعة وكبار العملاء (VIP)',
      'category': 'باقات المزارع والقطعان',
      'price': 5000,
      'startDate': '2026-01-01',
      'endDate': '2027-01-01',
      'remainingQuota': '8 فحوصات LIS + 3 زيارات ميدانية',
      'status': 'نشط',
      'paymentMethod': 'تحويل بنكي',
      'autoRenew': true,
    },
    {
      'subId': 'SUB-2026-102',
      'clientId': 'CL-1002',
      'clientName': 'د. عبد العزيز بن سالم القحطاني',
      'packageName': 'باقة رعاية الهجن والخيل العربي',
      'category': 'باقات الخيل والإبل',
      'price': 4500,
      'startDate': '2026-03-15',
      'endDate': '2027-03-15',
      'remainingQuota': '5 فحوصات لياقة وتغذية متبقية',
      'status': 'نشط',
      'paymentMethod': 'بطاقة شبكة / مدى',
      'autoRenew': true,
    },
    {
      'subId': 'SUB-2026-103',
      'clientId': 'CL-1003',
      'clientName': 'م. طارق بن زياد الدوسري',
      'packageName': 'باقة الوقاية من المالطية والبروسيلا',
      'category': 'باقات المزارع والقطعان',
      'price': 2400,
      'startDate': '2025-09-10',
      'endDate': '2026-09-10',
      'remainingQuota': 'ينتهي خلال 7 أيام! (فحص واحد متبقي)',
      'status': 'قريب الانتهاء',
      'paymentMethod': 'دفع نقدي (كاش)',
      'autoRenew': false,
    },
    {
      'subId': 'SUB-2026-104',
      'clientId': 'CL-1004',
      'clientName': 'محمد خالد ابن سلمان',
      'packageName': 'باقة الصقور والطيور النادرة',
      'category': 'باقات الطيور والصقور',
      'price': 2800,
      'startDate': '2026-05-01',
      'endDate': '2026-11-01',
      'remainingQuota': '4 فحوصات مناظير تنفسية',
      'status': 'نشط',
      'paymentMethod': 'بطاقة شبكة / مدى',
      'autoRenew': true,
    },
    {
      'subId': 'SUB-2026-105',
      'clientId': 'CL-1005',
      'clientName': 'سلطان بن حمد العتيبي',
      'packageName': 'باقة الفحص الدوري الشامل للقطعان',
      'category': 'باقات الفحوصات والمختبر',
      'price': 3200,
      'startDate': '2025-08-01',
      'endDate': '2026-08-01',
      'remainingQuota': 'انتهت جميع حصص الفحوصات',
      'status': 'منتهي',
      'paymentMethod': 'تحويل بنكي',
      'autoRenew': false,
    },
  ];

  final List<Map<String, dynamic>> _loyaltyLedger = [
    {'clientId': 'CL-1001', 'date': '2026-08-28', 'type': 'اكتساب نقاط', 'points': '+180', 'reason': 'سداد فاتورة رقم INV-2026-891'},
    {'clientId': 'CL-1001', 'date': '2026-08-15', 'type': 'اكتساب نقاط', 'points': '+1450', 'reason': 'سداد جزئي فاتورة خيل INV-2026-840'},
    {'clientId': 'CL-1001', 'date': '2026-08-01', 'type': 'استبدال نقاط', 'points': '-500', 'reason': 'خصم 250 ريال على مشتريات الصيدلية'},
    {'clientId': 'CL-1001', 'date': '2026-07-20', 'type': 'مكافأة ولاء', 'points': '+500', 'reason': 'بونص الترقية للمستوى الماسي'},
  ];

  List<Map<String, dynamic>> get packagesCatalog => List.unmodifiable(_packagesCatalog);
  List<Map<String, dynamic>> get clientSubscriptions => List.unmodifiable(_clientSubscriptions);
  List<Map<String, dynamic>> get loyaltyLedger => List.unmodifiable(_loyaltyLedger);

  List<Map<String, dynamic>> loyaltyHistoryForClient(String clientId) =>
      _loyaltyLedger.where((e) => e['clientId'] == clientId).toList();

  /// سجل الديون المفتوحة مستمد مباشرة من الفواتير الآجلة والجزئية غير المسددة بالكامل
  List<Map<String, dynamic>> get openDebtRecords {
    final now = DateTime.now();
    final List<Map<String, dynamic>> debts = [];
    for (final inv in _invoicesList) {
      if (inv['paymentStatus'] == 'ملغاة') continue;
      final rem = SafeCast.toDouble(inv['remainingAmount']);
      if (rem <= 0) continue;
      final invDateStr = inv['date']?.toString() ?? SafeCast.formatDate(now);
      final parsedDate = DateTime.tryParse(invDateStr) ?? now;
      final agingDays = now.difference(parsedDate).inDays.clamp(0, 3650);
      final agingCat = agingDays > 60
          ? '+60 يوم (حرج)'
          : (agingDays > 30 ? '31-60 يوم (متأخر)' : '0-30 يوم (حديث)');
      final explicitDue = DateTime.tryParse(inv['paymentDueDate']?.toString() ?? '');
      final due = explicitDue ?? parsedDate.add(const Duration(days: 30));
      final cName = inv['clientName']?.toString() ?? '';
      final cMatch = _clientsList.where((c) => c['name']?.toString().trim() == cName.trim()).firstOrNull;
      debts.add({
        'id': 'DEBT-${inv['id']}',
        'clientId': cMatch?['id'] ?? 'CL-WALK',
        'clientName': cName,
        'phone': inv['phone']?.toString() ?? cMatch?['phone'] ?? '',
        'branch': inv['branch']?.toString() ?? cMatch?['branch'] ?? ClinicIdentity.mainBranchName,
        'invoiceId': inv['id'].toString(),
        'invoiceDate': invDateStr,
        'dueDate': SafeCast.formatDate(due),
        'agingDays': agingDays,
        'agingCategory': agingCat,
        'originalAmount': SafeCast.toDouble(inv['grandTotal']),
        'paidAmount': SafeCast.toDouble(inv['paidAmount']),
        'remainingAmount': rem,
        'status': agingDays > 60
            ? 'حرج +60 يوم 🚨'
            : (agingDays > 30 ? 'متأخر ⚠️' : 'ساري ضمن المهلة ✅'),
      });
    }
    return debts;
  }

  void updateLoyaltySettings({
    required double sarPerPoint,
    required double pointsPerSar,
    required double allocatedBudget,
  }) {
    _sarPerPoint = sarPerPoint <= 0 ? 1.0 : sarPerPoint;
    _pointsPerSar = pointsPerSar <= 0 ? 1.0 : pointsPerSar;
    _allocatedLoyaltyBudget = allocatedBudget <= 0 ? 1000.0 : allocatedBudget;
    notifyListeners();
  }

  void adjustClientLoyalty({
    required String clientId,
    required bool isGrant,
    required int points,
    required String reason,
  }) {
    if (points <= 0) throw Exception('عدد النقاط يجب أن يكون أكبر من الصفر');
    final idx = _clientsList.indexWhere((c) => c['id'] == clientId);
    if (idx == -1) throw Exception('لم يتم العثور على العميل');
    final client = _clientsList[idx];
    final current = SafeCast.toInt(client['loyaltyPoints']);
    if (!isGrant && points > current) {
      throw Exception('رصيد النقاط الحالي ($current) أقل من المطلوب استبداله ($points)');
    }
    client['loyaltyPoints'] = isGrant ? (current + points) : (current - points);
    client['lifetimeEarned'] = SafeCast.toInt(client['lifetimeEarned'], current) + (isGrant ? points : 0);
    client['lifetimeRedeemed'] = SafeCast.toInt(client['lifetimeRedeemed']) + (isGrant ? 0 : points);
    client['lastLoyaltyTx'] = '${SafeCast.formatDate(DateTime.now())} (${isGrant ? '+' : '-'}$points ن)';
    _loyaltyLedger.insert(0, {
      'clientId': clientId,
      'date': SafeCast.formatDate(DateTime.now()),
      'type': isGrant ? 'اكتساب نقاط' : 'استبدال نقاط',
      'points': '${isGrant ? '+' : '-'}$points',
      'reason': reason.trim().isEmpty
          ? (isGrant ? 'منح نقاط ولاء إدارية' : 'استبدال نقاط بخصم فاتورة')
          : reason.trim(),
    });
    notifyListeners();
  }

  void addSubscriptionPackage({
    required String title,
    required String category,
    required int price,
    required String duration,
    required String tag,
    required String description,
    required List<String> features,
  }) {
    if (title.trim().isEmpty || price <= 0) {
      throw Exception('يرجى إدخال اسم الباقة وسعر صالح');
    }
    _packagesCatalog.insert(0, {
      'id': UniqueIdGenerator.next('PKG'),
      'title': title.trim(),
      'category': category,
      'price': price,
      'duration': duration.trim().isEmpty ? '12 شهر' : duration.trim(),
      'iconKey': 'star',
      'colorHex': 0xFF0F6224,
      'tag': tag.trim().isEmpty ? 'جديدة ✨' : tag.trim(),
      'description': description.trim().isEmpty ? 'باقة رعاية بيطرية مخصصة ومضافة حديثاً للنظام.' : description.trim(),
      'features': features.isEmpty ? ['فحوصات واختبارات معتمدة بالمركز', 'أولوية المواعيد والدعم المستمر'] : features,
    });
    notifyListeners();
  }

  DateTime _addPackageDuration(DateTime base, String? durationLabel) {
    final label = (durationLabel ?? '').trim();
    final numMatch = RegExp(r'\d+').firstMatch(label);
    final count = numMatch != null ? (int.tryParse(numMatch.group(0)!) ?? 1) : 1;
    if (label.contains('شهر') || label.contains('أشهر') || label.contains('شهور')) {
      return DateTime(base.year, base.month + count, base.day);
    }
    if (label.contains('أسبوع') || label.contains('أسابيع')) {
      return base.add(Duration(days: count * 7));
    }
    if (label.contains('يوم') || label.contains('أيام')) {
      return base.add(Duration(days: count));
    }
    final years = label.contains('سن') ? count : 1;
    return DateTime(base.year + years, base.month, base.day);
  }

  void activateClientSubscription({
    required String clientId,
    required String clientName,
    required Map<String, dynamic> packageData,
    required String paymentMethod,
  }) {
    final now = DateTime.now();
    final durationLabel = packageData['duration']?.toString() ?? '12 شهر';
    final endDate = _addPackageDuration(now, durationLabel);
    _clientSubscriptions.insert(0, {
      'subId': UniqueIdGenerator.next('SUB'),
      'clientId': clientId,
      'clientName': clientName,
      'packageName': packageData['title'],
      'category': packageData['category'],
      'duration': durationLabel,
      'price': packageData['price'],
      'startDate': SafeCast.formatDate(now),
      'endDate': SafeCast.formatDate(endDate),
      'remainingQuota': 'كامل حصص الباقة ممتلئة ومفعلة ✅',
      'status': 'نشط',
      'paymentMethod': paymentMethod,
      'autoRenew': true,
    });
    final cIdx = _clientsList.indexWhere((c) => c['id'] == clientId || c['name'] == clientName);
    if (cIdx != -1) {
      _clientsList[cIdx]['subscription'] = packageData['title'];
    }
    notifyListeners();
  }

  void toggleSubscriptionAutoRenew(String subId, bool value) {
    final idx = _clientSubscriptions.indexWhere((s) => s['subId'] == subId);
    if (idx == -1) return;
    _clientSubscriptions[idx]['autoRenew'] = value;
    notifyListeners();
  }

  /// تجديد اشتراك عميل قائم حسب مدة الباقة وتصفير حالة الاستهلاك
  Map<String, dynamic>? renewClientSubscription({
    required String subId,
    String? paymentMethod,
  }) {
    final idx = _clientSubscriptions.indexWhere((s) => s['subId'] == subId);
    if (idx == -1) return null;
    final sub = _clientSubscriptions[idx];
    final now = DateTime.now();
    final currentEnd = DateTime.tryParse(sub['endDate']?.toString() ?? '') ?? now;
    final isExtendingFuture = currentEnd.isAfter(now);
    final baseDate = isExtendingFuture ? currentEnd : now;
    final matchedPkg = _packagesCatalog
        .where((p) => p['title']?.toString() == sub['packageName']?.toString())
        .firstOrNull;
    final durationLabel = sub['duration']?.toString() ?? matchedPkg?['duration']?.toString() ?? '12 شهر';
    final newEnd = _addPackageDuration(baseDate, durationLabel);
    if (!isExtendingFuture) {
      sub['startDate'] = SafeCast.formatDate(now);
    }
    sub['endDate'] = SafeCast.formatDate(newEnd);
    sub['status'] = 'نشط';
    sub['remainingQuota'] = 'تم التجديد — كامل حصص الباقة مفعلة ✅';
    if (paymentMethod != null && paymentMethod.trim().isNotEmpty) {
      sub['paymentMethod'] = paymentMethod.trim();
    }
    notifyListeners();
    return Map<String, dynamic>.from(sub);
  }

  Map<String, dynamic> _toJson() => {
    'invoiceSeq': _invoiceSeq,
    'receiptSeq': _receiptSeq,
    'directOrderSeq': _directOrderSeq,
    'visitOrderSeq': _visitOrderSeq,
    'sarPerPoint': _sarPerPoint,
    'pointsPerSar': _pointsPerSar,
    'allocatedLoyaltyBudget': _allocatedLoyaltyBudget,
    'speciesList': _speciesList,
    'clientsList': _clientsList,
    'diseasesList': _diseasesList,
    'examinationsCatalog': _examinationsCatalog,
    'surgeriesCatalog': _surgeriesCatalog,
    'suppliersList': _suppliersList,
    'pharmacyProductsList': _pharmacyProductsList,
    'medicalTestsList': _medicalTestsList,
    'pharmacyInventoryList': _pharmacyInventoryList,
    'supplyOrdersList': _supplyOrdersList,
    'purchaseRequisitionsList': _purchaseRequisitionsList,
    'mainWarehouseInventoryList': _mainWarehouseInventoryList,
    'pharmacyOrdersList': _pharmacyOrdersList,
    'barcodeScanners': _barcodeScanners,
    'barcodeScanLogs': _barcodeScanLogs,
    'invoicesList': _invoicesList,
    'clinicOperationsLog': _clinicOperationsLog,
    'reservationsVisitsList': _reservationsVisitsList,
    'packagesCatalog': _packagesCatalog,
    'clientSubscriptions': _clientSubscriptions,
    'loyaltyLedger': _loyaltyLedger,
  };

  void saveWorkspace() => AppStorageService.instance.scheduleSave(_storageKey, _toJson);
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;
    _invoiceSeq = SafeCast.toInt(saved['invoiceSeq'], _invoiceSeq);
    _receiptSeq = SafeCast.toInt(saved['receiptSeq'], _receiptSeq);
    _directOrderSeq = SafeCast.toInt(saved['directOrderSeq'], _directOrderSeq);
    _visitOrderSeq = SafeCast.toInt(saved['visitOrderSeq'], _visitOrderSeq);
    _sarPerPoint = SafeCast.toDouble(saved['sarPerPoint'], _sarPerPoint);
    _pointsPerSar = SafeCast.toDouble(saved['pointsPerSar'], _pointsPerSar);
    _allocatedLoyaltyBudget = SafeCast.toDouble(saved['allocatedLoyaltyBudget'], _allocatedLoyaltyBudget);

    final rawSpecies = saved['speciesList'];
    if (rawSpecies is List) {
      _speciesList
        ..clear()
        ..addAll(rawSpecies.map((e) => e.toString()));
    }
    _restoreMapList(_clientsList, saved['clientsList']);
    _restoreStringMapList(_diseasesList, saved['diseasesList']);
    _restoreMapList(_examinationsCatalog, saved['examinationsCatalog']);
    _restoreMapList(_surgeriesCatalog, saved['surgeriesCatalog']);
    _restoreStringMapList(_suppliersList, saved['suppliersList']);
    _restoreMapList(_pharmacyProductsList, saved['pharmacyProductsList']);
    _restoreMapList(_medicalTestsList, saved['medicalTestsList']);
    _restoreMapList(_pharmacyInventoryList, saved['pharmacyInventoryList']);
    _restoreMapList(_supplyOrdersList, saved['supplyOrdersList']);
    _restoreMapList(_purchaseRequisitionsList, saved['purchaseRequisitionsList']);
    _restoreMapList(_mainWarehouseInventoryList, saved['mainWarehouseInventoryList']);
    _restoreMapList(_pharmacyOrdersList, saved['pharmacyOrdersList']);
    _restoreMapList(_barcodeScanners, saved['barcodeScanners']);
    _restoreMapList(_barcodeScanLogs, saved['barcodeScanLogs']);
    _restoreMapList(_invoicesList, saved['invoicesList']);
    _restoreMapList(_clinicOperationsLog, saved['clinicOperationsLog']);
    _restoreMapList(_reservationsVisitsList, saved['reservationsVisitsList']);
    _restoreMapList(_packagesCatalog, saved['packagesCatalog']);
    _restoreMapList(_clientSubscriptions, saved['clientSubscriptions']);
    _restoreMapList(_loyaltyLedger, saved['loyaltyLedger']);
    _ensureDefaultBarcodes();
  }

  dynamic _deepConvertHiveValue(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.fromEntries(
        value.entries.map((e) => MapEntry(e.key.toString(), _deepConvertHiveValue(e.value))),
      );
    }
    if (value is List) {
      return value.map(_deepConvertHiveValue).toList();
    }
    return value;
  }

  void _restoreMapList(List<Map<String, dynamic>> target, dynamic raw) {
    if (raw is List) {
      target
        ..clear()
        ..addAll(
          raw.whereType<Map>().map(
                (m) => _deepConvertHiveValue(m) as Map<String, dynamic>,
              ),
        );
    }
  }

  void _restoreStringMapList(List<Map<String, String>> target, dynamic raw) {
    if (raw is List) {
      target
        ..clear()
        ..addAll(raw.whereType<Map>().map(
              (m) => m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')),
            ));
    }
  }
}


