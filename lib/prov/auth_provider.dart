import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/clinic_identity.dart';
import '../core/password_hash_helper.dart';
import '../services/app_storage_service.dart';

class AuthProvider with ChangeNotifier {
  static const String _storageKey = 'auth';

  AuthProvider() {
    _restore();
    _ensureAllPasswordsHashed();
  }

  bool _disposed = false;

  // Password Visibility State (separate per concern so screens don't leak toggle state)
  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  bool _obscureConfirmPassword = true;
  bool get obscureConfirmPassword => _obscureConfirmPassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    _safeNotify();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    _safeNotify();
  }

  // Register State
  String? _selectedType;
  String? get selectedType => _selectedType;

  void setSelectedType(String? value) {
    _selectedType = value;
    _safeNotify();
  }

  DateTime? _selectedBirthDate;
  DateTime? get selectedBirthDate => _selectedBirthDate;

  void setSelectedBirthDate(DateTime? date) {
    _selectedBirthDate = date;
    _safeNotify();
  }
  // Seeded Accounts Catalog (Staff + Client Demo Accounts)
  final List<Map<String, dynamic>> _registeredAccounts = [
    {
      'id': 'USR-001',
      'name': 'م. خالد عبدالله الدوسري',
      'email': 'admin@vetprinciples.com',
      'phone': '0543218765',
      'password': r'Admin@123',
      'role': 'مدير فرع',
      'accountType': 'إدارة',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1988-04-12',
    },
    {
      'id': 'USR-002',
      'name': 'د. أحمد محمود السالم',
      'email': 'vet@vetprinciples.com',
      'phone': '0501234567',
      'password': r'Vet@123',
      'role': 'طبيب بيطري',
      'accountType': 'إدارة',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1990-07-21',
    },
    {
      'id': 'USR-003',
      'name': 'د. سارة فهد القحطاني',
      'email': 'lab@vetprinciples.com',
      'phone': '0559876543',
      'password': r'Lab@123',
      'role': 'فني مختبر',
      'accountType': 'إدارة',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1992-11-05',
    },
    {
      'id': 'USR-004',
      'name': 'ريم محمد المطيري',
      'email': 'acc@vetprinciples.com',
      'phone': '0531112233',
      'password': r'Acc@123',
      'role': 'محاسب',
      'accountType': 'إدارة',
      'branch': 'فرع جدة',
      'birthDate': '1994-02-18',
    },
    {
      'id': 'USR-005',
      'name': 'عمر عبد الرحمن الشمري',
      'email': 'rec@vetprinciples.com',
      'phone': '0564443322',
      'password': r'Rec@123',
      'role': 'موظف استقبال',
      'accountType': 'إدارة',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1995-09-09',
    },
    {
      'id': 'USR-007',
      'name': 'د. طارق سلمان العتيبي',
      'email': 'pharm@vetprinciples.com',
      'phone': '0552223344',
      'password': r'Pharm@123',
      'role': 'صيدلي',
      'accountType': 'إدارة',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1991-06-14',
    },
    {
      'id': 'USR-006',
      'name': 'الشيخ منصور بن فهد آل سعود',
      'email': 'client@vetprinciples.com',
      'phone': '0509871234',
      'password': r'Client@123',
      'role': 'عميل',
      'accountType': 'مربي مواشي',
      'branch': ClinicIdentity.mainBranchName,
      'birthDate': '1985-01-15',
    },
  ];

  // Auth State
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  Map<String, dynamic>? _currentUser;
  Map<String, dynamic>? get currentUser {
    if (_currentUser == null) return null;
    final sanitized = Map<String, dynamic>.from(_currentUser!)..remove('password');
    return Map<String, dynamic>.unmodifiable(sanitized);
  }

  /// للتحقق في الاختبارات من أن كلمة مرور المستخدم الحالي مشفّرة دون كشفها للواجهة.
  bool get isCurrentUserPasswordHashed =>
      _currentUser != null &&
      PasswordHashHelper.isHashed(_currentUser!['password']?.toString() ?? '');

  /// للوصول السريع كمدير في اختبارات الواجهة التي تركّب شاشات ERP مباشرة.
  @visibleForTesting
  void authenticateAdminForTest() {
    final admin = _registeredAccounts.first;
    _originalAdminUser = null;
    _currentUser = Map<String, dynamic>.from(admin);
    _isAuthenticated = true;
    _safeNotify();
  }

  // حفظ جلسة المدير الأصلية في الذاكرة أثناء معاينة دور آخر بدون تعديل التخزين الدائم
  Map<String, dynamic>? _originalAdminUser;
  bool get isPreviewingRole => _originalAdminUser != null;

  String? _lastError;
  String? get lastError => _lastError;

  // OTP State
  String? _otpTargetEmail;
  String? _activeOtpCode;
  DateTime? _otpExpiresAt;
  int _otpAttemptsLeft = 5;
  bool _otpVerified = false;
  String? get otpTargetEmail => _otpTargetEmail;
  bool get isOtpVerified => _otpVerified;
  String? get debugOtpCode => kDebugMode ? _activeOtpCode : null;

  // Loading States
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String get currentUserName =>
      _currentUser?['name']?.toString() ?? 'غير مسجل الدخول';

  String get currentUserEmail =>
      _currentUser?['email']?.toString() ?? '';

  String get currentUserPhone =>
      _currentUser?['phone']?.toString() ?? '';

  String get currentUserRole =>
      _currentUser?['role']?.toString() ?? '';

  String get currentUserBranch =>
      _currentUser?['branch']?.toString() ?? ClinicIdentity.mainBranchName;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _safeNotify();
  }

  void _ensureAllPasswordsHashed() {
    bool migrated = false;
    for (final acc in _registeredAccounts) {
      final raw = acc['password']?.toString() ?? '';
      if (raw.isNotEmpty && !PasswordHashHelper.isHashed(raw)) {
        acc['password'] = PasswordHashHelper.hashPassword(raw);
        migrated = true;
      }
    }
    if (_currentUser != null) {
      final rawCur = _currentUser!['password']?.toString() ?? '';
      if (rawCur.isNotEmpty && !PasswordHashHelper.isHashed(rawCur)) {
        final uid = _currentUser!['id'];
        final match = _registeredAccounts.where((u) => u['id'] == uid).firstOrNull;
        _currentUser!['password'] = match != null
            ? match['password']
            : PasswordHashHelper.hashPassword(rawCur);
        migrated = true;
      }
    }
    if (migrated && AppStorageService.instance.isInitialized) {
      _persist();
    }
  }

  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;
    final accs = saved['registeredAccounts'];
    if (accs is List && accs.isNotEmpty) {
      _registeredAccounts
        ..clear()
        ..addAll(accs.whereType<Map>().map((m) => Map<String, dynamic>.from(m)));
    }
    final cur = saved['currentUser'];
    if (saved['isAuthenticated'] == true && cur is Map) {
      _currentUser = Map<String, dynamic>.from(cur);
      _isAuthenticated = true;
    } else {
      _currentUser = null;
      _isAuthenticated = false;
    }
  }

  void _persist() {
    AppStorageService.instance.scheduleSave(_storageKey, () => {
      'isAuthenticated': _isAuthenticated,
      'currentUser': _currentUser,
      'registeredAccounts': _registeredAccounts,
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    _safeNotify();
  }

  void logout() {
    _isAuthenticated = false;
    _currentUser = null;
    _originalAdminUser = null;
    _selectedType = null;
    _selectedBirthDate = null;
    _obscurePassword = true;
    _obscureConfirmPassword = true;
    _otpTargetEmail = null;
    _activeOtpCode = null;
    _otpExpiresAt = null;
    _otpAttemptsLeft = 5;
    _otpVerified = false;
    _lastError = null;
    _persist();
    _safeNotify();
  }

  Future<bool> login(String email, String password) async {
    if (_isLoading) return false;
    _lastError = null;
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 80));
      final cleanEmail = email.trim().toLowerCase();
      final cleanPass = password.trim();
      if (cleanEmail.isEmpty || !cleanEmail.contains('@') || cleanPass.length < 6) {
        _lastError = 'يرجى إدخال بريد إلكتروني وكلمة مرور صالحة (6 أحرف على الأقل)';
        return false;
      }

      final matchIdx = _registeredAccounts.indexWhere(
        (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
      );
      if (matchIdx == -1) {
        _lastError = 'البريد الإلكتروني غير مسجل بالنظام';
        return false;
      }

      final user = _registeredAccounts[matchIdx];
      if (user['isActive'] == false) {
        _lastError = 'هذا الحساب موقوف حالياً — يرجى مراجعة إدارة النظام';
        return false;
      }
      if (!PasswordHashHelper.verifyPassword(password, user['password']?.toString() ?? '')) {
        _lastError = 'كلمة المرور غير صحيحة';
        return false;
      }

      _originalAdminUser = null;
      _currentUser = Map<String, dynamic>.from(user);
      _isAuthenticated = true;
      _persist();
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> register({
    required String name,
    required String type,
    required DateTime? birthDate,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (_isLoading) return false;
    _lastError = null;
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 80));
      final cleanName = name.trim();
      final cleanEmail = email.trim().toLowerCase();
      final cleanPhone = phone.trim();
      if (cleanName.length < 2) {
        _lastError = 'يرجى إدخال الاسم الكامل';
        return false;
      }
      if (!cleanEmail.contains('@') || password.trim().length < 6) {
        _lastError = 'بيانات البريد الإلكتروني أو كلمة المرور غير مكتملة';
        return false;
      }
      final exists = _registeredAccounts.any(
        (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
      );
      if (exists) {
        _lastError = 'هذا البريد الإلكتروني مسجل مسبقاً';
        return false;
      }

      final newUser = <String, dynamic>{
        'id': UniqueIdGenerator.next('USR'),
        'name': cleanName,
        'email': cleanEmail,
        'phone': cleanPhone,
        'password': PasswordHashHelper.hashPassword(password),
        'role': 'عميل',
        'accountType': type.isEmpty ? 'فردي' : type,
        'branch': ClinicIdentity.mainBranchName,
        'birthDate': birthDate != null ? SafeCast.formatDate(birthDate) : '',
      };
      _registeredAccounts.add(newUser);
      _currentUser = Map<String, dynamic>.from(newUser);
      _isAuthenticated = true;
      _persist();
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> sendOtp(String email) async {
    if (_isLoading) return false;
    _lastError = null;
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 60));
      final cleanEmail = email.trim().toLowerCase();
      if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
        _lastError = 'البريد الإلكتروني غير صالح';
        return false;
      }
      final exists = _registeredAccounts.any(
        (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
      );
      if (!exists) {
        _lastError = 'لا يوجد حساب مسجل بهذا البريد الإلكتروني';
        return false;
      }

      _otpTargetEmail = cleanEmail;
      final otpNum = 100000 + Random.secure().nextInt(900000);
      _activeOtpCode = otpNum.toString();
      _otpExpiresAt = DateTime.now().add(const Duration(minutes: 5));
      _otpAttemptsLeft = 5;
      _otpVerified = false;
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> verifyOtp(String code) async {
    if (_isLoading) return false;
    _lastError = null;
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 60));
      final cleanCode = code.trim();
      if (_otpTargetEmail == null || _activeOtpCode == null) {
        _lastError = 'يرجى طلب رمز تحقق جديد أولاً';
        return false;
      }
      if (_otpExpiresAt != null && DateTime.now().isAfter(_otpExpiresAt!)) {
        _lastError = 'انتهت صلاحية رمز التحقق، يرجى طلب رمز جديد';
        return false;
      }
      if (_otpAttemptsLeft <= 0) {
        _lastError = 'تم تجاوز عدد المحاولات المسموح بها، اطلب رمزاً جديداً';
        return false;
      }
      if (cleanCode.length != 6 || cleanCode != _activeOtpCode) {
        _otpAttemptsLeft--;
        _lastError = 'رمز التحقق غير صحيح (المتبقي: $_otpAttemptsLeft محاولات)';
        return false;
      }
      _otpVerified = true;
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> resetPassword(String password, String confirmPassword) async {
    if (_isLoading) return false;
    _lastError = null;
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 60));
      if (!_otpVerified || _otpTargetEmail == null) {
        _lastError = 'يجب التحقق من رمز OTP أولاً قبل إعادة تعيين كلمة المرور';
        return false;
      }
      if (_otpExpiresAt != null && DateTime.now().isAfter(_otpExpiresAt!)) {
        _otpVerified = false;
        _lastError = 'انتهت صلاحية جلسة التحقق، يرجى طلب رمز جديد';
        return false;
      }
      if (password.trim().length < 6) {
        _lastError = 'كلمة المرور يجب أن لا تقل عن 6 أحرف';
        return false;
      }
      if (password != confirmPassword) {
        _lastError = 'كلمة المرور وتأكيدها غير متطابقتين';
        return false;
      }
      final idx = _registeredAccounts.indexWhere(
        (u) => u['email'].toString().trim().toLowerCase() == _otpTargetEmail,
      );
      if (idx == -1) {
        _lastError = 'الحساب غير موجود';
        return false;
      }
      final newHash = PasswordHashHelper.hashPassword(password);
      _registeredAccounts[idx]['password'] = newHash;
      if (_currentUser != null && _currentUser!['id'] == _registeredAccounts[idx]['id']) {
        _currentUser!['password'] = newHash;
      }
      _otpVerified = false;
      _activeOtpCode = null;
      _otpTargetEmail = null;
      _otpExpiresAt = null;
      _obscurePassword = true;
      _obscureConfirmPassword = true;
      _persist();
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String email,
    String? branch,
  }) async {
    if (_isLoading) return false;
    if (!_isAuthenticated || _currentUser == null) {
      _lastError = 'يرجى تسجيل الدخول أولاً';
      _safeNotify();
      return false;
    }
    if (_originalAdminUser != null) {
      _lastError = 'لا يمكن تعديل الملف الشخصي أثناء معاينة دور آخر — عد لحساب المدير أولاً';
      _safeNotify();
      return false;
    }
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.length < 2 || cleanPhone.isEmpty || !cleanEmail.contains('@')) {
      _lastError = 'يرجى إدخال بيانات صالحة';
      _safeNotify();
      return false;
    }
    final userId = _currentUser!['id'];
    final emailClash = _registeredAccounts.any(
      (u) => u['id'] != userId && u['email'].toString().trim().toLowerCase() == cleanEmail,
    );
    if (emailClash) {
      _lastError = 'هذا البريد الإلكتروني مستخدم بالفعل لحساب آخر';
      _safeNotify();
      return false;
    }
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 50));
      final idx = _registeredAccounts.indexWhere((u) => u['id'] == userId);
      if (idx == -1) {
        _lastError = 'تعذر العثور على الحساب لتحديثه';
        return false;
      }
      _registeredAccounts[idx]['name'] = cleanName;
      _registeredAccounts[idx]['phone'] = cleanPhone;
      _registeredAccounts[idx]['email'] = cleanEmail;
      if (branch != null && branch.isNotEmpty) {
        _registeredAccounts[idx]['branch'] = branch;
      }
      _currentUser = Map<String, dynamic>.from(_registeredAccounts[idx]);
      _persist();
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (_isLoading) return false;
    if (!_isAuthenticated || _currentUser == null) {
      _lastError = 'يرجى تسجيل الدخول أولاً';
      _safeNotify();
      return false;
    }
    if (_originalAdminUser != null) {
      _lastError = 'لا يمكن تغيير كلمة المرور أثناء معاينة دور آخر — عد لحساب المدير أولاً';
      _safeNotify();
      return false;
    }
    if (!PasswordHashHelper.verifyPassword(currentPassword, _currentUser!['password']?.toString() ?? '')) {
      _lastError = 'كلمة المرور الحالية غير صحيحة';
      _safeNotify();
      return false;
    }
    if (newPassword.trim().length < 6) {
      _lastError = 'كلمة المرور الجديدة يجب أن لا تقل عن 6 أحرف';
      _safeNotify();
      return false;
    }
    if (newPassword != confirmPassword) {
      _lastError = 'كلمة المرور وتأكيدها غير متطابقتين';
      _safeNotify();
      return false;
    }
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 50));
      final userId = _currentUser!['id'];
      final idx = _registeredAccounts.indexWhere((u) => u['id'] == userId);
      if (idx == -1) {
        _lastError = 'تعذر العثور على الحساب لتحديث كلمة المرور';
        return false;
      }
      _registeredAccounts[idx]['password'] = PasswordHashHelper.hashPassword(newPassword);
      _currentUser = Map<String, dynamic>.from(_registeredAccounts[idx]);
      _persist();
      return true;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  /// تبديل الدور الوظيفي النشط مؤقتاً لمعاينة الصلاحيات — متاح للمدير المصادق عليه فقط
  void switchActiveRole(String roleTitle) {
    if (!_isAuthenticated || _currentUser == null) return;
    final curRole = _currentUser!['role']?.toString() ?? '';
    final isAdminSession = _originalAdminUser != null || curRole == 'مدير فرع' || curRole == 'مدير النظام';
    if (!isAdminSession) return;

    if (_originalAdminUser == null) {
      _originalAdminUser = Map<String, dynamic>.from(_currentUser!);
    }
    if (roleTitle == _originalAdminUser!['role']?.toString()) {
      _currentUser = Map<String, dynamic>.from(_originalAdminUser!);
      _originalAdminUser = null;
      _persist();
      _safeNotify();
      return;
    }
    final matching = _registeredAccounts.where((u) => u['role'] == roleTitle).firstOrNull;
    if (matching != null) {
      _currentUser = Map<String, dynamic>.from(matching);
    } else {
      _currentUser = {
        ..._originalAdminUser!,
        'id': 'USR-PREVIEW',
        'name': 'معاينة: $roleTitle',
        'role': roleTitle,
      };
    }
    _safeNotify();
  }

  /// عدد الحسابات المسجلة المرتبطة بدور وظيفي محدد (لمنع حذف دور نشط)
  int countAccountsWithRole(String roleTitle) {
    final cleanRole = roleTitle.trim();
    return _registeredAccounts
        .where((acc) => acc['isActive'] != false && (acc['role']?.toString().trim() ?? '') == cleanRole)
        .length;
  }

  /// مزامنة موظف من شاشة الموارد البشرية مع حسابات الدخول في AuthProvider
  void syncStaffAccount({
    required String name,
    required String email,
    required String phone,
    required String role,
    required String branch,
    required bool isActive,
    String? oldEmail,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanOldEmail = (oldEmail ?? '').trim().toLowerCase();
    if (cleanEmail.isEmpty) return;

    int idx = _registeredAccounts.indexWhere(
      (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
    );
    if (idx == -1 && cleanOldEmail.isNotEmpty) {
      idx = _registeredAccounts.indexWhere(
        (u) => u['email'].toString().trim().toLowerCase() == cleanOldEmail,
      );
    }

    if (idx != -1) {
      _registeredAccounts[idx]['name'] = name.trim();
      _registeredAccounts[idx]['email'] = cleanEmail;
      _registeredAccounts[idx]['phone'] = phone.trim();
      _registeredAccounts[idx]['role'] = role.trim();
      _registeredAccounts[idx]['branch'] = branch.trim();
      _registeredAccounts[idx]['isActive'] = isActive;
      if (_currentUser != null &&
          (_currentUser!['email']?.toString().trim().toLowerCase() == cleanEmail ||
              (cleanOldEmail.isNotEmpty &&
                  _currentUser!['email']?.toString().trim().toLowerCase() == cleanOldEmail))) {
        _currentUser!['name'] = name.trim();
        _currentUser!['email'] = cleanEmail;
        _currentUser!['phone'] = phone.trim();
        _currentUser!['role'] = role.trim();
        _currentUser!['branch'] = branch.trim();
        _currentUser!['isActive'] = isActive;
      }
    } else if (isActive) {
      _registeredAccounts.add({
        'id': 'USR-${(_registeredAccounts.length + 1).toString().padLeft(3, '0')}',
        'name': name.trim(),
        'email': cleanEmail,
        'phone': phone.trim(),
        'password': PasswordHashHelper.hashPassword('Staff@123'),
        'role': role.trim(),
        'accountType': 'موظف',
        'branch': branch.trim(),
        'isActive': true,
      });
    }
    _persist();
    _safeNotify();
  }

  /// تعطيل حساب موظف عند إيقافه أو حذفه من الموارد البشرية وإنهاء جلسته إن كان متصلاً
  void deactivateStaffAccount(String email) {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) return;
    final idx = _registeredAccounts.indexWhere(
      (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
    );
    if (idx != -1) {
      _registeredAccounts[idx]['isActive'] = false;
      if (_currentUser != null &&
          _currentUser!['email']?.toString().trim().toLowerCase() == cleanEmail) {
        _currentUser = null;
        _isAuthenticated = false;
      }
      _persist();
      _safeNotify();
    }
  }

  /// إعادة تعيين كلمة مرور موظف من لوحة الموارد البشرية/الإدارة
  bool adminResetStaffPassword(String email, String newPassword) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = newPassword.trim();
    if (cleanEmail.isEmpty || cleanPass.length < 6) {
      _lastError = 'كلمة المرور الجديدة يجب أن تكون 6 أحرف على الأقل';
      return false;
    }
    final idx = _registeredAccounts.indexWhere(
      (u) => u['email'].toString().trim().toLowerCase() == cleanEmail,
    );
    if (idx == -1) {
      _lastError = 'لا يوجد حساب دخول مرتبط بهذا البريد الإلكتروني';
      return false;
    }
    _registeredAccounts[idx]['password'] = PasswordHashHelper.hashPassword(cleanPass);
    _persist();
    _safeNotify();
    return true;
  }

  /// تعميم إعادة تسمية دور وظيفي على جميع الحسابات المسجلة والجلسة الحالية
  void renameRoleAcrossAccounts(String oldTitle, String newTitle) {
    final cleanOld = oldTitle.trim();
    final cleanNew = newTitle.trim();
    if (cleanOld.isEmpty || cleanNew.isEmpty || cleanOld == cleanNew) return;
    bool changed = false;
    for (final acc in _registeredAccounts) {
      if (acc['role']?.toString() == cleanOld) {
        acc['role'] = cleanNew;
        changed = true;
      }
    }
    if (_currentUser != null && _currentUser!['role']?.toString() == cleanOld) {
      _currentUser!['role'] = cleanNew;
      changed = true;
    }
    if (_originalAdminUser != null && _originalAdminUser!['role']?.toString() == cleanOld) {
      _originalAdminUser!['role'] = cleanNew;
      changed = true;
    }
    if (changed) {
      _persist();
      _safeNotify();
    }
  }

  /// استعادة حساب المدير الأصلي فوراً بعد الانتهاء من معاينة الصلاحيات
  void restoreAdminAccount() {
    if (_originalAdminUser == null) return;
    _currentUser = Map<String, dynamic>.from(_originalAdminUser!);
    _originalAdminUser = null;
    _isAuthenticated = true;
    _persist();
    _safeNotify();
  }

  static const Map<String, String> routeRequiredPermission = {
    'daily_reservations': 'إدارة الحجوزات اليومية للعملاء',
    'vet_visits': 'إدارة مواعيد الكشوفات والعيادة',
    'visit_detail': 'إدارة مواعيد الكشوفات والعيادة',
    'surgeries': 'إدارة مواعيد الكشوفات والعيادة',
    'examinations_list': 'إدارة مواعيد الكشوفات والعيادة',
    'diseases': 'إدارة مواعيد الكشوفات والعيادة',
    'animal_species': 'إدارة بيانات العملاء والحيوانات',
    'invoices': 'إدارة الفواتير والمدفوعات',
    'debts': 'إدارة الفواتير والمدفوعات',
    'lab_hub': 'عرض وتعديل نتائج التحاليل',
    'lab_reception': 'عرض وتعديل نتائج التحاليل',
    'lab_visits': 'عرض وتعديل نتائج التحاليل',
    'lab_verification': 'عرض وتعديل نتائج التحاليل',
    'lab_results': 'عرض وتعديل نتائج التحاليل',
    'lab_invoices': 'عرض وتعديل نتائج التحاليل',
    'lab_reports': 'عرض وتعديل نتائج التحاليل',
    'lab_devices': 'عرض وتعديل نتائج التحاليل',
    'lab_equipment': 'عرض وتعديل نتائج التحاليل',
    'lab_hl7_viewer': 'عرض وتعديل نتائج التحاليل',
    'lab_qc': 'عرض وتعديل نتائج التحاليل',
    'lab_reagents': 'عرض وتعديل نتائج التحاليل',
    'lab_test_definitions': 'عرض وتعديل نتائج التحاليل',
    'medical_tests': 'عرض وتعديل نتائج التحاليل',
    'lab_kpi': 'عرض وتعديل نتائج التحاليل',
    'lab_branches': 'عرض وتعديل نتائج التحاليل',
    'lab_audit_log': 'عرض وتعديل نتائج التحاليل',
    'create_lab_supply_order': 'عرض وتعديل نتائج التحاليل',
    'receive_lab_supply_order': 'عرض وتعديل نتائج التحاليل',
    'pharmacy_inventory': 'إدارة مخزون الصيدلية',
    'pharmacy_products': 'إدارة مخزون الصيدلية',
    'pharmacy_invoice_detail': 'إدارة مخزون الصيدلية',
    'pharmacy_purchase_orders': 'إدارة مخزون الصيدلية',
    'barcode_scanners': 'إدارة مخزون الصيدلية',
    'create_supply_order': 'إدارة مخزون الصيدلية',
    'receive_supply_order': 'إدارة مخزون الصيدلية',
    'suppliers': 'إدارة الموردين وطلبات الشراء',
    'supplier_detail': 'إدارة الموردين وطلبات الشراء',
    'create_purchase_requisition': 'إدارة الموردين وطلبات الشراء',
    'manager_purchase_approval': 'إدارة الموردين وطلبات الشراء',
    'accountant_purchase_orders': 'إدارة الموردين وطلبات الشراء',
    'receive_purchase_shipment': 'إدارة الموردين وطلبات الشراء',
    'purchase_orders': 'إدارة الموردين وطلبات الشراء',
    'main_warehouse': 'إدارة الموردين وطلبات الشراء',
    'supply_orders': 'إدارة الموردين وطلبات الشراء',
    'dispatch_supply_order': 'إدارة الموردين وطلبات الشراء',
    'accounting_dashboard': 'عرض التقارير المالية',
    'financial_dashboard': 'عرض التقارير المالية',
    'chart_of_accounts': 'عرض التقارير المالية',
    'account_details': 'عرض التقارير المالية',
    'journal_entries': 'عرض التقارير المالية',
    'receipt_vouchers': 'إدارة الفواتير والمدفوعات',
    'payment_vouchers': 'عرض التقارير المالية',
    'expenses': 'عرض التقارير المالية',
    'expenses_accounting': 'عرض التقارير المالية',
    'customers_accounting': 'عرض التقارير المالية',
    'suppliers_accounting': 'عرض التقارير المالية',
    'supplier_ledger': 'عرض التقارير المالية',
    'sales_purchases_accounting': 'عرض التقارير المالية',
    'inventory_accounting': 'عرض التقارير المالية',
    'cost_centers': 'عرض التقارير المالية',
    'fixed_assets': 'عرض التقارير المالية',
    'depreciation': 'عرض التقارير المالية',
    'payroll_accounting': 'عرض التقارير المالية',
    'payroll': 'عرض التقارير المالية',
    'trial_balance': 'عرض التقارير المالية',
    'general_ledger': 'عرض التقارير المالية',
    'income_statement': 'عرض التقارير المالية',
    'balance_sheet': 'عرض التقارير المالية',
    'cash_flow': 'عرض التقارير المالية',
    'financial_reports': 'عرض التقارير المالية',
    'period_closing': 'عرض التقارير المالية',
    'year_end_closing': 'عرض التقارير المالية',
    'audit_trail': 'عرض التقارير المالية',
    'accounting_permissions': 'عرض التقارير المالية',
    'treasury_banks': 'عرض التقارير المالية',
    'clients': 'إدارة بيانات العملاء والحيوانات',
    'vet_clients': 'إدارة بيانات العملاء والحيوانات',
    'animals': 'إدارة بيانات العملاء والحيوانات',
    'client_detail': 'إدارة بيانات العملاء والحيوانات',
    'loyalty_points': 'إدارة بيانات العملاء والحيوانات',
    'subscriptions': 'إدارة بيانات العملاء والحيوانات',
    'client_subscriptions': 'إدارة بيانات العملاء والحيوانات',
    'branches': 'إدارة النظام والموارد البشرية',
    'add_branch': 'إدارة النظام والموارد البشرية',
    'website_settings': 'إدارة النظام والموارد البشرية',
    'job_roles': 'إدارة النظام والموارد البشرية',
    'permissions': 'إدارة النظام والموارد البشرية',
    'work_team_hr': 'إدارة النظام والموارد البشرية',
    'attendance': 'إدارة النظام والموارد البشرية',
    'leave_requests': 'إدارة النظام والموارد البشرية',
    'general_leaves': 'إدارة النظام والموارد البشرية',
  };

  bool hasPermission(String permissionKey, List<Map<String, dynamic>> jobRoles) {
    if (!_isAuthenticated || _currentUser == null) return false;
    final role = currentUserRole;
    if (role == 'مدير فرع' || role == 'مدير النظام') return true;
    if (role == 'عميل' || role.isEmpty) return false;
    final roleEntry = jobRoles.where((r) => r['title'] == role && r['isActive'] != false).firstOrNull;
    if (roleEntry == null) return false;
    final perms = roleEntry['permissions'];
    if (perms is Map) {
      return perms[permissionKey] == true;
    }
    return false;
  }

  /// صلاحية تحصيل الفواتير والمدفوعات — محصورة بالاستقبال (والمحاسب/الإدارة) وليس للطبيب البيطري أو الصيدلي أو دكتور المختبر
  bool canCollectPayments(List<Map<String, dynamic>> jobRoles) {
    if (!_isAuthenticated || _currentUser == null) return false;
    final role = currentUserRole.trim();
    if (role == 'طبيب بيطري' ||
        role == 'صيدلي' ||
        role == 'فني مختبر' ||
        role == 'طبيب مختبر' ||
        role == 'دكتور مختبر') {
      return false;
    }
    return hasPermission('إدارة الفواتير والمدفوعات', jobRoles);
  }

  bool canAccessRoute(String route, List<Map<String, dynamic>> jobRoles) {
    if (!_isAuthenticated || _currentUser == null) return false;
    if (route == 'dashboard' || route == 'main') return true;
    final role = currentUserRole;
    if (role == 'مدير فرع' || role == 'مدير النظام') return true;
    if (role == 'عميل' || role.isEmpty) return false;
    final permKey = routeRequiredPermission[route];
    if (permKey == null) {
      return role == 'مدير فرع' || role == 'مدير النظام';
    }
    return hasPermission(permKey, jobRoles);
  }

  void resetRegisterFields() {
    _selectedType = null;
    _selectedBirthDate = null;
    _obscurePassword = true;
    _obscureConfirmPassword = true;
    _lastError = null;
    _isLoading = false;
    _safeNotify();
  }
}
