import 'package:flutter/material.dart';
import '../core/clinic_identity.dart';
import '../models/accounting_models.dart';
import '../services/accounting_engine.dart';
import '../services/app_storage_service.dart';

class AccountingProvider with ChangeNotifier {
  static const String _storageKey = 'accounting';

  AccountingProvider() {
    _restore();
    _recomputeGroupAccountBalances();
  }

  @override
  void notifyListeners() {
    AppStorageService.instance.scheduleSave(_storageKey, _toJson);
    super.notifyListeners();
  }
  // ──────────────────────────────────────────────────────────────────────────
  // FILTERS STATE
  // ──────────────────────────────────────────────────────────────────────────
  String _selectedBranch = 'الكل';
  String _selectedCostCenter = 'الكل';
  String _selectedPeriod = 'هذا الشهر';
  String _selectedActivity = 'الكل';

  String get selectedBranch => _selectedBranch;
  String get selectedCostCenter => _selectedCostCenter;
  String get selectedPeriod => _selectedPeriod;
  String get selectedActivity => _selectedActivity;

  void setFilterBranch(String branch) {
    _selectedBranch = branch;
    notifyListeners();
  }

  void setFilterCostCenter(String costCenter) {
    _selectedCostCenter = costCenter;
    notifyListeners();
  }

  void setFilterPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  void setFilterActivity(String activity) {
    _selectedActivity = activity;
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // CURRENCY & EXCHANGE RATES (العملات وأسعار الصرف)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Currency> _currencies = [
    Currency(id: 'CUR-SAR', code: 'SAR', nameAr: 'ريال سعودي', nameEn: 'Saudi Riyal', symbol: 'ر.س', decimalPlaces: 2, isBaseCurrency: true, isActive: true),
    Currency(id: 'CUR-USD', code: 'USD', nameAr: 'دولار أمريكي', nameEn: 'US Dollar', symbol: '\$', decimalPlaces: 2, isBaseCurrency: false, isActive: true),
    Currency(id: 'CUR-EUR', code: 'EUR', nameAr: 'يورو', nameEn: 'Euro', symbol: '€', decimalPlaces: 2, isBaseCurrency: false, isActive: true),
    Currency(id: 'CUR-EGP', code: 'EGP', nameAr: 'جنيه مصري', nameEn: 'Egyptian Pound', symbol: 'ج.م', decimalPlaces: 2, isBaseCurrency: false, isActive: true),
    Currency(id: 'CUR-AED', code: 'AED', nameAr: 'درهم إماراتي', nameEn: 'UAE Dirham', symbol: 'د.إ', decimalPlaces: 2, isBaseCurrency: false, isActive: true),
  ];

  final List<ExchangeRate> _exchangeRates = [
    ExchangeRate(id: 'ER-1', fromCurrencyCode: 'USD', toCurrencyCode: 'SAR', rate: 3.75, date: DateTime(2026, 8, 1), source: 'SAMA', createdBy: 'system'),
    ExchangeRate(id: 'ER-2', fromCurrencyCode: 'EUR', toCurrencyCode: 'SAR', rate: 4.05, date: DateTime(2026, 8, 1), source: 'SAMA', createdBy: 'system'),
    ExchangeRate(id: 'ER-3', fromCurrencyCode: 'EGP', toCurrencyCode: 'SAR', rate: 0.075, date: DateTime(2026, 8, 1), source: 'SAMA', createdBy: 'system'),
    ExchangeRate(id: 'ER-4', fromCurrencyCode: 'AED', toCurrencyCode: 'SAR', rate: 1.02, date: DateTime(2026, 8, 1), source: 'SAMA', createdBy: 'system'),
  ];

  List<Currency> get currencies => List.unmodifiable(_currencies);
  List<ExchangeRate> get exchangeRates => List.unmodifiable(_exchangeRates);

  Currency get baseCurrency => _currencies.firstWhere(
        (c) => c.isBaseCurrency,
        orElse: () => _currencies.first,
      );

  Currency? getCurrency(String code) {
    try { return _currencies.firstWhere((c) => c.code == code); } catch (_) { return null; }
  }

  ExchangeRate? getLatestRate(String from, String to, {DateTime? date}) {
    final rates = _exchangeRates.where((r) {
      if (r.fromCurrencyCode != from || r.toCurrencyCode != to || r.rate <= 0) {
        return false;
      }
      if (date != null && r.date.isAfter(date)) return false;
      return true;
    }).toList();
    if (rates.isEmpty) return null;
    rates.sort((a, b) => b.date.compareTo(a.date));
    return rates.first;
  }

  double convertAmount(double amount, String fromCurrency, String toCurrency, {DateTime? date}) {
    if (fromCurrency == toCurrency) return amount;
    final direct = getLatestRate(fromCurrency, toCurrency, date: date);
    if (direct != null) return SafeCast.roundMoney(amount * direct.rate);
    final inverse = getLatestRate(toCurrency, fromCurrency, date: date);
    if (inverse != null && inverse.rate > 0) {
      return SafeCast.roundMoney(amount / inverse.rate);
    }
    final fromSar = fromCurrency == 'SAR'
        ? 1.0
        : getLatestRate(fromCurrency, 'SAR', date: date)?.rate;
    final toSar = toCurrency == 'SAR'
        ? 1.0
        : getLatestRate(toCurrency, 'SAR', date: date)?.rate;
    if (fromSar != null && toSar != null && toSar > 0) {
      return SafeCast.roundMoney((amount * fromSar) / toSar);
    }
    throw Exception('سعر صرف غير متاح: $fromCurrency → $toCurrency');
  }

  void addCurrency(Currency currency) {
    if (_currencies.any((c) => c.code.toUpperCase() == currency.code.toUpperCase())) {
      throw Exception('العملة ${currency.code} مضافة مسبقاً');
    }
    _currencies.add(currency);
    notifyListeners();
  }

  void addExchangeRate(ExchangeRate rate) {
    if (rate.rate <= 0 || !rate.rate.isFinite) {
      throw Exception('سعر الصرف يجب أن يكون رقماً موجباً');
    }
    _exchangeRates.add(rate);
    notifyListeners();
  }

  void updateExchangeRate(String id, double newRate) {
    if (newRate <= 0 || !newRate.isFinite) {
      throw Exception('سعر الصرف الجديد يجب أن يكون أكبر من الصفر');
    }
    final idx = _exchangeRates.indexWhere((r) => r.id == id);
    if (idx != -1) {
      final oldRate = _exchangeRates[idx];
      _exchangeRates[idx] = ExchangeRate(
        id: oldRate.id,
        fromCurrencyCode: oldRate.fromCurrencyCode,
        toCurrencyCode: oldRate.toCurrencyCode,
        rate: newRate,
        date: oldRate.date,
        source: oldRate.source,
        createdBy: oldRate.createdBy,
      );
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 1. CHART OF ACCOUNTS (شجرة وتطبيقات الحسابات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Account> _accounts = [
    // --- 1. الأصول (ASSETS) ---
    Account(id: 'ACC-100', code: '100', nameAr: 'الأصول', nameEn: 'Assets', accountType: AccountType.asset, level: 1, nature: AccountNature.debit, isGroup: true, balance: 1475500.0),
    
    Account(id: 'ACC-110', code: '110', nameAr: 'الأصول المتداولة', nameEn: 'Current Assets', parentId: 'ACC-100', accountType: AccountType.asset, level: 2, nature: AccountNature.debit, isGroup: true, balance: 785500.0),
    Account(id: 'ACC-111', code: '11101', nameAr: 'خزينة الفرع الرئيسي', nameEn: 'Main Branch Cash', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 48500.0),
    Account(id: 'ACC-112', code: '11102', nameAr: 'خزينة الفرع الثاني', nameEn: 'Second Branch Cash', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 22300.0),
    Account(id: 'ACC-113', code: '11103', nameAr: 'خزينة الصيدلية', nameEn: 'Pharmacy Cash', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 15800.0),
    
    Account(id: 'ACC-121', code: '11201', nameAr: 'البنك الأهلي السعودي (SNB)', nameEn: 'SNB Bank', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 185000.0),
    Account(id: 'ACC-122', code: '11202', nameAr: 'مصرف الراجحي', nameEn: 'Al Rajhi Bank', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 320000.0),
    Account(id: 'ACC-123', code: '11203', nameAr: 'بنك الرياض الرئيسي', nameEn: 'Riyad Bank', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 95000.0),
    
    Account(id: 'ACC-130', code: '11301', nameAr: 'العملاء والذمم المدينة', nameEn: 'Accounts Receivable', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 45000.0),
    Account(id: 'ACC-140', code: '11401', nameAr: 'مخزون الأدوية والمستلزمات', nameEn: 'Inventory', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 125000.0),
    Account(id: 'ACC-115', code: '11402', nameAr: 'ضريبة القيمة المضافة المدفوعة (مدخلات)', nameEn: 'Input VAT', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 0.0),
    Account(id: 'ACC-116', code: '11403', nameAr: 'مصروفات مدفوعة مقدماً', nameEn: 'Prepaid Expenses', parentId: 'ACC-110', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 0.0),
    
    // الأصول الثابتة
    Account(id: 'ACC-150', code: '120', nameAr: 'الأصول الثابتة', nameEn: 'Fixed Assets', parentId: 'ACC-100', accountType: AccountType.asset, level: 2, nature: AccountNature.debit, isGroup: true, balance: 690000.0),
    Account(id: 'ACC-151', code: '12101', nameAr: 'أجهزة المختبر البيطري', nameEn: 'Lab Medical Equipment', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 340000.0),
    Account(id: 'ACC-152', code: '12102', nameAr: 'أجهزة ومعدات العيادات والعمليات', nameEn: 'Clinical Equipment', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 180000.0),
    Account(id: 'ACC-153', code: '12103', nameAr: 'سيارات ونقل العيادة المتنقلة', nameEn: 'Vehicles', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 95000.0),
    Account(id: 'ACC-154', code: '12104', nameAr: 'الأثاث والتجهيزات', nameEn: 'Furniture & Fixtures', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 45000.0),
    Account(id: 'ACC-155', code: '12105', nameAr: 'أجهزة الحاسب والأنظمة', nameEn: 'Computers & IT', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.debit, balance: 35000.0),
    Account(id: 'ACC-156', code: '12201', nameAr: 'مجمع إهلاك الأصول الثابتة', nameEn: 'Accumulated Depreciation', parentId: 'ACC-150', accountType: AccountType.asset, level: 3, nature: AccountNature.credit, balance: 75000.0),

    // --- 2. الالتزامات (LIABILITIES) ---
    Account(id: 'ACC-200', code: '200', nameAr: 'الالتزامات', nameEn: 'Liabilities', accountType: AccountType.liability, level: 1, nature: AccountNature.credit, isGroup: true, balance: 186100.0),
    Account(id: 'ACC-210', code: '210', nameAr: 'الموردون والدائنون', nameEn: 'Accounts Payable / Suppliers', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 16000.0),
    Account(id: 'ACC-220', code: '220', nameAr: 'رواتب وأجور مستحقة', nameEn: 'Salaries Payable', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, isGroup: true, balance: 26600.0),
    Account(id: 'ACC-221', code: '221', nameAr: 'صافي رواتب مستحقة للصرف', nameEn: 'Net Salaries Payable', parentId: 'ACC-220', accountType: AccountType.liability, level: 3, nature: AccountNature.credit, balance: 22000.0),
    Account(id: 'ACC-222', code: '222', nameAr: 'استقطاعات التأمينات الاجتماعية', nameEn: 'Social Insurance Deductions', parentId: 'ACC-220', accountType: AccountType.liability, level: 3, nature: AccountNature.credit, balance: 3000.0),
    Account(id: 'ACC-223', code: '223', nameAr: 'خصومات جزاءات وإجازات', nameEn: 'Penalties & Leave Deductions', parentId: 'ACC-220', accountType: AccountType.liability, level: 3, nature: AccountNature.credit, balance: 1600.0),
    Account(id: 'ACC-230', code: '230', nameAr: 'مصروفات مستحقة الدفع', nameEn: 'Accruals Payable', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 8500.0),
    Account(id: 'ACC-240', code: '240', nameAr: 'قروض وتسهيلات بنكية', nameEn: 'Loans Payable', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 120000.0),
    Account(id: 'ACC-250', code: '250', nameAr: 'الضرائب والزكاة المستحقة', nameEn: 'Taxes & Zakat Payable', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 15000.0),
    Account(id: 'ACC-251', code: '251', nameAr: 'ضريبة القيمة المضافة المحصلة (مخرجات)', nameEn: 'Output VAT', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 0.0),
    Account(id: 'ACC-252', code: '252', nameAr: 'إيرادات مؤجلة / غير محققة', nameEn: 'Deferred / Unearned Revenue', parentId: 'ACC-200', accountType: AccountType.liability, level: 2, nature: AccountNature.credit, balance: 0.0),

    // --- 3. حقوق الملكية (EQUITY) ---
    Account(id: 'ACC-300', code: '300', nameAr: 'حقوق الملكية', nameEn: 'Equity', accountType: AccountType.equity, level: 1, nature: AccountNature.credit, isGroup: true, balance: 1146100.0),
    Account(id: 'ACC-310', code: '310', nameAr: 'رأس المال المدفوع', nameEn: 'Capital', parentId: 'ACC-300', accountType: AccountType.equity, level: 2, nature: AccountNature.credit, balance: 996100.0),
    Account(id: 'ACC-320', code: '320', nameAr: 'جاري الشركاء', nameEn: 'Partners Current Account', parentId: 'ACC-300', accountType: AccountType.equity, level: 2, nature: AccountNature.credit, balance: 0.0),
    Account(id: 'ACC-330', code: '330', nameAr: 'الأرباح المحتجزة والمدورة', nameEn: 'Retained Earnings', parentId: 'ACC-300', accountType: AccountType.equity, level: 2, nature: AccountNature.credit, balance: 150000.0),
    Account(id: 'ACC-340', code: '340', nameAr: 'أرباح / خسائر العام الحالي', nameEn: 'Current Year Profit', parentId: 'ACC-300', accountType: AccountType.equity, level: 2, nature: AccountNature.credit, balance: 0.0),

    // --- 4. الإيرادات (REVENUES) ---
    Account(id: 'ACC-400', code: '400', nameAr: 'الإيرادات', nameEn: 'Revenues', accountType: AccountType.revenue, level: 1, nature: AccountNature.credit, isGroup: true, balance: 370000.0),
    Account(id: 'ACC-410', code: '410', nameAr: 'إيرادات العيادات البيطرية', nameEn: 'Clinic Revenues', parentId: 'ACC-400', accountType: AccountType.revenue, level: 2, nature: AccountNature.credit, balance: 145000.0),
    Account(id: 'ACC-420', code: '420', nameAr: 'إيرادات الصيدلية البيطرية', nameEn: 'Pharmacy Revenues', parentId: 'ACC-400', accountType: AccountType.revenue, level: 2, nature: AccountNature.credit, balance: 98000.0),
    Account(id: 'ACC-430', code: '430', nameAr: 'إيرادات المختبر البيطري LIS', nameEn: 'Lab Revenues', parentId: 'ACC-400', accountType: AccountType.revenue, level: 2, nature: AccountNature.credit, balance: 112000.0),
    Account(id: 'ACC-440', code: '440', nameAr: 'إيرادات العمليات الجراحية', nameEn: 'Surgeries Revenues', parentId: 'ACC-400', accountType: AccountType.revenue, level: 2, nature: AccountNature.credit, balance: 0.0),
    Account(id: 'ACC-450', code: '450', nameAr: 'إيرادات أخرى واستشارات', nameEn: 'Other Revenues', parentId: 'ACC-400', accountType: AccountType.revenue, level: 2, nature: AccountNature.credit, balance: 15000.0),

    // --- 5. تكلفة المبيعات (COGS) ---
    Account(id: 'ACC-500', code: '500', nameAr: 'تكلفة المبيعات والخدمات', nameEn: 'Cost of Sales', accountType: AccountType.cogs, level: 1, nature: AccountNature.debit, isGroup: true, balance: 88000.0),
    Account(id: 'ACC-510', code: '510', nameAr: 'تكلفة الأدوية والعلاجات المباعة', nameEn: 'Medicines Cost', parentId: 'ACC-500', accountType: AccountType.cogs, level: 2, nature: AccountNature.debit, balance: 42000.0),
    Account(id: 'ACC-520', code: '520', nameAr: 'تكلفة المحاليل والمستلزمات المخبرية', nameEn: 'Lab Supplies Cost', parentId: 'ACC-500', accountType: AccountType.cogs, level: 2, nature: AccountNature.debit, balance: 28000.0),
    Account(id: 'ACC-530', code: '530', nameAr: 'تكلفة الخدمات والتحصينات البيطرية', nameEn: 'Services Cost', parentId: 'ACC-500', accountType: AccountType.cogs, level: 2, nature: AccountNature.debit, balance: 18000.0),

    // --- 6. المصروفات التشغيلية والإدارية (EXPENSES) ---
    Account(id: 'ACC-600', code: '600', nameAr: 'المصروفات العمومية والإدارية', nameEn: 'Operating Expenses', accountType: AccountType.expense, level: 1, nature: AccountNature.debit, isGroup: true, balance: 137600.0),
    Account(id: 'ACC-610', code: '610', nameAr: 'رواتب وأجور ومستحقات الموظفين', nameEn: 'Salaries Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, isGroup: true, balance: 85000.0),
    Account(id: 'ACC-611', code: '611', nameAr: 'الرواتب الأساسية', nameEn: 'Basic Salaries', parentId: 'ACC-610', accountType: AccountType.expense, level: 3, nature: AccountNature.debit, balance: 55000.0),
    Account(id: 'ACC-612', code: '612', nameAr: 'بدلات السكن والنقل', nameEn: 'Housing & Transport Allowances', parentId: 'ACC-610', accountType: AccountType.expense, level: 3, nature: AccountNature.debit, balance: 18000.0),
    Account(id: 'ACC-613', code: '613', nameAr: 'ساعات العمل الإضافية', nameEn: 'Overtime', parentId: 'ACC-610', accountType: AccountType.expense, level: 3, nature: AccountNature.debit, balance: 5000.0),
    Account(id: 'ACC-614', code: '614', nameAr: 'المكافآت والحوافز', nameEn: 'Bonuses & Incentives', parentId: 'ACC-610', accountType: AccountType.expense, level: 3, nature: AccountNature.debit, balance: 7000.0),
    Account(id: 'ACC-620', code: '620', nameAr: 'إيجارات المقرات والأفرع', nameEn: 'Rent Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 15000.0),
    Account(id: 'ACC-630', code: '630', nameAr: 'كهرباء ومياه وغاز', nameEn: 'Utilities Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 2500.0),
    Account(id: 'ACC-640', code: '640', nameAr: 'صيانة ومعايرة الأجهزة والعيادة', nameEn: 'Maintenance Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 1200.0),
    Account(id: 'ACC-650', code: '650', nameAr: 'دعاية وتعديل وتسويق إلكتروني', nameEn: 'Marketing Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 3500.0),
    Account(id: 'ACC-660', code: '660', nameAr: 'اتصالات وإنترنت ورسائل SMS', nameEn: 'Communications Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 1400.0),
    Account(id: 'ACC-670', code: '670', nameAr: 'مصروف إهلاك الأصول الثابتة', nameEn: 'Depreciation Expense', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 12500.0),
    Account(id: 'ACC-680', code: '680', nameAr: 'مصروفات عمومية وإدارية أخرى', nameEn: 'Admin Expenses', parentId: 'ACC-600', accountType: AccountType.expense, level: 2, nature: AccountNature.debit, balance: 16500.0),
  ];

  List<Account> get accounts => List.unmodifiable(_accounts);

  Account? getAccountById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Account? getAccountByCode(String code) {
    try {
      return _accounts.firstWhere((a) => a.code == code);
    } catch (_) {
      return null;
    }
  }

  static const Set<String> _protectedCoreCodes = {
    '100', '110', '120', '200', '220', '300', '400', '500', '600', '610',
    '11101', '11201', '11301', '11401', '11402', '11403', '12201',
    '210', '250', '251', '252', '310', '330', '340',
    '410', '420', '430', '440', '450', '510', '520', '530', '670',
  };

  void addAccount(Account newAcc) {
    final cleanCode = newAcc.code.trim();
    if (cleanCode.isEmpty || newAcc.nameAr.trim().isEmpty) {
      throw Exception('كود واسم الحساب مطلوبان');
    }
    if (_accounts.any((a) => a.id == newAcc.id || a.code == cleanCode)) {
      throw Exception('يوجد حساب مسجل مسبقاً بنفس المعرف أو الكود ($cleanCode)');
    }
    if (newAcc.parentId != null && !_accounts.any((a) => a.id == newAcc.parentId)) {
      throw Exception('الحساب الرئيسي المحدد غير موجود');
    }
    _accounts.add(newAcc);
    _recomputeGroupAccountBalances();
    notifyListeners();
  }

  void toggleAccountStatus(String id) {
    final idx = _accounts.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _accounts[idx].isActive = !_accounts[idx].isActive;
      notifyListeners();
    }
  }

  void deleteAccount(String id) {
    final idx = _accounts.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final acc = _accounts[idx];
    if (_protectedCoreCodes.contains(acc.code) || acc.isGroup) {
      throw Exception('لا يمكن حذف الحسابات الرئيسية أو الأساسية بالنظام');
    }
    if (_accounts.any((a) => a.parentId == id)) {
      throw Exception('لا يمكن حذف حساب يحتوي على حسابات فرعية');
    }
    if (acc.balance.abs() >= 0.01) {
      throw Exception('لا يمكن حذف حساب برصيد غير صفري');
    }
    final isUsedInJe = _journalEntries.any((je) =>
        je.lines.any((l) => l.accountId == id || l.accountCode == acc.code));
    if (isUsedInJe) {
      throw Exception('لا يمكن حذف حساب مرتبط بقيود محاسبية');
    }
    _accounts.removeAt(idx);
    _recomputeGroupAccountBalances();
    notifyListeners();
  }

  void _recomputeGroupAccountBalances() {
    final levels = _accounts.where((a) => a.isGroup).map((a) => a.level).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    for (final lvl in levels) {
      for (final group in _accounts) {
        if (!group.isGroup || group.level != lvl) continue;
        final children = _accounts.where((c) => c.parentId == group.id);
        double total = 0.0;
        for (final c in children) {
          total += (c.nature == group.nature) ? c.balance : -c.balance;
        }
        group.balance = SafeCast.roundMoney(total);
      }
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 2. JOURNAL ENTRIES STATE (القيود اليومية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<JournalEntry> _journalEntries = [
    JournalEntry(
      id: 'JE-1001',
      entryNumber: 'JE-2026-001',
      date: DateTime(2026, 8, 20),
      statement: 'إثبات مصروف فاتورة كهرباء ومياه الفرع الرئيسي',
      source: EntrySource.purchases,
      status: EntryStatus.posted,
      createdBy: 'المحاسب أحمد علي',
      approvedBy: 'مدير الحسابات',
      postedBy: 'مدير الحسابات',
      branch: 'الفرع الرئيسي',
      lines: [
        JournalEntryLine(accountId: 'ACC-630', accountCode: '630', accountName: 'كهرباء ومياه وغاز', debit: 2500.0, credit: 0.0, notes: 'سداد الكهرباء والمياه'),
        JournalEntryLine(accountId: 'ACC-121', accountCode: '11201', accountName: 'البنك الأهلي السعودي (SNB)', debit: 0.0, credit: 2500.0, notes: 'خصم من حساب البنك الأهلي'),
      ],
    ),
    JournalEntry(
      id: 'JE-1002',
      entryNumber: 'JE-2026-002',
      date: DateTime(2026, 8, 22),
      statement: 'صيانة ومعايرة جهاز CBC البيطري بالمختبر',
      source: EntrySource.purchases,
      status: EntryStatus.posted,
      createdBy: 'المحاسب أحمد علي',
      approvedBy: 'مدير الحسابات',
      postedBy: 'مدير الحسابات',
      branch: 'المعمل المركزي',
      lines: [
        JournalEntryLine(accountId: 'ACC-640', accountCode: '640', accountName: 'صيانة ومعايرة الأجهزة والعيادة', debit: 1200.0, credit: 0.0, notes: 'صيانة جهاز المختبر'),
        JournalEntryLine(accountId: 'ACC-122', accountCode: '11202', accountName: 'مصرف الراجحي', debit: 0.0, credit: 1200.0, notes: 'خصم من مصرف الراجحي'),
      ],
    ),
    JournalEntry(
      id: 'JE-1003',
      entryNumber: 'JE-2026-003',
      date: DateTime(2026, 8, 25),
      statement: 'سداد إيجار مقر الفرع الثاني (مقدم)',
      source: EntrySource.purchases,
      status: EntryStatus.posted,
      createdBy: 'المحاسب أحمد علي',
      approvedBy: 'مدير الحسابات',
      postedBy: 'مدير الحسابات',
      branch: 'فرع حي الصناعية',
      lines: [
        JournalEntryLine(accountId: 'ACC-620', accountCode: '620', accountName: 'إيجارات المقرات والأفرع', debit: 15000.0, credit: 0.0, notes: 'إيجار الفرع الثاني'),
        JournalEntryLine(accountId: 'ACC-123', accountCode: '11203', accountName: 'بنك الرياض الرئيسي', debit: 0.0, credit: 15000.0, notes: 'خصم من بنك الرياض'),
      ],
    ),
    JournalEntry(
      id: 'JE-1004',
      entryNumber: 'JE-2026-004',
      date: DateTime(2026, 8, 26),
      statement: 'قيد مبيعات وتحصيلات خدمات المختبر البيطري والعيادة',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: 'النظام الآلي',
      approvedBy: 'المدير المالي',
      postedBy: 'المدير المالي',
      branch: 'الفرع الرئيسي',
      lines: [
        JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة الفرع الرئيسي', debit: 12500.0, credit: 0.0, notes: 'تحصيل نقدي عيادات ومختبر'),
        JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيرادات العيادات البيطرية', debit: 0.0, credit: 7500.0, notes: 'إيراد كشوفات بيطرية'),
        JournalEntryLine(accountId: 'ACC-430', accountCode: '430', accountName: 'إيرادات المختبر البيطري LIS', debit: 0.0, credit: 5000.0, notes: 'إيراد فحوصات صقر ومواشي'),
      ],
    ),
    JournalEntry(
      id: 'JE-1005',
      entryNumber: 'JE-2026-005',
      date: DateTime(2026, 8, 28),
      statement: 'قيد قيد مسودة للاستشارات التخصصية بانتظار الاعتماد',
      source: EntrySource.manual,
      status: EntryStatus.pendingApproval,
      createdBy: 'محاسب الفرع',
      branch: 'فرع حي الصناعية',
      lines: [
        JournalEntryLine(accountId: 'ACC-130', accountCode: '11301', accountName: 'العملاء والذمم المدينة', debit: 4500.0, credit: 0.0, notes: 'استشارة المزرعة الذهبية'),
        JournalEntryLine(accountId: 'ACC-450', accountCode: '450', accountName: 'إيرادات أخرى واستشارات', debit: 0.0, credit: 4500.0, notes: 'إيراد استشارات بيطرية'),
      ],
    ),
  ];

  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);

  bool isPeriodClosed(DateTime date) {
    return _periods.any((p) => p.status == PeriodStatus.closed && p.contains(date));
  }

  void validateOperationalPosting(Set<String> accountCodes) {
    if (accountCodes.isEmpty) return;
    if (isPeriodClosed(DateTime.now())) {
      throw Exception('الفترة المحاسبية الحالية مقفلة');
    }
    for (final code in accountCodes) {
      final account = getAccountByCode(code);
      if (account == null || !account.isActive || account.isGroup) {
        throw Exception('الحساب المحاسبي $code غير متاح للترحيل');
      }
    }
  }

  void addJournalEntry(JournalEntry entry) {
    if (!AccountingEngine.validateJournalEntry(entry, accounts: _accounts)) {
      throw Exception('لا يمكن إضافة قيد غير متوازن أو يستهدف حساباً تجميعياً/معطلاً');
    }
    if (isPeriodClosed(entry.date)) {
      throw Exception('لا يمكن إضافة أو تعديل قيد في فترة مالية مقفلة (${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')})');
    }
    _journalEntries.insert(0, entry);
    if (entry.status == EntryStatus.posted) {
      _applyJournalEntryToAccounts(entry);
    }
    notifyListeners();
  }

  void approveJournalEntry(String id, String approvedByUserId) {
    final idx = _journalEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final entry = _journalEntries[idx];
      if (entry.status != EntryStatus.draft && entry.status != EntryStatus.pendingApproval) {
        throw Exception('يمكن اعتماد القيود في حالة مسودة أو قيد المراجعة فقط');
      }
      if (isPeriodClosed(entry.date)) {
        throw Exception('لا يمكن اعتماد قيد في فترة مالية مقفلة (${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')})');
      }
      entry.status = EntryStatus.approved;
      entry.approvedBy = approvedByUserId;
      notifyListeners();
    }
  }

  void postJournalEntry(String id, String postedByUserId) {
    final idx = _journalEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final entry = _journalEntries[idx];
      if (entry.status == EntryStatus.posted) return;
      if (entry.status == EntryStatus.cancelled) {
        throw Exception('لا يمكن ترحيل قيد ملغي');
      }
      if (!AccountingEngine.validateJournalEntry(entry, accounts: _accounts)) {
        throw Exception('لا يمكن ترحيل قيد غير متوازن أو يستهدف حساباً تجميعياً/معطلاً');
      }
      if (isPeriodClosed(entry.date)) {
        throw Exception('لا يمكن ترحيل قيد في فترة مالية مقفلة (${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')})');
      }
      entry.status = EntryStatus.posted;
      entry.postedBy = postedByUserId;
      _applyJournalEntryToAccounts(entry);
      notifyListeners();
    }
  }

  bool isJournalEntryReversed(String entryNumber) {
    final reversalNumber = 'JE-REV-$entryNumber';
    final legacyStatement = RegExp('عكس القيد رقم ${RegExp.escape(entryNumber)}(?=[^A-Za-z0-9_-]|\$)');
    return _journalEntries.any((e) =>
        e.status == EntryStatus.posted &&
        (e.entryNumber == reversalNumber || legacyStatement.hasMatch(e.statement)));
  }

  void reverseJournalEntry(String id, String userId, String reason) {
    final idx = _journalEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final original = _journalEntries[idx];
      if (original.status == EntryStatus.cancelled) return;
      if (isJournalEntryReversed(original.entryNumber)) {
        throw Exception('تم عكس القيد رقم ${original.entryNumber} مسبقاً ولا يمكن عكسه مرة أخرى');
      }
      if (isPeriodClosed(original.date)) {
        throw Exception('لا يمكن عكس قيد داخل فترة مالية مقفلة (${original.date.year}-${original.date.month.toString().padLeft(2, '0')})');
      }
      if (original.status != EntryStatus.posted) {
        _journalEntries[idx].status = EntryStatus.cancelled;
        notifyListeners();
        return;
      }
      final rev = AccountingEngine.createReverseEntry(
        originalEntry: original,
        reversedByUserId: userId,
        reason: reason,
      );
      if (isPeriodClosed(rev.date)) {
        throw Exception('لا يمكن تسجيل القيد العكسي في فترة مالية مقفلة');
      }
      // نبقي القيد الأصلي بحالة posted للحفاظ على سلامة كشف الحساب والأستاذ العام
      // لأن القيد العكسي المرحّل يلغي أثره المحاسبي بالكامل
      addJournalEntry(rev);
    }
  }

  void _applyJournalEntryToAccounts(JournalEntry entry) {
    for (var line in entry.lines) {
      final accIdx = _accounts.indexWhere((a) => a.id == line.accountId || a.code == line.accountCode);
      if (accIdx == -1) {
        throw Exception('الحساب المحاسبي (${line.accountCode}) غير موجود في دليل الحسابات');
      }
      final acc = _accounts[accIdx];
      if (acc.nature == AccountNature.debit) {
        _accounts[accIdx].balance = SafeCast.roundMoney(_accounts[accIdx].balance + (line.debit - line.credit));
      } else {
        _accounts[accIdx].balance = SafeCast.roundMoney(_accounts[accIdx].balance + (line.credit - line.debit));
      }
      if (line.amountFC != null && line.currencyCode != null && line.currencyCode != 'SAR') {
        final fcDelta = line.debit > 0 ? line.amountFC! : -line.amountFC!;
        _accounts[accIdx].balanceFC = SafeCast.roundMoney(
          _accounts[accIdx].balanceFC + (acc.nature == AccountNature.debit ? fcDelta : -fcDelta),
        );
      }
    }
    _recomputeGroupAccountBalances();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 3. VOUCHERS (سندات القبض والصرف)
  // ──────────────────────────────────────────────────────────────────────────
  final List<FinancialVoucher> _vouchers = [
    FinancialVoucher(
      id: 'VOU-REC-101',
      voucherNumber: 'REC-2026-001',
      type: VoucherType.receipt,
      partyName: 'الشيخ منصور بن فهد آل سعود',
      partyType: 'عميل VIP',
      amount: 15000.0,
      paymentMethod: 'تحويل بنكي',
      accountUsed: 'البنك الأهلي السعودي (SNB)',
      accountId: 'ACC-121',
      date: DateTime(2026, 8, 24),
      statement: 'تحصيل من حساب العميل لصالح خدمات العيادة والمزرعة',
      createdBy: 'موظف الاستقبال',
    ),
    FinancialVoucher(
      id: 'VOU-PAY-201',
      voucherNumber: 'PAY-2026-001',
      type: VoucherType.payment,
      partyName: 'شركة الفارابي للأدوية والكيماويات',
      partyType: 'مورد',
      amount: 8000.0,
      paymentMethod: 'خزينة',
      accountUsed: 'خزينة الفرع الرئيسي',
      accountId: 'ACC-111',
      date: DateTime(2026, 8, 25),
      statement: 'دفعة سداد من فاتورة شراء الأدوية البيطرية',
      createdBy: 'أمين الخزينة',
    ),
  ];

  List<FinancialVoucher> get vouchers => List.unmodifiable(_vouchers);

  Account _firstLeafAccount() {
    return _accounts.firstWhere((a) => !a.isGroup && a.isActive, orElse: () => _accounts.first);
  }

  Account _resolvePartyAccount(String partyType, {required bool isReceipt}) {
    final p = partyType.trim();
    if (p.contains('مورد')) {
      return getAccountByCode('210') ?? _firstLeafAccount();
    }
    if (p.contains('موظف')) {
      return getAccountByCode('221') ?? _firstLeafAccount();
    }
    if (p.contains('مصروف')) {
      return getAccountByCode('680') ?? _firstLeafAccount();
    }
    if (p.contains('إيراد') || p.contains('نقدي')) {
      return getAccountByCode('450') ?? _firstLeafAccount();
    }
    if (isReceipt) {
      return getAccountByCode('11301') ?? _firstLeafAccount();
    }
    return getAccountByCode('210') ?? _firstLeafAccount();
  }

  void addVoucher(FinancialVoucher voucher) {
    if (voucher.amount <= 0) {
      throw Exception('مبلغ السند يجب أن يكون أكبر من الصفر');
    }
    final matchedAcc = _accounts.firstWhere(
      (a) => a.id == voucher.accountId || a.nameAr == voucher.accountUsed,
      orElse: () => resolveCashOrBankAccount(voucher.accountUsed),
    );
    final partyAcc = _resolvePartyAccount(
      voucher.partyType,
      isReceipt: voucher.type == VoucherType.receipt,
    );

    final je = voucher.type == VoucherType.receipt
        ? AccountingEngine.createReceiptVoucherEntry(
            voucherNumber: voucher.voucherNumber,
            cashOrBankAccountId: matchedAcc.id,
            cashOrBankAccountCode: matchedAcc.code,
            cashOrBankAccountName: matchedAcc.nameAr,
            partyAccountId: partyAcc.id,
            partyAccountCode: partyAcc.code,
            partyAccountName: '${partyAcc.nameAr} - ${voucher.partyName}',
            amount: voucher.amount,
            statement: voucher.statement,
            createdBy: voucher.createdBy,
            branch: voucher.branch,
            date: voucher.date,
          )
        : AccountingEngine.createPaymentVoucherEntry(
            voucherNumber: voucher.voucherNumber,
            partyAccountId: partyAcc.id,
            partyAccountCode: partyAcc.code,
            partyAccountName: '${partyAcc.nameAr} - ${voucher.partyName}',
            cashOrBankAccountId: matchedAcc.id,
            cashOrBankAccountCode: matchedAcc.code,
            cashOrBankAccountName: matchedAcc.nameAr,
            amount: voucher.amount,
            statement: voucher.statement,
            createdBy: voucher.createdBy,
            branch: voucher.branch,
            date: voucher.date,
          );

    addJournalEntry(je);
    _vouchers.insert(
      0,
      FinancialVoucher(
        id: voucher.id,
        voucherNumber: voucher.voucherNumber,
        type: voucher.type,
        partyName: voucher.partyName,
        partyType: voucher.partyType,
        amount: voucher.amount,
        paymentMethod: voucher.paymentMethod,
        accountUsed: voucher.accountUsed,
        accountId: voucher.accountId,
        date: voucher.date,
        statement: voucher.statement,
        referenceInvoiceId: voucher.referenceInvoiceId,
        journalEntryId: je.id,
        status: voucher.status,
        branch: voucher.branch,
        createdBy: voucher.createdBy,
        currencyCode: voucher.currencyCode,
        amountFC: voucher.amountFC,
        exchangeRate: voucher.exchangeRate,
        checkNumber: voucher.checkNumber,
        checkDate: voucher.checkDate,
        checkBank: voucher.checkBank,
        analyticDistribution: voucher.analyticDistribution,
      ),
    );
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PAYROLL ACCOUNTING INTEGRATION (محاسبة الرواتب)
  // ──────────────────────────────────────────────────────────────────────────

  /// Creates and posts a payroll journal entry from HR payroll data
  /// This integrates HR payroll with Accounting module
  void createPayrollJournalEntry({
    required String periodName,
    required List<Map<String, dynamic>> payrollItems,
    required String branch,
    String? costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
    String? paidFromAccount,
    DateTime? entryDate,
  }) {
    final cleanPeriod = periodName.trim();
    final cleanBranch = branch.trim();
    if (_journalEntries.any((e) =>
        e.source == EntrySource.payroll &&
        e.status != EntryStatus.cancelled &&
        e.statement.contains('فترة $cleanPeriod') &&
        e.statement.contains('مسير رواتب') &&
        e.branch.trim() == cleanBranch)) {
      throw Exception('تم ترحيل قيد مسير رواتب فترة $cleanPeriod ($cleanBranch) مسبقاً');
    }

    double totalBasicSalary = 0.0;
    double totalAllowances = 0.0;
    double totalOvertime = 0.0;
    double totalBonus = 0.0;
    double totalSocialInsurance = 0.0;
    double totalDeductions = 0.0;
    double totalNetSalary = 0.0;

    for (var item in payrollItems) {
      totalBasicSalary += SafeCast.toDouble(item['basicSalary']);
      totalAllowances += SafeCast.toDouble(item['allowances']);
      totalOvertime += SafeCast.toDouble(item['overtime']);
      totalBonus += SafeCast.toDouble(item['bonus']);
      totalSocialInsurance += SafeCast.toDouble(item['socialInsurance'] ?? item['gosi']);
      totalDeductions += SafeCast.toDouble(item['deductions']);
      totalNetSalary += SafeCast.toDouble(item['netSalary']);
    }

    // ضمان توازن قيد الاستحقاق إذا تم تصفير netSalary بسبب خصومات تتجاوز الراتب
    final grossDebits = SafeCast.roundMoney(totalBasicSalary + totalAllowances + totalOvertime + totalBonus);
    final rawCredits = SafeCast.roundMoney(totalSocialInsurance + totalDeductions + totalNetSalary);
    if ((grossDebits - rawCredits).abs() >= 0.01 && grossDebits > 0) {
      final adjustedDed = SafeCast.roundMoney((grossDebits - totalSocialInsurance - totalNetSalary).clamp(0.0, grossDebits));
      totalDeductions = adjustedDed;
    }

    final lines = <JournalEntryLine>[
      if (totalBasicSalary > 0)
        JournalEntryLine(
          accountId: 'ACC-611',
          accountCode: '611',
          accountName: 'الرواتب الأساسية',
          debit: SafeCast.roundMoney(totalBasicSalary),
          credit: 0.0,
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'الرواتب الأساسية - $cleanPeriod',
        ),
      if (totalAllowances > 0)
        JournalEntryLine(
          accountId: 'ACC-612',
          accountCode: '612',
          accountName: 'بدلات السكن والنقل',
          debit: SafeCast.roundMoney(totalAllowances),
          credit: 0.0,
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'البدلات - $cleanPeriod',
        ),
      if (totalOvertime > 0)
        JournalEntryLine(
          accountId: 'ACC-613',
          accountCode: '613',
          accountName: 'ساعات العمل الإضافية',
          debit: SafeCast.roundMoney(totalOvertime),
          credit: 0.0,
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'الإضافي - $cleanPeriod',
        ),
      if (totalBonus > 0)
        JournalEntryLine(
          accountId: 'ACC-614',
          accountCode: '614',
          accountName: 'المكافآت والحوافز',
          debit: SafeCast.roundMoney(totalBonus),
          credit: 0.0,
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'المكافآت والحوافز - $cleanPeriod',
        ),
      if (totalSocialInsurance > 0)
        JournalEntryLine(
          accountId: 'ACC-222',
          accountCode: '222',
          accountName: 'استقطاعات التأمينات الاجتماعية',
          debit: 0.0,
          credit: SafeCast.roundMoney(totalSocialInsurance),
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'استقطاعات التأمينات الاجتماعية - $cleanPeriod',
        ),
      if (totalDeductions > 0)
        JournalEntryLine(
          accountId: 'ACC-223',
          accountCode: '223',
          accountName: 'خصومات جزاءات وإجازات',
          debit: 0.0,
          credit: SafeCast.roundMoney(totalDeductions),
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'الخصومات والجزاءات - $cleanPeriod',
        ),
      if (totalNetSalary > 0)
        JournalEntryLine(
          accountId: 'ACC-221',
          accountCode: '221',
          accountName: 'صافي رواتب مستحقة للصرف',
          debit: 0.0,
          credit: SafeCast.roundMoney(totalNetSalary),
          costCenterId: costCenter,
          analyticDistribution: analyticDistribution,
          notes: 'صافي رواتب مستحقة - $cleanPeriod',
        ),
    ];

    final effectiveDate = entryDate ?? DateTime.now();
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-PAY'),
      entryNumber: UniqueIdGenerator.next('JE-PAY'),
      date: effectiveDate,
      statement: 'قيد مسير رواتب فترة $cleanPeriod ($cleanBranch) - صافي المستحق: ${totalNetSalary.toStringAsFixed(2)}',
      source: EntrySource.payroll,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: cleanBranch,
      costCenter: costCenter,
      lines: lines,
    );

    addJournalEntry(je);

    // إذا تم الصرف النقدي/البنكي فوراً، نرحّل قيد سداد الرواتب (من ح/ 221 إلى ح/ الخزينة أو البنك)
    if (paidFromAccount != null && paidFromAccount.trim().isNotEmpty && totalNetSalary > 0) {
      final cashAcc = resolveCashOrBankAccount(paidFromAccount);
      final payJe = JournalEntry(
        id: UniqueIdGenerator.next('JE-PAY-CASH'),
        entryNumber: UniqueIdGenerator.next('JE-PAY-CASH'),
        date: effectiveDate,
        statement: 'صرف نقدي/بنكي لمسير رواتب فترة $cleanPeriod ($cleanBranch) من $paidFromAccount',
        source: EntrySource.payroll,
        status: EntryStatus.posted,
        createdBy: createdBy,
        approvedBy: createdBy,
        postedBy: createdBy,
        branch: cleanBranch,
        costCenter: costCenter,
        lines: [
          JournalEntryLine(
            accountId: 'ACC-221',
            accountCode: '221',
            accountName: 'صافي رواتب مستحقة للصرف',
            debit: SafeCast.roundMoney(totalNetSalary),
            credit: 0.0,
            costCenterId: costCenter,
            notes: 'إقفال مستحق الرواتب عند الصرف - $cleanPeriod',
          ),
          JournalEntryLine(
            accountId: cashAcc.id,
            accountCode: cashAcc.code,
            accountName: cashAcc.nameAr,
            debit: 0.0,
            credit: SafeCast.roundMoney(totalNetSalary),
            costCenterId: costCenter,
            notes: 'صرف رواتب فترة $cleanPeriod من $paidFromAccount',
          ),
        ],
      );
      addJournalEntry(payJe);
    }
  }

  /// Creates payroll journal entry for a single employee
  void createEmployeePayrollJournalEntry({
    required String periodName,
    required Map<String, dynamic> payrollItem,
    required String branch,
    String? costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
  }) {
    final double basicSalary = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['basicSalary']).clamp(0.0, double.infinity));
    final double allowances = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['allowances']).clamp(0.0, double.infinity));
    final double overtime = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['overtime']).clamp(0.0, double.infinity));
    final double bonus = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['bonus']).clamp(0.0, double.infinity));
    final double grossSalary = SafeCast.roundMoney(basicSalary + allowances + overtime + bonus);
    final double rawGosi = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['socialInsurance'] ?? payrollItem['gosi']).clamp(0.0, double.infinity));
    final double rawDeductions = SafeCast.roundMoney(SafeCast.toDouble(payrollItem['deductions']).clamp(0.0, double.infinity));
    final double socialInsurance = SafeCast.roundMoney(rawGosi.clamp(0.0, grossSalary));
    final double deductions = SafeCast.roundMoney(rawDeductions.clamp(0.0, (grossSalary - socialInsurance).clamp(0.0, double.infinity)));
    final double netSalary = SafeCast.roundMoney((grossSalary - socialInsurance - deductions).clamp(0.0, double.infinity));
    final String empName = (payrollItem['empName'] ?? 'موظف').toString();
    final String empId = (payrollItem['empId'] ?? '').toString();
    final cleanPeriod = periodName.trim();
    final refTag = empId.isNotEmpty ? empId : empName;

    if (_journalEntries.any((e) =>
        e.source == EntrySource.payroll &&
        e.status != EntryStatus.cancelled &&
        e.statement.contains(cleanPeriod) &&
        e.statement.contains(refTag))) {
      throw Exception('تم ترحيل قيد راتب $empName لفترة $cleanPeriod مسبقاً');
    }

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-PAY-EMP'),
      entryNumber: UniqueIdGenerator.next('JE-PAY'),
      date: DateTime.now(),
      statement: 'قيد راتب $empName ($refTag) - فترة $cleanPeriod - صافي: ${netSalary.toStringAsFixed(2)}',
      source: EntrySource.payroll,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        if (basicSalary > 0)
          JournalEntryLine(
            accountId: 'ACC-611',
            accountCode: '611',
            accountName: 'الرواتب الأساسية - $empName',
            debit: SafeCast.roundMoney(basicSalary),
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'راتب أساسي ($refTag)',
          ),
        if (allowances > 0)
          JournalEntryLine(
            accountId: 'ACC-612',
            accountCode: '612',
            accountName: 'بدلات السكن والنقل - $empName',
            debit: SafeCast.roundMoney(allowances),
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'بدلات ($refTag)',
          ),
        if (overtime > 0)
          JournalEntryLine(
            accountId: 'ACC-613',
            accountCode: '613',
            accountName: 'ساعات العمل الإضافية - $empName',
            debit: SafeCast.roundMoney(overtime),
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'إضافي ($refTag)',
          ),
        if (bonus > 0)
          JournalEntryLine(
            accountId: 'ACC-614',
            accountCode: '614',
            accountName: 'المكافآت والحوافز - $empName',
            debit: SafeCast.roundMoney(bonus),
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'مكافآت ($refTag)',
          ),
        if (socialInsurance > 0)
          JournalEntryLine(
            accountId: 'ACC-222',
            accountCode: '222',
            accountName: 'استقطاعات التأمينات الاجتماعية - $empName',
            debit: 0.0,
            credit: SafeCast.roundMoney(socialInsurance),
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'تأمينات اجتماعية ($refTag)',
          ),
        if (deductions > 0)
          JournalEntryLine(
            accountId: 'ACC-223',
            accountCode: '223',
            accountName: 'خصومات جزاءات وإجازات - $empName',
            debit: 0.0,
            credit: SafeCast.roundMoney(deductions),
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'خصومات ($refTag)',
          ),
        if (netSalary > 0)
          JournalEntryLine(
            accountId: 'ACC-221',
            accountCode: '221',
            accountName: 'صافي مستحقات - $empName',
            debit: 0.0,
            credit: SafeCast.roundMoney(netSalary),
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'صافي مستحق ($refTag)',
          ),
      ],
    );

    addJournalEntry(je);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 4. COST CENTERS (مراكز التكلفة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<CostCenterModel> _costCenters = [
    CostCenterModel(id: 'CC-10', code: 'CC-100', nameAr: 'الإدارة العامة والخدمات المشتركة', nameEn: 'General Admin', level: 1, isGroup: true, totalRevenue: 0.0, totalExpenses: 25000.0),
    CostCenterModel(id: 'CC-20', code: 'CC-200', nameAr: 'الفرع الرئيسي - حفر الباطن', nameEn: 'Main Branch', level: 1, isGroup: true, totalRevenue: 285000.0, totalCogs: 65000.0, totalExpenses: 45000.0),
    CostCenterModel(id: 'CC-21', code: 'CC-201', nameAr: 'قسم العيادات البيطرية', nameEn: 'Clinics Dept', parentId: 'CC-20', level: 2, totalRevenue: 145000.0, totalCogs: 18000.0, totalExpenses: 20000.0),
    CostCenterModel(id: 'CC-22', code: 'CC-202', nameAr: 'الصيدلية المركزية', nameEn: 'Pharmacy Dept', parentId: 'CC-20', level: 2, totalRevenue: 98000.0, totalCogs: 42000.0, totalExpenses: 15000.0),
    CostCenterModel(id: 'CC-23', code: 'CC-203', nameAr: 'المختبر البيطري LIS Hub', nameEn: 'Lab Dept', parentId: 'CC-20', level: 2, totalRevenue: 112000.0, totalCogs: 28000.0, totalExpenses: 12000.0),
    CostCenterModel(id: 'CC-30', code: 'CC-300', nameAr: 'فرع حي الصناعية', nameEn: 'Second Branch', level: 1, isGroup: true, totalRevenue: 85000.0, totalCogs: 23000.0, totalExpenses: 28000.0),
  ];

  List<CostCenterModel> get costCenters => List.unmodifiable(_costCenters);

  // ──────────────────────────────────────────────────────────────────────────
  // 5. FIXED ASSET & DEPRECIATION (الأصول الثابتة والإهلاك)
  // ──────────────────────────────────────────────────────────────────────────
  final List<FixedAssetModel> _fixedAssets = [
    FixedAssetModel(
      id: 'FA-101',
      assetNumber: 'AST-MED-01',
      name: 'جهاز التحليل الكيميائي الآلي البيطري (VET-Chem Analyzer)',
      category: 'أجهزة طبية',
      purchaseDate: DateTime(2025, 1, 15),
      cost: 150000.0,
      usefulLifeYears: 5,
      salvageValue: 10000.0,
      assetAccountId: 'ACC-151',
      accumDeprecAccountId: 'ACC-156',
      deprecExpenseAccountId: 'ACC-670',
      branch: 'الفرع الرئيسي',
      costCenter: 'المختبر البيطري LIS Hub',
      accumulatedDepreciation: 35000.0,
    ),
    FixedAssetModel(
      id: 'FA-102',
      assetNumber: 'AST-MED-02',
      name: 'جهاز صورة الدم الكاملة CBC المستورد',
      category: 'أجهزة طبية',
      purchaseDate: DateTime(2025, 3, 10),
      cost: 110000.0,
      usefulLifeYears: 5,
      salvageValue: 5000.0,
      assetAccountId: 'ACC-151',
      accumDeprecAccountId: 'ACC-156',
      deprecExpenseAccountId: 'ACC-670',
      branch: 'الفرع الرئيسي',
      costCenter: 'المختبر البيطري LIS Hub',
      accumulatedDepreciation: 22000.0,
    ),
    FixedAssetModel(
      id: 'FA-103',
      assetNumber: 'AST-VEH-01',
      name: 'سيارة العيادة البيطرية المتنقلة تويوتا هايلاكس',
      category: 'سيارات ونقل',
      purchaseDate: DateTime(2024, 6, 1),
      cost: 95000.0,
      usefulLifeYears: 4,
      salvageValue: 15000.0,
      assetAccountId: 'ACC-153',
      accumDeprecAccountId: 'ACC-156',
      deprecExpenseAccountId: 'ACC-670',
      branch: 'الفرع الرئيسي',
      costCenter: 'الإدارة العامة والخدمات المشتركة',
      accumulatedDepreciation: 18000.0,
    ),
  ];

  List<FixedAssetModel> get fixedAssets => List.unmodifiable(_fixedAssets);

  String _currentPeriodLabel() {
    final now = DateTime.now();
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${months[now.month - 1]} ${now.year}';
  }

  void runDepreciationForAsset(String assetId, String userId, {String? periodName}) {
    final idx = _fixedAssets.indexWhere((a) => a.id == assetId);
    if (idx != -1) {
      final asset = _fixedAssets[idx];
      final basis = asset.revaluedAmount ?? asset.cost;
      final remaining = SafeCast.roundMoney(basis - asset.salvageValue - asset.accumulatedDepreciation);
      if (remaining <= 0) return;

      final resolvedPeriod = (periodName != null && periodName.trim().isNotEmpty)
          ? periodName.trim()
          : _currentPeriodLabel();

      final alreadyRun = _journalEntries.any((e) =>
          e.source == EntrySource.depreciation &&
          e.status != EntryStatus.cancelled &&
          e.statement.contains(asset.assetNumber) &&
          e.statement.contains(resolvedPeriod));
      if (alreadyRun) {
        throw Exception('تم احتساب إهلاك الأصل ${asset.assetNumber} لفترة $resolvedPeriod مسبقاً');
      }

      final rawMonthly = SafeCast.roundMoney(asset.monthlyDepreciation);
      final monthly = rawMonthly > remaining ? remaining : rawMonthly;
      if (monthly <= 0) return;

      final expAcc = getAccountById(asset.deprecExpenseAccountId) ?? getAccountByCode('670');
      final accDep = getAccountById(asset.accumDeprecAccountId) ?? getAccountByCode('12201');

      final je = AccountingEngine.createDepreciationEntry(
        assetName: asset.name,
        assetNumber: asset.assetNumber,
        deprecExpenseAccountId: expAcc?.id ?? asset.deprecExpenseAccountId,
        deprecExpenseAccountCode: expAcc?.code ?? '670',
        deprecExpenseAccountName: expAcc?.nameAr ?? 'مصروف إهلاك الأصول الثابتة',
        accumDeprecAccountId: accDep?.id ?? asset.accumDeprecAccountId,
        accumDeprecAccountCode: accDep?.code ?? '12201',
        accumDeprecAccountName: accDep?.nameAr ?? 'مجمع إهلاك الأصول الثابتة',
        monthlyAmount: monthly,
        periodName: resolvedPeriod,
        createdBy: userId,
        branch: asset.branch,
        costCenter: asset.costCenter,
      );
      addJournalEntry(je);
      _fixedAssets[idx].accumulatedDepreciation =
          SafeCast.roundMoney(_fixedAssets[idx].accumulatedDepreciation + monthly);
      notifyListeners();
    }
  }

  void runAllDepreciation(String userId, {String? periodName}) {
    final resolvedPeriod = (periodName != null && periodName.trim().isNotEmpty)
        ? periodName.trim()
        : _currentPeriodLabel();
    for (var asset in _fixedAssets) {
      final basis = asset.revaluedAmount ?? asset.cost;
      if (asset.accumulatedDepreciation < (basis - asset.salvageValue)) {
        final alreadyRun = _journalEntries.any((e) =>
            e.source == EntrySource.depreciation &&
            e.status != EntryStatus.cancelled &&
            e.statement.contains(asset.assetNumber) &&
            e.statement.contains(resolvedPeriod));
        if (!alreadyRun) {
          runDepreciationForAsset(asset.id, userId, periodName: resolvedPeriod);
        }
      }
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 6. FINANCIAL PERIOD CLOSING & YEAR END (الإغلاق الإداري المالي)
  // ──────────────────────────────────────────────────────────────────────────
  final List<FinancialPeriodModel> _periods = [
    FinancialPeriodModel(id: 'PER-01', name: 'يناير - يونيو 2026', startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 6, 30), status: PeriodStatus.closed),
    FinancialPeriodModel(id: 'PER-02', name: 'يوليو 2026', startDate: DateTime(2026, 7, 1), endDate: DateTime(2026, 7, 31), status: PeriodStatus.closed),
    FinancialPeriodModel(id: 'PER-03', name: 'أغسطس 2026', startDate: DateTime(2026, 8, 1), endDate: DateTime(2026, 8, 31), status: PeriodStatus.open),
    FinancialPeriodModel(id: 'PER-04', name: 'سبتمبر 2026', startDate: DateTime(2026, 9, 1), endDate: DateTime(2026, 9, 30), status: PeriodStatus.open),
    FinancialPeriodModel(id: 'PER-05', name: 'أكتوبر 2026', startDate: DateTime(2026, 10, 1), endDate: DateTime(2026, 10, 31), status: PeriodStatus.open),
    FinancialPeriodModel(id: 'PER-06', name: 'نوفمبر 2026', startDate: DateTime(2026, 11, 1), endDate: DateTime(2026, 11, 30), status: PeriodStatus.open),
    FinancialPeriodModel(id: 'PER-07', name: 'ديسمبر 2026', startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 31), status: PeriodStatus.open),
  ];

  List<FinancialPeriodModel> get periods => List.unmodifiable(_periods);

  int createMonthlyPeriods(int year) {
    if (year < 1 || year > 9999) throw Exception('أدخل سنة مالية صحيحة');
    var created = 0;
    for (var month = 1; month <= 12; month++) {
      final start = DateTime(year, month);
      final end = DateTime(year, month + 1, 0);
      final overlaps = _periods.any((period) =>
          !start.isAfter(period.endDate) && !end.isBefore(period.startDate));
      if (overlaps) continue;
      final label = '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
      _periods.add(FinancialPeriodModel(
        id: 'PER-$label',
        name: label,
        startDate: start,
        endDate: end,
      ));
      created++;
    }
    if (created > 0) {
      _periods.sort((a, b) => a.startDate.compareTo(b.startDate));
      notifyListeners();
    }
    return created;
  }

  void closePeriod(String periodId, {bool strictDraftCheck = false}) {
    if (!isTrialBalanceBalanced) {
      throw Exception('لا يمكن إقفال الفترة المالية وميزان المراجعة غير متوازن');
    }
    final idx = _periods.indexWhere((p) => p.id == periodId);
    if (idx != -1) {
      final targetPeriod = _periods[idx];
      if (strictDraftCheck) {
        final hasDraftsInPeriod = _journalEntries.any((e) =>
            (e.status == EntryStatus.draft || e.status == EntryStatus.pendingApproval) &&
            targetPeriod.contains(e.date));
        if (hasDraftsInPeriod) {
          throw Exception('يوجد قيود مسودة أو بانتظار الاعتماد ضمن فترة ${targetPeriod.name} — يرجى اعتمادها أو إلغاؤها قبل الإقفال');
        }
      }
      _periods[idx].status = PeriodStatus.closed;
      notifyListeners();
    }
  }

  void yearEndClosing(int year, String userId) {
    if (!isTrialBalanceBalanced) {
      throw Exception('لا يمكن تنفيذ الإقفال السنوي وميزان المراجعة غير متوازن');
    }
    if (_journalEntries.any((e) =>
        e.source == EntrySource.yearEndClosing &&
        e.status != EntryStatus.cancelled &&
        !isJournalEntryReversed(e.entryNumber) &&
        e.entryNumber == 'JE-CLOSE-$year')) {
      throw Exception('تم تنفيذ الإقفال السنوي للسنة $year مسبقاً');
    }

    final revenueMap = <String, double>{};
    final expenseMap = <String, double>{};
    final accountCatalog = {for (final account in _accounts) account.code: account};
    final accountIds = {for (final account in _accounts) account.id: account};
    final balancesAtYearEnd = {for (final account in _accounts) account.code: account.balance};
    for (final entry in _journalEntries.where((entry) =>
        entry.status == EntryStatus.posted && entry.date.year > year)) {
      for (final line in entry.lines) {
        final account = accountIds[line.accountId] ?? accountCatalog[line.accountCode];
        if (account == null) continue;
        final movement = account.nature == AccountNature.debit
            ? line.debit - line.credit
            : line.credit - line.debit;
        balancesAtYearEnd.update(account.code, (balance) => SafeCast.roundMoney(balance - movement));
      }
    }
    for (final acc in _accounts) {
      final balance = balancesAtYearEnd[acc.code]!;
      if (acc.isGroup || balance.abs() < 0.01) continue;
      if (acc.accountType == AccountType.revenue) {
        revenueMap[acc.code] = balance;
      } else if (acc.accountType == AccountType.cogs ||
          acc.accountType == AccountType.expense) {
        expenseMap[acc.code] = balance;
      }
    }

    final je = AccountingEngine.createYearEndClosingEntry(
      year: year,
      revenueAccounts: revenueMap,
      expenseAccounts: expenseMap,
      accountCatalog: accountCatalog,
      profitLossAccountId: 'ACC-340',
      profitLossAccountCode: '340',
      profitLossAccountName: 'أرباح / خسائر العام الحالي',
      retainedEarningsAccountId: 'ACC-330',
      retainedEarningsAccountCode: '330',
      retainedEarningsAccountName: 'الأرباح المحتجزة والمدورة',
      branch: 'الفرع الرئيسي',
      createdBy: userId,
    );

    if (!AccountingEngine.validateJournalEntry(je, accounts: _accounts)) {
      throw Exception('قيد الإقفال السنوي غير متوازن أو لا توجد أرصدة للإقفال');
    }
    _journalEntries.insert(0, je);
    if (je.status == EntryStatus.posted) {
      _applyJournalEntryToAccounts(je);
    }
    for (final p in _periods) {
      if (p.startDate.year == year && p.endDate.year == year) {
        p.status = PeriodStatus.closed;
      }
    }
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 7. FINANCIAL STATEMENTS COMPUTATIONS
  // ──────────────────────────────────────────────────────────────────────────

  /// Dynamic Trial Balance Computation (ميزان المراجعة)
  List<Map<String, dynamic>> get trialBalanceReport {
    List<Map<String, dynamic>> list = [];

    for (var acc in _accounts) {
      if (acc.isGroup) continue;
      final bool isNaturalDebit = acc.nature == AccountNature.debit;
      double debitVal = 0.0;
      double creditVal = 0.0;
      if (isNaturalDebit) {
        if (acc.balance >= 0) {
          debitVal = acc.balance;
        } else {
          creditVal = acc.balance.abs();
        }
      } else {
        if (acc.balance >= 0) {
          creditVal = acc.balance;
        } else {
          debitVal = acc.balance.abs();
        }
      }

      list.add({
        'code': acc.code,
        'name': acc.nameAr,
        'type': acc.accountType.name,
        'debit': SafeCast.roundMoney(debitVal),
        'credit': SafeCast.roundMoney(creditVal),
        'balance': SafeCast.roundMoney(acc.balance),
      });
    }

    return list;
  }

  bool get isTrialBalanceBalanced {
    double totalDebit = 0.0;
    double totalCredit = 0.0;
    for (var acc in _accounts) {
      if (acc.isGroup) continue;
      if (acc.nature == AccountNature.debit) {
        if (acc.balance >= 0) {
          totalDebit += acc.balance;
        } else {
          totalCredit += acc.balance.abs();
        }
      } else {
        if (acc.balance >= 0) {
          totalCredit += acc.balance;
        } else {
          totalDebit += acc.balance.abs();
        }
      }
    }
    return (totalDebit - totalCredit).abs() < 0.05;
  }

  /// Dynamic Income Statement Data computed directly from all leaf accounts in Chart of Accounts
  Map<String, dynamic> get dynamicIncomeStatement {
    double clinicRev = 0.0;
    double pharmRev = 0.0;
    double labRev = 0.0;
    double surgeryRev = 0.0;
    double otherRev = 0.0;
    for (final acc in _accounts) {
      if (acc.isGroup || acc.accountType != AccountType.revenue) continue;
      final signed = acc.nature == AccountNature.credit ? acc.balance : -acc.balance;
      switch (acc.code) {
        case '410':
          clinicRev += signed;
          break;
        case '420':
          pharmRev += signed;
          break;
        case '430':
          labRev += signed;
          break;
        case '440':
          surgeryRev += signed;
          break;
        default:
          otherRev += signed;
      }
    }
    double totalRevenues = clinicRev + pharmRev + labRev + surgeryRev + otherRev;

    double medCogs = 0.0;
    double labCogs = 0.0;
    double servCogs = 0.0;
    for (final acc in _accounts) {
      if (acc.isGroup || acc.accountType != AccountType.cogs) continue;
      final signed = acc.nature == AccountNature.debit ? acc.balance : -acc.balance;
      if (acc.code == '510') {
        medCogs += signed;
      } else if (acc.code == '520') {
        labCogs += signed;
      } else {
        servCogs += signed;
      }
    }
    double totalCogs = medCogs + labCogs + servCogs;

    double grossProfit = totalRevenues - totalCogs;

    double salariesExp = 0.0;
    double rentExp = 0.0;
    double utilExp = 0.0;
    double maintExp = 0.0;
    double mktExp = 0.0;
    double commExp = 0.0;
    double deprecExp = 0.0;
    double adminExp = 0.0;
    for (final acc in _accounts) {
      if (acc.isGroup || acc.accountType != AccountType.expense) continue;
      final signed = acc.nature == AccountNature.debit ? acc.balance : -acc.balance;
      if (acc.parentId == 'ACC-610' || acc.code == '611' || acc.code == '612' || acc.code == '613' || acc.code == '614') {
        salariesExp += signed;
      } else if (acc.code == '620') {
        rentExp += signed;
      } else if (acc.code == '630') {
        utilExp += signed;
      } else if (acc.code == '640') {
        maintExp += signed;
      } else if (acc.code == '650') {
        mktExp += signed;
      } else if (acc.code == '660') {
        commExp += signed;
      } else if (acc.code == '670') {
        deprecExp += signed;
      } else {
        adminExp += signed;
      }
    }
    double totalExpenses = salariesExp + rentExp + utilExp + maintExp + mktExp + commExp + deprecExp + adminExp;

    double operatingProfit = SafeCast.roundMoney(grossProfit - totalExpenses);
    // نسبة الزكاة الشرعية التقديرية 2.5% (ملاحظة تقديرية متوافقة مع إقرار الزكاة، وليس معدل VAT 15%)
    double taxAmount = SafeCast.roundMoney(operatingProfit > 0 ? operatingProfit * 0.025 : 0.0);
    double netProfit = SafeCast.roundMoney(operatingProfit - taxAmount);

    return {
      'totalRevenues': SafeCast.roundMoney(totalRevenues),
      'clinicRev': SafeCast.roundMoney(clinicRev),
      'pharmRev': SafeCast.roundMoney(pharmRev),
      'labRev': SafeCast.roundMoney(labRev),
      'surgeryRev': SafeCast.roundMoney(surgeryRev),
      'otherRev': SafeCast.roundMoney(otherRev),
      'totalCogs': SafeCast.roundMoney(totalCogs),
      'medCogs': SafeCast.roundMoney(medCogs),
      'labCogs': SafeCast.roundMoney(labCogs),
      'servCogs': SafeCast.roundMoney(servCogs),
      'grossProfit': SafeCast.roundMoney(grossProfit),
      'totalExpenses': SafeCast.roundMoney(totalExpenses),
      'salariesExp': SafeCast.roundMoney(salariesExp),
      'rentExp': SafeCast.roundMoney(rentExp),
      'utilExp': SafeCast.roundMoney(utilExp),
      'maintExp': SafeCast.roundMoney(maintExp),
      'mktExp': SafeCast.roundMoney(mktExp),
      'commExp': SafeCast.roundMoney(commExp),
      'deprecExp': SafeCast.roundMoney(deprecExp),
      'adminExp': SafeCast.roundMoney(adminExp),
      'operatingProfit': operatingProfit,
      'taxAmount': taxAmount,
      'estimatedZakatProvision': taxAmount,
      'netProfit': netProfit,
    };
  }

  /// Dynamic Balance Sheet Data computed directly from all leaf accounts in Chart of Accounts
  Map<String, dynamic> get dynamicBalanceSheet {
    double cash = 0.0;
    double banks = 0.0;
    double receivables = getAccountByCode('11301')?.balance ?? 0.0;
    double inventory = getAccountByCode('11401')?.balance ?? 0.0;
    double inputVat = getAccountByCode('11402')?.balance ?? 0.0;
    double prepaidExpenses = getAccountByCode('11403')?.balance ?? 0.0;
    double otherCurrentAssets = 0.0;
    double fixedAssetsGross = 0.0;
    double accumDeprec = 0.0;

    for (final acc in _accounts) {
      if (acc.isGroup || acc.accountType != AccountType.asset) continue;
      if (acc.code.startsWith('111')) {
        cash += acc.balance;
      } else if (acc.code.startsWith('112')) {
        banks += acc.balance;
      } else if (acc.code == '11301' || acc.code == '11401' || acc.code == '11402' || acc.code == '11403') {
        continue;
      } else if (acc.code.startsWith('121')) {
        fixedAssetsGross += acc.balance;
      } else if (acc.code.startsWith('122')) {
        accumDeprec += acc.balance;
      } else {
        otherCurrentAssets += acc.nature == AccountNature.debit ? acc.balance : -acc.balance;
      }
    }

    double totalCurrentAssets = cash + banks + receivables + inventory + inputVat + prepaidExpenses + otherCurrentAssets;
    double netFixedAssets = fixedAssetsGross - accumDeprec;
    double totalAssets = totalCurrentAssets + netFixedAssets;

    double payables = 0.0;
    double salariesPayable = 0.0;
    double accrualsPayable = 0.0;
    double loansPayable = 0.0;
    double taxesPayable = 0.0;
    double outputVat = 0.0;
    double deferredRevenue = 0.0;
    double otherLiabilities = 0.0;
    for (final acc in _accounts) {
      if (acc.isGroup || acc.accountType != AccountType.liability) continue;
      final signed = acc.nature == AccountNature.credit ? acc.balance : -acc.balance;
      if (acc.code == '210') {
        payables += signed;
      } else if (acc.parentId == 'ACC-220' || acc.code == '221' || acc.code == '222' || acc.code == '223') {
        salariesPayable += signed;
      } else if (acc.code == '230') {
        accrualsPayable += signed;
      } else if (acc.code == '240') {
        loansPayable += signed;
      } else if (acc.code == '250') {
        taxesPayable += signed;
      } else if (acc.code == '251') {
        outputVat += signed;
      } else if (acc.code == '252') {
        deferredRevenue += signed;
      } else {
        otherLiabilities += signed;
      }
    }
    double totalLiabilities = payables +
        salariesPayable +
        accrualsPayable +
        loansPayable +
        taxesPayable +
        outputVat +
        deferredRevenue +
        otherLiabilities;

    double capital = getAccountByCode('310')?.balance ?? 0.0;
    double partnersCurrent = getAccountByCode('320')?.balance ?? 0.0;
    double retainedEarnings = getAccountByCode('330')?.balance ?? 0.0;
    double acc340 = getAccountByCode('340')?.balance ?? 0.0;
    double otherEquity = 0.0;
    const knownEquityCodes = {'310', '320', '330', '340'};
    for (final acc in _accounts) {
      if (!acc.isGroup && acc.accountType == AccountType.equity && !knownEquityCodes.contains(acc.code)) {
        otherEquity += acc.nature == AccountNature.credit ? acc.balance : -acc.balance;
      }
    }
    final pnl = dynamicIncomeStatement;
    double operatingProfit = pnl['operatingProfit'] as double;
    double currentProfit = SafeCast.roundMoney(acc340 + operatingProfit);
    double totalEquity = capital + partnersCurrent + retainedEarnings + currentProfit + otherEquity;

    double totalLiabilitiesAndEquity = totalLiabilities + totalEquity;
    double difference = SafeCast.roundMoney(totalAssets - totalLiabilitiesAndEquity);

    return {
      'cash': SafeCast.roundMoney(cash),
      'banks': SafeCast.roundMoney(banks),
      'receivables': SafeCast.roundMoney(receivables),
      'inventory': SafeCast.roundMoney(inventory),
      'inputVat': SafeCast.roundMoney(inputVat),
      'prepaidExpenses': SafeCast.roundMoney(prepaidExpenses),
      'otherCurrentAssets': SafeCast.roundMoney(otherCurrentAssets),
      'totalCurrentAssets': SafeCast.roundMoney(totalCurrentAssets),
      'fixedAssetsGross': SafeCast.roundMoney(fixedAssetsGross),
      'accumDeprec': SafeCast.roundMoney(accumDeprec),
      'netFixedAssets': SafeCast.roundMoney(netFixedAssets),
      'totalAssets': SafeCast.roundMoney(totalAssets),
      'payables': SafeCast.roundMoney(payables),
      'salariesPayable': SafeCast.roundMoney(salariesPayable),
      'accrualsPayable': SafeCast.roundMoney(accrualsPayable),
      'loansPayable': SafeCast.roundMoney(loansPayable),
      'taxesPayable': SafeCast.roundMoney(taxesPayable),
      'outputVat': SafeCast.roundMoney(outputVat),
      'deferredRevenue': SafeCast.roundMoney(deferredRevenue),
      'otherLiabilities': SafeCast.roundMoney(otherLiabilities),
      'totalLiabilities': SafeCast.roundMoney(totalLiabilities),
      'capital': SafeCast.roundMoney(capital),
      'partnersCurrent': SafeCast.roundMoney(partnersCurrent),
      'retainedEarnings': SafeCast.roundMoney(retainedEarnings),
      'otherEquity': SafeCast.roundMoney(otherEquity),
      'currentProfit': currentProfit,
      'estimatedTaxProvision': pnl['taxAmount'],
      'totalEquity': SafeCast.roundMoney(totalEquity),
      'totalLiabilitiesAndEquity': SafeCast.roundMoney(totalLiabilitiesAndEquity),
      'difference': difference,
      'isBalanced': difference.abs() < 1.0,
    };
  }

  /// قائمة التدفقات النقدية الحقيقية من حركة حسابات النقدية والبنوك (111xx, 112xx) في القيود المرحّلة
  Map<String, dynamic> get dynamicCashFlowStatement {
    double clientReceipts = 0.0;
    double supplierPayments = 0.0;
    double salariesPayments = 0.0;
    double rentPayments = 0.0;
    double operatingExpensesPayments = 0.0;
    double purchaseEquipment = 0.0;
    double purchaseMedicalDevices = 0.0;
    double saleOfAssets = 0.0;
    double newLoans = 0.0;
    double loanRepayment = 0.0;
    double dividendsPaid = 0.0;

    bool isCashOrBank(String code) => code.startsWith('111') || code.startsWith('112');

    for (final je in _journalEntries) {
      if (je.status != EntryStatus.posted) continue;
      double cashDelta = 0.0;
      bool touchesCash = false;
      bool onlyCashLines = true;
      for (final line in je.lines) {
        if (isCashOrBank(line.accountCode)) {
          touchesCash = true;
          cashDelta += (line.debit - line.credit);
        } else {
          onlyCashLines = false;
        }
      }
      // التحويلات الداخلية بين الخزائن والبنوك لا تغير إجمالي النقدية
      if (!touchesCash || onlyCashLines || cashDelta.abs() < 0.01) continue;

      final counterCodes = je.lines.where((l) => !isCashOrBank(l.accountCode)).map((l) => l.accountCode).toList();
      if (counterCodes.any((c) => c.startsWith('121'))) {
        if (cashDelta < 0) {
          if (counterCodes.any((c) => c == '12101' || c == '12102')) {
            purchaseMedicalDevices += cashDelta;
          } else {
            purchaseEquipment += cashDelta;
          }
        } else {
          saleOfAssets += cashDelta;
        }
      } else if (counterCodes.any((c) => c == '240' || c == '310' || c == '320')) {
        if (cashDelta > 0) {
          newLoans += cashDelta;
        } else if (counterCodes.any((c) => c == '240')) {
          loanRepayment += cashDelta;
        } else {
          dividendsPaid += cashDelta;
        }
      } else if (cashDelta > 0 && counterCodes.any((c) => c.startsWith('4') || c == '11301' || c == '252')) {
        clientReceipts += cashDelta;
      } else if (cashDelta < 0 && counterCodes.any((c) => c == '210' || c == '11401')) {
        supplierPayments += cashDelta;
      } else if (cashDelta < 0 && counterCodes.any((c) => c.startsWith('61') || c.startsWith('22'))) {
        salariesPayments += cashDelta;
      } else if (cashDelta < 0 && counterCodes.any((c) => c == '620')) {
        rentPayments += cashDelta;
      } else {
        if (cashDelta > 0) {
          clientReceipts += cashDelta;
        } else {
          operatingExpensesPayments += cashDelta;
        }
      }
    }

    final operatingCashFlow = SafeCast.roundMoney(
      clientReceipts + supplierPayments + salariesPayments + rentPayments + operatingExpensesPayments,
    );
    final investingCashFlow = SafeCast.roundMoney(purchaseEquipment + purchaseMedicalDevices + saleOfAssets);
    final financingCashFlow = SafeCast.roundMoney(newLoans + loanRepayment + dividendsPaid);
    final netCashChange = SafeCast.roundMoney(operatingCashFlow + investingCashFlow + financingCashFlow);
    final bs = dynamicBalanceSheet;
    final endPeriodCash = SafeCast.roundMoney(((bs['cash'] as num).toDouble()) + ((bs['banks'] as num).toDouble()));
    final startPeriodCash = SafeCast.roundMoney(endPeriodCash - netCashChange);

    return {
      'clientReceipts': SafeCast.roundMoney(clientReceipts),
      'supplierPayments': SafeCast.roundMoney(supplierPayments),
      'salariesPayments': SafeCast.roundMoney(salariesPayments),
      'rentPayments': SafeCast.roundMoney(rentPayments),
      'operatingExpensesPayments': SafeCast.roundMoney(operatingExpensesPayments),
      'operatingCashFlow': operatingCashFlow,
      'purchaseEquipment': SafeCast.roundMoney(purchaseEquipment),
      'purchaseMedicalDevices': SafeCast.roundMoney(purchaseMedicalDevices),
      'saleOfAssets': SafeCast.roundMoney(saleOfAssets),
      'investingCashFlow': investingCashFlow,
      'newLoans': SafeCast.roundMoney(newLoans),
      'loanRepayment': SafeCast.roundMoney(loanRepayment),
      'dividendsPaid': SafeCast.roundMoney(dividendsPaid),
      'financingCashFlow': financingCashFlow,
      'netCashChange': netCashChange,
      'startPeriodCash': startPeriodCash,
      'endPeriodCash': endPeriodCash,
    };
  }

  /// ZATCA VAT Summary Report
  Map<String, dynamic> get vatSummaryReport {
    final double outputVat = SafeCast.roundMoney(getAccountByCode('251')?.balance ?? 0.0);
    final double inputVat = SafeCast.roundMoney(getAccountByCode('11402')?.balance ?? 0.0);
    final double netVatPayable = SafeCast.roundMoney(outputVat - inputVat);
    return {
      'outputVat': outputVat,
      'inputVat': inputVat,
      'netVatPayable': netVatPayable,
    };
  }

  /// التحقق مما إذا كان قد تم ترحيل قيد مبيعات/إيراد سابق لطلب صيدلية أو فاتورة محددة (لمنع الازدواج أو ضياع الإيراد)
  bool hasSalesRevenueEntryForReference({
    String? invoiceId,
    String? orderId,
  }) {
    final refs = <String>{
      if (invoiceId != null && invoiceId.trim().isNotEmpty) invoiceId.trim(),
      if (orderId != null && orderId.trim().isNotEmpty) orderId.trim(),
    };
    if (refs.isEmpty) return false;
    return _journalEntries.any((je) {
      if (je.status != EntryStatus.posted || je.entryNumber.startsWith('JE-REV-')) {
        return false;
      }
      final hasRevenueCredit = je.lines.any(
        (l) => l.accountCode.startsWith('4') && l.credit > 0,
      );
      if (!hasRevenueCredit) return false;
      final haystack = '${je.entryNumber} ${je.statement}';
      return refs.any((ref) {
        final escaped = RegExp.escape(ref);
        return RegExp('(?:^|[^A-Za-z0-9_-])$escaped(?:\$|[^A-Za-z0-9_-])').hasMatch(haystack);
      });
    });
  }

  /// Inventory Adjustment Journal Entry (تسوية عجز أو فائض الجرد المخزني)
  void addInventoryAdjustment({
    required String itemName,
    required double amount,
    required bool isShortage,
    required String reason,
    required String userId,
    String branch = 'الفرع الرئيسي',
  }) {
    final entryId = 'JE-ADJ-${DateTime.now().millisecondsSinceEpoch}';
    final entryNo = 'JE-INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    final je = JournalEntry(
      id: entryId,
      entryNumber: entryNo,
      date: DateTime.now(),
      statement: isShortage
          ? 'تسوية عجز جرد مخزني للصنف ($itemName) - $reason'
          : 'تسوية فائض جرد مخزني للصنف ($itemName) - $reason',
      source: EntrySource.inventory,
      status: EntryStatus.posted,
      createdBy: userId,
      approvedBy: userId,
      postedBy: userId,
      branch: branch,
      lines: isShortage
          ? [
              JournalEntryLine(
                accountId: 'ACC-680',
                accountCode: '680',
                accountName: 'مصروفات عمومية أخرى وفروقات جرد',
                debit: amount,
                credit: 0.0,
                notes: 'تسوية عجز الصنف $itemName',
              ),
              JournalEntryLine(
                accountId: 'ACC-140',
                accountCode: '11401',
                accountName: 'مخزون الأدوية والمستلزمات',
                debit: 0.0,
                credit: amount,
                notes: 'تخفيض رصيد المخزون الدفتري',
              ),
            ]
          : [
              JournalEntryLine(
                accountId: 'ACC-140',
                accountCode: '11401',
                accountName: 'مخزون الأدوية والمستلزمات',
                debit: amount,
                credit: 0.0,
                notes: 'زيادة رصيد المخزون الدفتري',
              ),
              JournalEntryLine(
                accountId: 'ACC-450',
                accountCode: '450',
                accountName: 'إيرادات أخرى وأرباح تسويات جرد',
                debit: 0.0,
                credit: amount,
                notes: 'تسوية فائض الصنف $itemName',
              ),
            ],
    );

    addJournalEntry(je);
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 7B. OPERATIONAL INTEGRATION (ربط الصيدلية والمخازن والمبيعات والمشتريات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _autoPostedOperations = [];
  List<Map<String, dynamic>> get autoPostedOperations => List.unmodifiable(_autoPostedOperations);

  Account _resolveAccountByCode(String code, String fallbackId, String fallbackName) {
    return getAccountByCode(code) ??
        Account(
          id: fallbackId,
          code: code,
          nameAr: fallbackName,
          nameEn: fallbackName,
          accountType: AccountType.asset,
          level: 3,
          nature: AccountNature.debit,
        );
  }

  /// ترحيل قيد استلام شحنة مشتريات للمخزن الرئيسي
  JournalEntry recordPurchaseShipmentEntry({
    required String requisitionId,
    required String supplierName,
    required double subtotalCost,
    double vatRate = 0.15,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeSubtotal = subtotalCost <= 0 ? 0.0 : subtotalCost;
    final vatAmount = double.parse((safeSubtotal * vatRate).toStringAsFixed(2));
    final totalWithVat = double.parse((safeSubtotal + vatAmount).toStringAsFixed(2));

    final invAcc = _resolveAccountByCode('11401', 'ACC-140', 'مخزون الأدوية والمستلزمات');
    final vatAcc = _resolveAccountByCode('11402', 'ACC-115', 'ضريبة القيمة المضافة المدفوعة (مدخلات)');
    final supAcc = _resolveAccountByCode('210', 'ACC-210', 'الموردون والدائنون');

    final ts = DateTime.now().millisecondsSinceEpoch;
    final je = JournalEntry(
      id: 'JE-PUR-$ts',
      entryNumber: 'JE-PO-$requisitionId',
      date: DateTime.now(),
      statement: 'إثبات استلام مشتريات للمخزن الرئيسي ($requisitionId) - المورد: $supplierName',
      source: EntrySource.purchases,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: 'المدير العام / المحاسب',
      postedBy: createdBy,
      branch: branch,
      costCenter: 'CC-20',
      lines: [
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: safeSubtotal,
          credit: 0.0,
          costCenterId: 'CC-20',
          notes: 'إدخال بضاعة للمخزن الرئيسي ($requisitionId)',
        ),
        if (vatAmount > 0)
          JournalEntryLine(
            accountId: vatAcc.id,
            accountCode: vatAcc.code,
            accountName: vatAcc.nameAr,
            debit: vatAmount,
            credit: 0.0,
            notes: 'ضريبة مدخلات 15% ($requisitionId)',
          ),
        JournalEntryLine(
          accountId: supAcc.id,
          accountCode: supAcc.code,
          accountName: supAcc.nameAr,
          debit: 0.0,
          credit: totalWithVat,
          notes: 'استحقاق المورد: $supplierName',
        ),
      ],
    );

    if (totalWithVat > 0) {
      addJournalEntry(je);
      _autoPostedOperations.insert(0, {
        'invNo': requisitionId,
        'type': 'مشتريات مخزن رئيسي',
        'party': supplierName,
        'date': '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
        'subtotal': safeSubtotal,
        'vat': vatAmount,
        'total': totalWithVat,
        'posted': true,
        'jeCode': je.entryNumber,
        'entryLines': je.lines
            .map((l) => {
                  'code': l.accountCode,
                  'name': l.accountName,
                  'debit': l.debit,
                  'credit': l.credit,
                })
            .toList(),
      });
      notifyListeners();
    }
    return je;
  }

  /// ترحيل قيد إداري لتحويل مخزون من المخزن الرئيسي إلى الصيدلية أو المختبر (تتبع مراكز التكلفة)
  void recordWarehouseTransferEntry({
    required String referenceId,
    required String summary,
    required double totalCost,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
    String targetCostCenterId = 'CC-22',
    String targetCostCenterName = 'الصيدلية المركزية',
  }) {
    if (totalCost <= 0) return;
    final invAcc = _resolveAccountByCode('11401', 'ACC-140', 'مخزون الأدوية والمستلزمات');
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-TRF'),
      entryNumber: 'JE-TRF-$referenceId',
      date: DateTime.now(),
      statement: 'تحويل مخزني إلى $targetCostCenterName ($referenceId): $summary',
      source: EntrySource.inventory,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: targetCostCenterId,
      lines: [
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: totalCost,
          credit: 0.0,
          costCenterId: targetCostCenterId,
          costCenterName: targetCostCenterName,
          notes: 'استلام مخزون بمركز تكلفة $targetCostCenterName',
        ),
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: 0.0,
          credit: totalCost,
          costCenterId: 'CC-20',
          costCenterName: 'المخزن الرئيسي',
          notes: 'صرف مخزون من المخزن الرئيسي',
        ),
      ],
    );
    addJournalEntry(je);
  }

  /// ترحيل قيد مبيعات وصرف الصيدلية (الإيراد + الضريبة + تكلفة البضاعة المباعة COGS)
  /// عند cogsOnly = true (فاتورة زيارة مدفوعة مسبقاً بالاستقبال)، يُرحّل قيد التكلفة COGS فقط منعاً للازدواج.
  JournalEntry recordPharmacySaleEntry({
    required String orderId,
    required String clientName,
    required double totalInclusiveOrNet,
    bool includesVat = false,
    double vatRate = 0.15,
    required double cogsAmount,
    String paymentMethod = 'كاش',
    String? accountUsed,
    bool isPaid = true,
    bool cogsOnly = false,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final double subtotal = includesVat
        ? double.parse((totalInclusiveOrNet / (1 + vatRate)).toStringAsFixed(2))
        : double.parse(totalInclusiveOrNet.toStringAsFixed(2));
    final double vatAmount = includesVat
        ? double.parse((totalInclusiveOrNet - subtotal).toStringAsFixed(2))
        : double.parse((subtotal * vatRate).toStringAsFixed(2));
    final double grossTotal = double.parse((subtotal + vatAmount).toStringAsFixed(2));
    final double safeCogs = double.parse(cogsAmount.clamp(0.0, double.infinity).toStringAsFixed(2));

    final Account debitAcc;
    if (!isPaid || paymentMethod == 'آجل') {
      debitAcc = _resolveAccountByCode('11301', 'ACC-130', 'العملاء والذمم المدينة');
    } else if (accountUsed != null && accountUsed.trim().isNotEmpty) {
      debitAcc = resolveCashOrBankAccount(accountUsed);
    } else if (paymentMethod.contains('بنك') || paymentMethod.contains('مدى') || paymentMethod.contains('شبكة')) {
      debitAcc = _resolveAccountByCode('11201', 'ACC-121', 'البنك الأهلي السعودي (SNB)');
    } else {
      debitAcc = _resolveAccountByCode('11103', 'ACC-113', 'خزينة الصيدلية');
    }

    final revAcc = _resolveAccountByCode('420', 'ACC-420', 'إيرادات الصيدلية البيطرية');
    final vatAcc = _resolveAccountByCode('251', 'ACC-251', 'ضريبة القيمة المضافة المحصلة (مخرجات)');
    final cogsAcc = _resolveAccountByCode('510', 'ACC-510', 'تكلفة الأدوية والعلاجات المباعة');
    final invAcc = _resolveAccountByCode('11401', 'ACC-140', 'مخزون الأدوية والمستلزمات');

    final ts = DateTime.now().millisecondsSinceEpoch;
    final lines = <JournalEntryLine>[
      if (!cogsOnly && grossTotal > 0) ...[
        JournalEntryLine(
          accountId: debitAcc.id,
          accountCode: debitAcc.code,
          accountName: debitAcc.nameAr,
          debit: grossTotal,
          credit: 0.0,
          costCenterId: 'CC-22',
          notes: 'تحصيل/استحقاق فاتورة صيدلية $orderId ($clientName)',
        ),
        JournalEntryLine(
          accountId: revAcc.id,
          accountCode: revAcc.code,
          accountName: revAcc.nameAr,
          debit: 0.0,
          credit: subtotal,
          costCenterId: 'CC-22',
          notes: 'مبيعات الصيدلية البيطرية',
        ),
        if (vatAmount > 0)
          JournalEntryLine(
            accountId: vatAcc.id,
            accountCode: vatAcc.code,
            accountName: vatAcc.nameAr,
            debit: 0.0,
            credit: vatAmount,
            notes: 'ضريبة مخرجات 15%',
          ),
      ],
      if (safeCogs > 0) ...[
        JournalEntryLine(
          accountId: cogsAcc.id,
          accountCode: cogsAcc.code,
          accountName: cogsAcc.nameAr,
          debit: safeCogs,
          credit: 0.0,
          costCenterId: 'CC-22',
          notes: 'تكلفة الأدوية المنصرفة ($orderId)',
        ),
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: 0.0,
          credit: safeCogs,
          costCenterId: 'CC-22',
          notes: 'تخفيض رصيد المخزون الدفتري عند الصرف',
        ),
      ],
    ];

    final je = JournalEntry(
      id: 'JE-PHM-$ts',
      entryNumber: 'JE-$orderId',
      date: DateTime.now(),
      statement: cogsOnly
          ? 'تكلفة منصرف صيدلية لفاتورة محصّلة مسبقاً ($orderId) - العميل: $clientName'
          : 'صرف ومبيعات صيدلية ($orderId) - العميل: $clientName',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: 'CC-22',
      lines: lines,
    );

    if (lines.isNotEmpty) {
      addJournalEntry(je);
      _autoPostedOperations.insert(0, {
        'invNo': orderId,
        'type': cogsOnly ? 'تكلفة منصرف صيدلية' : 'مبيعات صيدلية بيطرية',
        'party': clientName,
        'date': '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
        'subtotal': cogsOnly ? safeCogs : subtotal,
        'vat': cogsOnly ? 0.0 : vatAmount,
        'total': cogsOnly ? safeCogs : grossTotal,
        'posted': true,
        'jeCode': je.entryNumber,
        'entryLines': je.lines
            .map((l) => {
                  'code': l.accountCode,
                  'name': l.accountName,
                  'debit': l.debit,
                  'credit': l.credit,
                })
            .toList(),
      });
      notifyListeners();
    }
    return je;
  }

  Account _resolveRevenueAccountForService(String serviceType) {
    String revCode = '410';
    if (serviceType.contains('صيدل') || serviceType.contains('دوا')) {
      revCode = '420';
    } else if (serviceType.contains('مختبر') ||
        serviceType.contains('تحاليل') ||
        serviceType.contains('تحليل') ||
        serviceType.contains('أشعة') ||
        serviceType.contains('اشعة')) {
      revCode = '430';
    } else if (serviceType.contains('جراح') ||
        serviceType.contains('عملية') ||
        serviceType.contains('عمليات') ||
        serviceType.contains('ولادة')) {
      revCode = '440';
    } else if (serviceType.contains('استشار')) {
      revCode = '450';
    }
    return _resolveAccountByCode(revCode, 'ACC-410', 'إيرادات العيادات البيطرية');
  }

  /// ترحيل قيد إنشاء فاتورة تحصيل (ذمم مدينة مقابل الإيراد والضريبة)
  void recordInvoiceCreationEntry({
    required String invoiceId,
    required String clientName,
    required String serviceType,
    required double netSubtotal,
    required double vatAmount,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeSub = SafeCast.roundMoney(netSubtotal);
    final safeVat = SafeCast.roundMoney(vatAmount);
    final gross = SafeCast.roundMoney(safeSub + safeVat);
    if (gross <= 0) return;

    final recAcc = _resolveAccountByCode('11301', 'ACC-130', 'العملاء والذمم المدينة');
    final vatAcc = _resolveAccountByCode('251', 'ACC-251', 'ضريبة القيمة المضافة المحصلة (مخرجات)');
    final revAcc = _resolveRevenueAccountForService(serviceType);

    final existingSameInv = _journalEntries.any(
        (e) => e.entryNumber == 'JE-$invoiceId' && e.status != EntryStatus.cancelled);
    final entryNo = existingSameInv
        ? 'JE-$invoiceId-ADD-${_journalEntries.length + 1}'
        : 'JE-$invoiceId';

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-INV'),
      entryNumber: entryNo,
      date: DateTime.now(),
      statement: 'إصدار فاتورة ($invoiceId) - $serviceType - $clientName',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: recAcc.id,
          accountCode: recAcc.code,
          accountName: recAcc.nameAr,
          debit: gross,
          credit: 0.0,
          notes: 'استحقاق على العميل: $clientName',
        ),
        if (safeSub > 0)
          JournalEntryLine(
            accountId: revAcc.id,
            accountCode: revAcc.code,
            accountName: revAcc.nameAr,
            debit: 0.0,
            credit: safeSub,
            notes: serviceType,
          ),
        if (safeVat > 0)
          JournalEntryLine(
            accountId: vatAcc.id,
            accountCode: vatAcc.code,
            accountName: vatAcc.nameAr,
            debit: 0.0,
            credit: safeVat,
            notes: 'ضريبة مخرجات 15%',
          ),
      ],
    );

    addJournalEntry(je);
    _autoPostedOperations.insert(0, {
      'invNo': invoiceId,
      'type': serviceType,
      'party': clientName,
      'date': SafeCast.formatDate(DateTime.now()),
      'subtotal': safeSub,
      'vat': safeVat,
      'total': gross,
      'posted': true,
      'jeCode': je.entryNumber,
      'entryLines': je.lines
          .map((l) => {
                'code': l.accountCode,
                'name': l.accountName,
                'debit': l.debit,
                'credit': l.credit,
              })
          .toList(),
    });
    notifyListeners();
  }

  /// ترحيل إشعار دائن / تخفيض قيمة فاتورة (تخفيض الإيراد والضريبة مقابل الذمم المدينة)
  void recordInvoiceCreditNoteEntry({
    required String invoiceId,
    required String clientName,
    required String serviceType,
    required double netReduction,
    required double vatReduction,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeSub = SafeCast.roundMoney(netReduction.abs());
    final safeVat = SafeCast.roundMoney(vatReduction.abs());
    final gross = SafeCast.roundMoney(safeSub + safeVat);
    if (gross <= 0) return;

    final recAcc = _resolveAccountByCode('11301', 'ACC-130', 'العملاء والذمم المدينة');
    final vatAcc = _resolveAccountByCode('251', 'ACC-251', 'ضريبة القيمة المضافة المحصلة (مخرجات)');
    final revAcc = _resolveRevenueAccountForService(serviceType);
    final entryNo = 'CN-$invoiceId-${_journalEntries.length + 1}';

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-CN'),
      entryNumber: entryNo,
      date: DateTime.now(),
      statement: 'إشعار دائن وتخفيض فاتورة ($invoiceId) - $serviceType - $clientName',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        if (safeSub > 0)
          JournalEntryLine(
            accountId: revAcc.id,
            accountCode: revAcc.code,
            accountName: revAcc.nameAr,
            debit: safeSub,
            credit: 0.0,
            notes: 'تخفيض إيراد: $serviceType',
          ),
        if (safeVat > 0)
          JournalEntryLine(
            accountId: vatAcc.id,
            accountCode: vatAcc.code,
            accountName: vatAcc.nameAr,
            debit: safeVat,
            credit: 0.0,
            notes: 'تخفيض ضريبة مخرجات 15%',
          ),
        JournalEntryLine(
          accountId: recAcc.id,
          accountCode: recAcc.code,
          accountName: recAcc.nameAr,
          debit: 0.0,
          credit: gross,
          notes: 'تسوية رصيد العميل: $clientName',
        ),
      ],
    );

    addJournalEntry(je);
    _autoPostedOperations.insert(0, {
      'invNo': invoiceId,
      'type': 'إشعار دائن: $serviceType',
      'party': clientName,
      'date': SafeCast.formatDate(DateTime.now()),
      'subtotal': -safeSub,
      'vat': -safeVat,
      'total': -gross,
      'posted': true,
      'jeCode': je.entryNumber,
      'entryLines': je.lines
          .map((l) => {
                'code': l.accountCode,
                'name': l.accountName,
                'debit': l.debit,
                'credit': l.credit,
              })
          .toList(),
    });
    notifyListeners();
  }

  /// ترحيل قيد تحصيل دفعة فاتورة (خزينة/بنك مقابل ذمم العملاء)
  void recordInvoicePaymentEntry({
    required String invoiceId,
    required String clientName,
    required double amount,
    required String paymentMethod,
    String? accountUsed,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0 || paymentMethod.trim() == 'آجل') return;

    final cashAcc = resolveCashOrBankAccount(
      (accountUsed != null && accountUsed.trim().isNotEmpty) ? accountUsed : paymentMethod,
    );
    final recAcc = _resolveAccountByCode('11301', 'ACC-130', 'العملاء والذمم المدينة');

    final existingCol = _journalEntries.any((e) => e.entryNumber == 'JE-REC-$invoiceId');
    final entryNo = existingCol
        ? UniqueIdGenerator.next('JE-REC-$invoiceId')
        : 'JE-REC-$invoiceId';

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-COL'),
      entryNumber: entryNo,
      date: DateTime.now(),
      statement: 'تحصيل دفعة فاتورة ($invoiceId) من العميل $clientName عبر $paymentMethod',
      source: EntrySource.receipt,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: cashAcc.id,
          accountCode: cashAcc.code,
          accountName: cashAcc.nameAr,
          debit: safeAmt,
          credit: 0.0,
          notes: 'تحصيل $paymentMethod (${cashAcc.nameAr})',
        ),
        JournalEntryLine(
          accountId: recAcc.id,
          accountCode: recAcc.code,
          accountName: recAcc.nameAr,
          debit: 0.0,
          credit: safeAmt,
          notes: 'تسوية ذمم العميل: $clientName',
        ),
      ],
    );
    addJournalEntry(je);
  }

  /// تحويل اسم الخزينة أو البنك أو وسيلة الدفع إلى حساب فعلي في دليل الحسابات
  Account resolveCashOrBankAccount(String accountNameOrMethod) {
    final normalized = accountNameOrMethod.trim();
    final directMatch = _accounts.where((account) =>
        account.nameAr.trim() == normalized &&
        !account.isGroup &&
        (account.code.startsWith('111') || account.code.startsWith('112'))).firstOrNull;
    if (directMatch != null) return directMatch;
    if (normalized.contains('الفرع الثاني')) {
      return _resolveAccountByCode('11102', 'ACC-112', 'خزينة الفرع الثاني');
    }
    if (normalized.contains('الصيدلية')) {
      return _resolveAccountByCode('11103', 'ACC-113', 'خزينة الصيدلية');
    }
    if (normalized.contains('الراجحي')) {
      return _resolveAccountByCode('11202', 'ACC-122', 'مصرف الراجحي');
    }
    if (normalized.contains('الرياض') && (normalized.contains('بنك') || normalized.contains('الشركة'))) {
      return _resolveAccountByCode('11203', 'ACC-123', 'بنك الرياض الرئيسي');
    }
    if (normalized.contains('الأهلي') ||
        normalized.contains('SNB') ||
        normalized.contains('بنك') ||
        normalized.contains('مدى') ||
        normalized.contains('شبكة')) {
      return _resolveAccountByCode('11201', 'ACC-121', 'البنك الأهلي السعودي (SNB)');
    }
    return _resolveAccountByCode('11101', 'ACC-111', 'خزينة الفرع الرئيسي');
  }

  /// تحويل تصنيف المصروف إلى حساب المصروف الفرعي التفصيلي (غير التجميعي) في دليل الحسابات
  Account resolveExpenseAccount(String category) {
    switch (category.trim()) {
      case 'رواتب':
        return _resolveAccountByCode('611', 'ACC-611', 'الرواتب الأساسية');
      case 'إيجارات':
        return _resolveAccountByCode('620', 'ACC-620', 'إيجارات المقرات والأفرع');
      case 'كهرباء ومياه':
        return _resolveAccountByCode('630', 'ACC-630', 'كهرباء ومياه وغاز');
      case 'صيانة':
        return _resolveAccountByCode('640', 'ACC-640', 'صيانة ومعايرة الأجهزة والعيادة');
      case 'تسويق':
        return _resolveAccountByCode('650', 'ACC-650', 'دعاية وتعديل وتسويق إلكتروني');
      case 'إنترنت واتصالات':
        return _resolveAccountByCode('660', 'ACC-660', 'اتصالات وإنترنت ورسائل SMS');
      case 'إهلاك':
        return _resolveAccountByCode('670', 'ACC-670', 'مصروف إهلاك الأصول الثابتة');
      default:
        return _resolveAccountByCode('680', 'ACC-680', 'مصروفات عمومية وإدارية أخرى');
    }
  }

  /// ترحيل قيد مصروف تشغيلي (حساب المصروف + ضريبة المدخلات الاختيارية مدين مقابل الخزينة/البنك دائن)
  JournalEntry recordExpenseEntry({
    required String statement,
    required String category,
    required double amount,
    required String accountUsed,
    required String branch,
    DateTime? date,
    required String createdBy,
    double vatRate = 0.0,
    bool includesVat = false,
  }) {
    final safeTotal = SafeCast.roundMoney(amount);
    if (safeTotal <= 0) {
      throw Exception('مبلغ المصروف يجب أن يكون أكبر من الصفر');
    }
    final expAcc = resolveExpenseAccount(category);
    final cashAcc = resolveCashOrBankAccount(accountUsed);
    if (cashAcc.balance < safeTotal) {
      throw Exception('الرصيد المتاح في ${cashAcc.nameAr} غير كافٍ لسداد المصروف');
    }

    double netExpense = safeTotal;
    double inputVatAmt = 0.0;
    double cashOut = safeTotal;
    if (vatRate > 0) {
      if (includesVat) {
        netExpense = SafeCast.roundMoney(safeTotal / (1 + vatRate));
        inputVatAmt = SafeCast.roundMoney(safeTotal - netExpense);
      } else {
        netExpense = safeTotal;
        inputVatAmt = SafeCast.roundMoney(safeTotal * vatRate);
        cashOut = SafeCast.roundMoney(netExpense + inputVatAmt);
        if (cashAcc.balance < cashOut) {
          throw Exception('الرصيد المتاح في ${cashAcc.nameAr} غير كافٍ لسداد المصروف شامل الضريبة');
        }
      }
    }
    final inputVatAcc = _resolveAccountByCode('11402', 'ACC-115', 'ضريبة القيمة المضافة المدفوعة (مدخلات)');

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-EXP'),
      entryNumber: UniqueIdGenerator.next('JE-EXP'),
      date: date ?? DateTime.now(),
      statement: 'إثبات مصروف ($category): $statement',
      source: EntrySource.purchases,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: expAcc.id,
          accountCode: expAcc.code,
          accountName: expAcc.nameAr,
          debit: netExpense,
          credit: 0.0,
          notes: statement,
        ),
        if (inputVatAmt > 0)
          JournalEntryLine(
            accountId: inputVatAcc.id,
            accountCode: inputVatAcc.code,
            accountName: inputVatAcc.nameAr,
            debit: inputVatAmt,
            credit: 0.0,
            notes: 'ضريبة مدخلات مصروف ($category)',
          ),
        JournalEntryLine(
          accountId: cashAcc.id,
          accountCode: cashAcc.code,
          accountName: cashAcc.nameAr,
          debit: 0.0,
          credit: cashOut,
          notes: 'صرف من $accountUsed',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// ترحيل قيد تحويل مالي بين الخزائن والحسابات البنكية
  JournalEntry recordTreasuryTransferEntry({
    required String fromAccount,
    required String toAccount,
    required double amount,
    required String transferType,
    required String notes,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ التحويل المالي يجب أن يكون أكبر من الصفر');
    }
    final fromAcc = resolveCashOrBankAccount(fromAccount);
    final toAcc = resolveCashOrBankAccount(toAccount);
    if (fromAcc.id == toAcc.id) {
      throw Exception('لا يمكن التحويل من الحساب إلى نفس الحساب');
    }
    if (fromAcc.balance < safeAmt) {
      throw Exception('الرصيد المتاح في ${fromAcc.nameAr} غير كافٍ للتحويل');
    }
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-TRF'),
      entryNumber: UniqueIdGenerator.next('JE-TRF'),
      date: DateTime.now(),
      statement: '$transferType: من $fromAccount إلى $toAccount${notes.isNotEmpty ? ' ($notes)' : ''}',
      source: EntrySource.payment,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: toAcc.id,
          accountCode: toAcc.code,
          accountName: toAcc.nameAr,
          debit: safeAmt,
          credit: 0.0,
          notes: 'إيداع تحويل داخلي',
        ),
        JournalEntryLine(
          accountId: fromAcc.id,
          accountCode: fromAcc.code,
          accountName: fromAcc.nameAr,
          debit: 0.0,
          credit: safeAmt,
          notes: 'سحب تحويل داخلي',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// ترحيل قيد سداد صافي الراتب المستحق للموظف من الخزينة أو البنك
  JournalEntry recordPayrollPaymentEntry({
    required String empId,
    required String empName,
    required double amount,
    required String accountUsed,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ صرف الراتب يجب أن يكون أكبر من الصفر');
    }
    final payableAcc = _resolveAccountByCode('221', 'ACC-221', 'صافي رواتب مستحقة للصرف');
    final cashAcc = resolveCashOrBankAccount(accountUsed);
    if (cashAcc.balance < safeAmt) {
      throw Exception('الرصيد المتاح في ${cashAcc.nameAr} غير كافٍ لصرف الراتب');
    }
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-PAYSAL'),
      entryNumber: UniqueIdGenerator.next('JE-SAL-$empId'),
      date: DateTime.now(),
      statement: 'صرف وسداد مستحقات راتب $empName ($empId)',
      source: EntrySource.payroll,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: payableAcc.id,
          accountCode: payableAcc.code,
          accountName: payableAcc.nameAr,
          debit: safeAmt,
          credit: 0.0,
          notes: 'تسوية رواتب مستحقة للموظف $empName',
        ),
        JournalEntryLine(
          accountId: cashAcc.id,
          accountCode: cashAcc.code,
          accountName: cashAcc.nameAr,
          debit: 0.0,
          credit: safeAmt,
          notes: 'صرف عبر $accountUsed',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// ترحيل قيد استبدال نقاط الولاء بخصم مالي للعميل
  JournalEntry? recordLoyaltyRedemptionEntry({
    required String clientName,
    required int points,
    required double discountValue,
    required String reason,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    final safeVal = SafeCast.roundMoney(discountValue);
    if (safeVal <= 0) return null;
    final marketingAcc = _resolveAccountByCode('650', 'ACC-650', 'دعاية وتعديل وتسويق إلكتروني');
    final recAcc = _resolveAccountByCode('11301', 'ACC-130', 'العملاء والذمم المدينة');
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-LOY'),
      entryNumber: UniqueIdGenerator.next('JE-LOY'),
      date: DateTime.now(),
      statement: 'استبدال $points نقطة ولاء بخصم ${safeVal.toStringAsFixed(2)} ر.س للعميل $clientName${reason.isNotEmpty ? ' - $reason' : ''}',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: [
        JournalEntryLine(
          accountId: marketingAcc.id,
          accountCode: marketingAcc.code,
          accountName: marketingAcc.nameAr,
          debit: safeVal,
          credit: 0.0,
          notes: 'تكلفة خصم برنامج الولاء ($points نقطة)',
        ),
        JournalEntryLine(
          accountId: recAcc.id,
          accountCode: recAcc.code,
          accountName: recAcc.nameAr,
          debit: 0.0,
          credit: safeVal,
          notes: 'رصيد خصم مستحق للعميل $clientName',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// ترحيل قيد توريد كواشف ومستهلكات المختبر إلى المخزون
  JournalEntry? recordLabSupplyRestockEntry({
    required String itemName,
    required int quantity,
    required double totalCost,
    required String createdBy,
    String branch = 'المعمل المركزي',
    double vatRate = 0.0,
    String? supplierName,
  }) {
    final safeCost = SafeCast.roundMoney(totalCost);
    if (safeCost <= 0) return null;
    final invAcc = _resolveAccountByCode('11401', 'ACC-140', 'مخزون الأدوية والمستلزمات');
    final supAcc = _resolveAccountByCode('210', 'ACC-210', 'الموردون والدائنون');
    final vatAcc = _resolveAccountByCode('11402', 'ACC-115', 'ضريبة القيمة المضافة المدفوعة (مدخلات)');
    final vatAmt = vatRate > 0 ? SafeCast.roundMoney(safeCost * vatRate) : 0.0;
    final totalPayable = SafeCast.roundMoney(safeCost + vatAmt);

    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-LAB-IN'),
      entryNumber: UniqueIdGenerator.next('JE-LAB-IN'),
      date: DateTime.now(),
      statement: 'إضافة مخزون مختبر ($itemName × $quantity)${supplierName != null && supplierName.isNotEmpty ? ' - المورد: $supplierName' : ''}',
      source: EntrySource.inventory,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: 'CC-23',
      lines: [
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: safeCost,
          credit: 0.0,
          costCenterId: 'CC-23',
          notes: 'توريد مستلزمات/كواشف المختبر',
        ),
        if (vatAmt > 0)
          JournalEntryLine(
            accountId: vatAcc.id,
            accountCode: vatAcc.code,
            accountName: vatAcc.nameAr,
            debit: vatAmt,
            credit: 0.0,
            costCenterId: 'CC-23',
            notes: 'ضريبة مدخلات توريد المختبر',
          ),
        JournalEntryLine(
          accountId: supAcc.id,
          accountCode: supAcc.code,
          accountName: supAcc.nameAr,
          debit: 0.0,
          credit: totalPayable,
          notes: 'استحقاق توريد مستلزمات المختبر',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// ترحيل قيد استهلاك محاليل ومستلزمات المختبر (تكلفة المبيعات مقابل المخزون)
  JournalEntry? recordLabConsumptionEntry({
    required String referenceId,
    required String itemName,
    required double totalCost,
    required String createdBy,
    String branch = 'المعمل المركزي',
    String? invoiceId,
  }) {
    if (totalCost <= 0) return null;
    final labCogsAcc = _resolveAccountByCode('520', 'ACC-520', 'تكلفة المحاليل والمستلزمات المخبرية');
    final invAcc = _resolveAccountByCode('11401', 'ACC-140', 'مخزون الأدوية والمستلزمات');
    final je = JournalEntry(
      id: UniqueIdGenerator.next('JE-LAB-USE'),
      entryNumber: 'JE-LAB-$referenceId',
      date: DateTime.now(),
      statement: 'استهلاك كواشف ومستلزمات المختبر ($itemName) - مرجع $referenceId'
          '${invoiceId == null ? '' : ' - فاتورة ($invoiceId)'}',
      source: EntrySource.inventory,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: 'CC-23',
      lines: [
        JournalEntryLine(
          accountId: labCogsAcc.id,
          accountCode: labCogsAcc.code,
          accountName: labCogsAcc.nameAr,
          debit: totalCost,
          credit: 0.0,
          costCenterId: 'CC-23',
          notes: 'تحميل تكلفة التشغيل المخبري',
        ),
        JournalEntryLine(
          accountId: invAcc.id,
          accountCode: invAcc.code,
          accountName: invAcc.nameAr,
          debit: 0.0,
          credit: totalCost,
          costCenterId: 'CC-23',
          notes: 'تخفيض مخزون المختبر عند الاستهلاك',
        ),
      ],
    );
    addJournalEntry(je);
    return je;
  }

  /// عكس جميع القيود المرحلة المرتبطة برقم مرجعي (فاتورة أو طلب صيدلية) عند الإلغاء
  int reverseEntriesForReference({
    required String referenceId,
    required String userId,
    required String reason,
    Iterable<String> additionalReferences = const [],
    bool preserveLabConsumption = false,
  }) {
    final references = {referenceId, ...additionalReferences}
        .map((ref) => ref.trim()).where((ref) => ref.isNotEmpty);
    final patterns = {
      for (final ref in references)
        ref: RegExp('(^|[^A-Za-z0-9_-])${RegExp.escape(ref)}(?=[^A-Za-z0-9_-]|\$)'),
    };
    final targets = _journalEntries
        .where((e) =>
            e.status == EntryStatus.posted &&
            !e.entryNumber.startsWith('JE-REV-') &&
            !(preserveLabConsumption && e.source == EntrySource.inventory &&
                e.entryNumber.startsWith('JE-LAB-')) &&
            patterns.entries.any((match) {
              final ref = match.key;
              return e.entryNumber == 'JE-$ref' ||
                e.entryNumber == 'JE-REC-$ref' ||
                e.entryNumber.startsWith('JE-REC-$ref-') ||
                e.entryNumber == 'JE-LAB-$ref' ||
                e.entryNumber.startsWith('JE-$ref-ADD-') ||
                e.entryNumber.startsWith('CN-$ref-') ||
                match.value.hasMatch(e.statement);
            }) &&
            !isJournalEntryReversed(e.entryNumber))
        .toList();
    final now = DateTime.now();
    if (targets.isNotEmpty && isPeriodClosed(now)) {
      throw Exception('الفترة المحاسبية الحالية مقفلة');
    }
    final reversals = <JournalEntry>[];
    for (final entry in targets) {
      if (isPeriodClosed(entry.date)) {
        throw Exception('القيد ${entry.entryNumber} في فترة محاسبية مقفلة');
      }
      final reversal = AccountingEngine.createReverseEntry(
        originalEntry: entry,
        reversedByUserId: userId,
        reason: reason,
        date: now,
      );
      if (!AccountingEngine.validateJournalEntry(reversal, accounts: _accounts)) {
        throw Exception('تعذر عكس القيد ${entry.entryNumber}، راجع دليل الحسابات');
      }
      reversals.add(reversal);
    }
    for (final reversal in reversals) {
      addJournalEntry(reversal);
    }
    return reversals.length;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 8. ANALYTIC ACCOUNTING (المحاسبة التحليلية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<AnalyticPlan> _analyticPlans = [
    AnalyticPlan(
      id: 'AP-01',
      code: 'ANL-CC',
      nameAr: 'مراكز التكلفة',
      nameEn: 'Cost Centers',
      type: AnalyticPlanType.custom,
      defaultApplicability: AnalyticApplicability.always,
      color: 0xFF0F6224,
    ),
    AnalyticPlan(
      id: 'AP-02',
      code: 'ANL-PROJ',
      nameAr: 'المشاريع',
      nameEn: 'Projects',
      type: AnalyticPlanType.project,
      defaultApplicability: AnalyticApplicability.optional,
      color: 0xFF1E88E5,
    ),
    AnalyticPlan(
      id: 'AP-03',
      code: 'ANL-DEPT',
      nameAr: 'الأقسام',
      nameEn: 'Departments',
      type: AnalyticPlanType.department,
      defaultApplicability: AnalyticApplicability.always,
      color: 0xFF43A047,
    ),
  ];

  final List<AnalyticAccount> _analyticAccounts = [
    AnalyticAccount(
      id: 'AA-01',
      planId: 'AP-01',
      code: 'CC-ADM',
      nameAr: 'الإدارة العامة',
      nameEn: 'General Administration',
      color: 0xFF0F6224,
      budgetedAmount: 50000.0,
    ),
    AnalyticAccount(
      id: 'AA-02',
      planId: 'AP-01',
      code: 'CC-CLINIC',
      nameAr: 'العيادات البيطرية',
      nameEn: 'Veterinary Clinics',
      color: 0xFF1E88E5,
      budgetedAmount: 120000.0,
    ),
    AnalyticAccount(
      id: 'AA-03',
      planId: 'AP-01',
      code: 'CC-PHARM',
      nameAr: 'الصيدلية',
      nameEn: 'Pharmacy',
      color: 0xFF43A047,
      budgetedAmount: 80000.0,
    ),
    AnalyticAccount(
      id: 'AA-04',
      planId: 'AP-01',
      code: 'CC-LAB',
      nameAr: 'المختبر',
      nameEn: 'Laboratory',
      color: 0xFFFFB300,
      budgetedAmount: 60000.0,
    ),
    AnalyticAccount(
      id: 'AA-05',
      planId: 'AP-02',
      code: 'PRJ-MOBILE',
      nameAr: 'مشروع العيادة المتنقلة',
      nameEn: 'Mobile Clinic Project',
      color: 0xFF8E24AA,
      budgetedAmount: 200000.0,
    ),
    AnalyticAccount(
      id: 'AA-06',
      planId: 'AP-03',
      code: 'DEPT-HR',
      nameAr: 'الموارد البشرية',
      nameEn: 'Human Resources',
      color: 0xFFE53935,
      budgetedAmount: 90000.0,
    ),
  ];

  final List<AnalyticLine> _analyticLines = [];

  List<AnalyticPlan> get analyticPlans => List.unmodifiable(_analyticPlans);
  List<AnalyticAccount> get analyticAccounts => List.unmodifiable(_analyticAccounts);
  List<AnalyticLine> get analyticLines => List.unmodifiable(_analyticLines);

  void addAnalyticPlan(AnalyticPlan plan) {
    _analyticPlans.add(plan);
    notifyListeners();
  }

  void addAnalyticAccount(AnalyticAccount account) {
    _analyticAccounts.add(account);
    notifyListeners();
  }

  void addAnalyticLine(AnalyticLine line) {
    _analyticLines.add(line);
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 9. BANK RECONCILIATION (مطابقة البنك)
  // ──────────────────────────────────────────────────────────────────────────
  final List<BankStatement> _bankStatements = [
    BankStatement(
      id: 'BS-001',
      accountId: 'ACC-121',
      accountName: 'البنك الأهلي السعودي (SNB)',
      statementNumber: 'SNB-2026-08',
      statementDate: DateTime(2026, 8, 31),
      startDate: DateTime(2026, 8, 1),
      endDate: DateTime(2026, 8, 31),
      openingBalance: 180000.0,
      closingBalance: 185000.0,
      currencyCode: 'SAR',
      source: BankStatementSource.manual,
      createdBy: 'system',
      lines: [
        BankStatementLine(
          id: 'BSL-001',
          statementId: 'BS-001',
          date: DateTime(2026, 8, 5),
          description: 'تحويل من العميل الشيخ منصور',
          reference: 'TXN-001',
          amount: 15000.0,
          balance: 195000.0,
          type: BankTransactionType.credit,
          status: ReconciliationStatus.unreconciled,
        ),
        BankStatementLine(
          id: 'BSL-002',
          statementId: 'BS-001',
          date: DateTime(2026, 8, 15),
          description: 'دفع فاتورة الكهرباء',
          reference: 'TXN-002',
          amount: -2500.0,
          balance: 192500.0,
          type: BankTransactionType.debit,
          status: ReconciliationStatus.unreconciled,
        ),
        BankStatementLine(
          id: 'BSL-003',
          statementId: 'BS-001',
          date: DateTime(2026, 8, 20),
          description: 'رسوم بنكية شهرية',
          reference: 'FEE-001',
          amount: -50.0,
          balance: 192450.0,
          type: BankTransactionType.debit,
          status: ReconciliationStatus.unreconciled,
        ),
      ],
    ),
    BankStatement(
      id: 'BS-002',
      accountId: 'ACC-122',
      accountName: 'مصرف الراجحي',
      statementNumber: 'RAJ-2026-08',
      statementDate: DateTime(2026, 8, 31),
      startDate: DateTime(2026, 8, 1),
      endDate: DateTime(2026, 8, 31),
      openingBalance: 315000.0,
      closingBalance: 320000.0,
      currencyCode: 'SAR',
      source: BankStatementSource.manual,
      createdBy: 'system',
      lines: [
        BankStatementLine(
          id: 'BSL-004',
          statementId: 'BS-002',
          date: DateTime(2026, 8, 10),
          description: 'تحويل مورد الأدوية',
          reference: 'TXN-003',
          amount: -8000.0,
          balance: 307000.0,
          type: BankTransactionType.debit,
          status: ReconciliationStatus.unreconciled,
        ),
        BankStatementLine(
          id: 'BSL-005',
          statementId: 'BS-002',
          date: DateTime(2026, 8, 25),
          description: 'إيداع نقدي',
          reference: 'DEP-001',
          amount: 13000.0,
          balance: 320000.0,
          type: BankTransactionType.credit,
          status: ReconciliationStatus.unreconciled,
        ),
      ],
    ),
  ];

  final List<ReconciliationSession> _reconciliationSessions = [];

  List<BankStatement> get bankStatements => List.unmodifiable(_bankStatements);
  List<ReconciliationSession> get reconciliationSessions => List.unmodifiable(_reconciliationSessions);

  void addBankStatement(BankStatement statement) {
    _bankStatements.add(statement);
    notifyListeners();
  }

  ReconciliationSession? startReconciliation(String bankAccountId, DateTime statementDate, String userId) {
    final targetDay = DateTime(statementDate.year, statementDate.month, statementDate.day);
    final statement = _bankStatements.firstWhere(
      (s) =>
          s.bankAccountId == bankAccountId &&
          s.date.year == targetDay.year &&
          s.date.month == targetDay.month &&
          s.date.day == targetDay.day,
      orElse: () => throw Exception('لا يوجد كشف بنكي لهذا الحساب والتاريخ'),
    );

    final double glBookBalance = getAccountById(bankAccountId)?.balance ?? statement.openingBalance;
    final startDay = DateTime(statement.startDate.year, statement.startDate.month, statement.startDate.day);
    final endDay = DateTime(statement.endDate.year, statement.endDate.month, statement.endDate.day);

    final bookLines = _journalEntries
        .where((je) {
          if (je.status != EntryStatus.posted) return false;
          final jeDay = DateTime(je.date.year, je.date.month, je.date.day);
          return !jeDay.isBefore(startDay) &&
              !jeDay.isAfter(endDay) &&
              je.lines.any((l) => l.accountId == bankAccountId);
        })
        .expand((je) => je.lines.where((line) => line.accountId == bankAccountId))
        .map((l) => l.id)
        .toList();

    final session = ReconciliationSession(
      id: UniqueIdGenerator.next('REC'),
      bankAccountId: statement.bankAccountId,
      bankAccountName: statement.bankAccountName,
      bankStatementId: statement.id,
      periodStart: statement.startDate,
      periodEnd: statement.endDate,
      bookBalance: SafeCast.roundMoney(glBookBalance),
      bankBalance: SafeCast.roundMoney(statement.closingBalance),
      difference: SafeCast.roundMoney(statement.closingBalance - glBookBalance),
      startedBy: userId,
      startedAt: DateTime.now(),
      status: ReconciliationStatus.inProgress,
      matchedLines: [],
      unmatchedBankLines: statement.lines.map((l) => l.id).toList(),
      unmatchedBookLines: bookLines,
    );

    _reconciliationSessions.add(session);
    notifyListeners();
    return session;
  }

  void matchReconciliationLines(String sessionId, List<String> bankLineIds, List<String> bookLineIds, String userId) {
    final idx = _reconciliationSessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    final session = _reconciliationSessions[idx];
    final stmtIdx = _bankStatements.indexWhere((s) => s.id == session.bankStatementId);

    for (int i = 0; i < bankLineIds.length; i++) {
      final bankId = bankLineIds[i];
      final bookId = bookLineIds.isEmpty
          ? ''
          : (i < bookLineIds.length ? bookLineIds[i] : bookLineIds.first);

      session.unmatchedBankLines.remove(bankId);
      if (bookId.isNotEmpty) {
        session.unmatchedBookLines.remove(bookId);
      }

      if (stmtIdx != -1) {
        final lineIdx = _bankStatements[stmtIdx].lines.indexWhere((l) => l.id == bankId);
        if (lineIdx != -1) {
          _bankStatements[stmtIdx].lines[lineIdx].status = ReconciliationStatus.matched;
        }
      }

      final match = ReconciliationMatch(
        id: UniqueIdGenerator.next('RM'),
        bankStatementLineId: bankId,
        journalEntryLineId: bookId,
        matchedBy: userId,
        matchedAt: DateTime.now(),
        matchType: ReconciliationMatchType.exact,
      );
      session.matchedLines.add(match);
    }

    if (stmtIdx != -1) {
      final double remainingBankDiff = _bankStatements[stmtIdx].lines
          .where((l) => session.unmatchedBankLines.contains(l.id))
          .fold(0.0, (s, l) => s + l.amount);
      session.difference = SafeCast.roundMoney(remainingBankDiff);
    }
    notifyListeners();
  }

  void completeReconciliation(String sessionId, String userId, {bool force = false}) {
    final idx = _reconciliationSessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    final session = _reconciliationSessions[idx];
    if (!force && (session.unmatchedBankLines.isNotEmpty || session.difference.abs() >= 0.01)) {
      throw Exception(
          'لا يمكن إتمام التسوية البنكية لوجود حركات غير مطابقة أو فرق بقيمة ${session.difference.toStringAsFixed(2)} ر.س');
    }
    _reconciliationSessions[idx].status = ReconciliationStatus.completed;
    _reconciliationSessions[idx].completedBy = userId;
    _reconciliationSessions[idx].completedAt = DateTime.now();
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 10. DEFERRALS & ACCRUALS (الإيرادات/المصروفات المقدمة والمستحقة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<DeferralTemplate> _deferralTemplates = [
    DeferralTemplate(
      id: 'DT-01',
      code: 'DEF-PREPAID-RENT',
      nameAr: 'إيجار مقدم شهري',
      nameEn: 'Monthly Prepaid Rent',
      type: DeferralType.prepaidExpense,
      revenueOrExpenseAccountId: 'ACC-620',
      balanceSheetAccountId: 'ACC-116',
      totalMonths: 12,
      description: 'إيجار شهري مقدم',
      isActive: true,
      defaultDebitAccountId: 'ACC-116',
      defaultDebitAccountCode: '11403',
      defaultDebitAccountName: 'مصروفات مدفوعة مقدماً',
      defaultCreditAccountId: 'ACC-620',
      defaultCreditAccountCode: '620',
      defaultCreditAccountName: 'إيجارات المقرات والأفرع',
      method: DeferralMethod.straightLine,
      numberOfPeriods: 12,
      frequency: DeferralFrequency.monthly,
    ),
    DeferralTemplate(
      id: 'DT-02',
      code: 'DEF-PREPAID-INSURANCE',
      nameAr: 'تأمين مقدم سنوي',
      nameEn: 'Annual Prepaid Insurance',
      type: DeferralType.prepaidExpense,
      revenueOrExpenseAccountId: 'ACC-680',
      balanceSheetAccountId: 'ACC-116',
      totalMonths: 12,
      description: 'تأمين سنوي مقدم',
      isActive: true,
      defaultDebitAccountId: 'ACC-116',
      defaultDebitAccountCode: '11403',
      defaultDebitAccountName: 'مصروفات مدفوعة مقدماً',
      defaultCreditAccountId: 'ACC-680',
      defaultCreditAccountCode: '680',
      defaultCreditAccountName: 'مصروفات عمومية وإدارية أخرى',
      method: DeferralMethod.straightLine,
      numberOfPeriods: 12,
      frequency: DeferralFrequency.monthly,
    ),
    DeferralTemplate(
      id: 'DT-03',
      code: 'DEF-UNEARNED-REVENUE',
      nameAr: 'إيرادات غير محققة (اشتراكات)',
      nameEn: 'Unearned Revenue (Subscriptions)',
      type: DeferralType.unearnedRevenue,
      revenueOrExpenseAccountId: 'ACC-450',
      balanceSheetAccountId: 'ACC-252',
      totalMonths: 12,
      description: 'إيرادات اشتراكات مقدمة',
      isActive: true,
      defaultDebitAccountId: 'ACC-252',
      defaultDebitAccountCode: '252',
      defaultDebitAccountName: 'إيرادات مؤجلة / غير محققة',
      defaultCreditAccountId: 'ACC-450',
      defaultCreditAccountCode: '450',
      defaultCreditAccountName: 'إيرادات أخرى واستشارات',
      method: DeferralMethod.straightLine,
      numberOfPeriods: 12,
      frequency: DeferralFrequency.monthly,
    ),
  ];

  final List<DeferralEntry> _deferralEntries = [];
  final List<DeferralSchedule> _deferralSchedules = [];

  List<DeferralTemplate> get deferralTemplates => List.unmodifiable(_deferralTemplates);
  List<DeferralEntry> get deferralEntries => List.unmodifiable(_deferralEntries);
  List<DeferralSchedule> get deferralSchedules => List.unmodifiable(_deferralSchedules);

  void addDeferralTemplate(DeferralTemplate template) {
    _deferralTemplates.add(template);
    notifyListeners();
  }

  static DateTime _addMonthsClamped(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final daysInTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > daysInTargetMonth ? daysInTargetMonth : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  DeferralEntry createDeferralEntry({
    required String templateId,
    required String reference,
    required String description,
    required double totalAmount,
    required DateTime startDate,
    String? analyticDistribution,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
  }) {
    if (totalAmount <= 0) {
      throw Exception('المبلغ المؤجل يجب أن يكون أكبر من الصفر');
    }
    final template = _deferralTemplates.firstWhere((t) => t.id == templateId);
    final defNum = UniqueIdGenerator.next('DEF');
    final safeTotal = SafeCast.roundMoney(totalAmount);
    final entry = DeferralEntry(
      id: UniqueIdGenerator.next('DE'),
      deferralNumber: defNum,
      template: template,
      type: template.type,
      reference: reference,
      description: description,
      totalAmount: safeTotal,
      startDate: startDate,
      endDate: _addMonthsClamped(startDate, template.numberOfPeriods),
      status: DeferralStatus.active,
      analyticDistribution: analyticDistribution,
      createdBy: createdBy,
      branch: branch,
    );

    final schedulesForEntry = <DeferralSchedule>[];
    final periodsCount = template.numberOfPeriods <= 0 ? 1 : template.numberOfPeriods;
    final basePerPeriod = SafeCast.roundMoney(safeTotal / periodsCount);
    double allocated = 0.0;
    for (int i = 0; i < periodsCount; i++) {
      final monthsStep = template.frequency == DeferralFrequency.monthly
          ? (i + 1)
          : template.frequency == DeferralFrequency.quarterly
              ? ((i + 1) * 3)
              : ((i + 1) * 12);
      final periodDate = _addMonthsClamped(startDate, monthsStep);
      final periodAmt = (i == periodsCount - 1)
          ? SafeCast.roundMoney(safeTotal - allocated)
          : basePerPeriod;
      allocated += periodAmt;

      schedulesForEntry.add(DeferralSchedule(
        id: UniqueIdGenerator.next('DS'),
        deferralEntryId: entry.id,
        periodIndex: i + 1,
        scheduledDate: periodDate,
        amount: periodAmt,
        status: DeferralScheduleStatus.pendingRecognition,
      ));
    }

    // Create initial reclassification/booking JE (sets up Prepaid Asset or Unearned Revenue)
    final je = AccountingEngine.createDeferralInitialEntry(
      deferralId: entry.id,
      deferralNumber: entry.deferralNumber,
      type: entry.type,
      totalAmount: safeTotal,
      currencyCode: entry.currencyCode,
      exchangeRate: entry.exchangeRate,
      partyName: reference,
      revenueOrExpenseAccountId: template.revenueOrExpenseAccountId,
      revenueOrExpenseAccountCode: template.defaultCreditAccountCode,
      revenueOrExpenseAccountName: template.defaultCreditAccountName,
      balanceSheetAccountId: template.balanceSheetAccountId,
      balanceSheetAccountCode: template.defaultDebitAccountCode,
      balanceSheetAccountName: template.defaultDebitAccountName,
      branch: branch,
      costCenter: '',
      createdBy: createdBy,
    );
    addJournalEntry(je);
    _deferralEntries.add(entry);
    _deferralSchedules.addAll(schedulesForEntry);

    notifyListeners();
    return entry;
  }

  void recognizeDeferralPeriod(String deferralEntryId, int periodIndex, String userId) {
    final entryIdx = _deferralEntries.indexWhere((e) => e.id == deferralEntryId);
    if (entryIdx == -1) return;
    final scheduleIdx = _deferralSchedules.indexWhere(
        (s) => s.deferralEntryId == deferralEntryId && s.periodIndex == periodIndex);
    if (scheduleIdx == -1) return;
    final schedule = _deferralSchedules[scheduleIdx];
    if (schedule.status == DeferralScheduleStatus.recognized) {
      throw Exception('تم إثبات الفترة المؤجلة #$periodIndex مسبقاً');
    }
    final entry = _deferralEntries[entryIdx];
    final template = _deferralTemplates.firstWhere((t) => t.id == entry.templateId);

    final je = AccountingEngine.createDeferralRecognitionEntry(
      template: template,
      deferralEntry: entry,
      schedule: [schedule],
      periodName: '${schedule.scheduledDate.year}-${schedule.scheduledDate.month.toString().padLeft(2, '0')}',
      createdBy: userId,
      branch: entry.branch,
      costCenter: '',
      analyticDistribution: entry.analyticDistribution,
    );
    addJournalEntry(je);

    _deferralSchedules[scheduleIdx].status = DeferralScheduleStatus.recognized;
    _deferralSchedules[scheduleIdx].recognizedAt = DateTime.now();
    _deferralSchedules[scheduleIdx].journalEntryId = je.id;

    final allSchedules = _deferralSchedules.where((s) => s.deferralEntryId == deferralEntryId).toList();
    if (allSchedules.every((s) => s.status == DeferralScheduleStatus.recognized)) {
      _deferralEntries[entryIdx].status = DeferralStatus.fullyRecognized;
    }

    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 11. BUDGETS & BUDGET CONTROL (الموازنات والرقابة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Budget> _budgets = [
    Budget(
      id: 'BUD-2026',
      code: 'BUD-2026',
      nameAr: 'موازنة 2026 التشغيلية',
      nameEn: '2026 Operating Budget',
      fiscalYear: 2026,
      status: BudgetStatus.active,
      totalAmount: 2500000.0,
      lines: [],
    ),
  ];

  final List<BudgetLine> _budgetLines = [
    BudgetLine(id: 'BL-01', budgetId: 'BUD-2026', accountId: 'ACC-610', accountCode: '610', accountName: 'رواتب وأجور', budgetedAmount: 85000.0, actualAmount: 85000.0, period: '2026-08', costCenterId: 'CC-20'),
    BudgetLine(id: 'BL-02', budgetId: 'BUD-2026', accountId: 'ACC-620', accountCode: '620', accountName: 'إيجارات', budgetedAmount: 15000.0, actualAmount: 15000.0, period: '2026-08', costCenterId: 'CC-20'),
    BudgetLine(id: 'BL-03', budgetId: 'BUD-2026', accountId: 'ACC-630', accountCode: '630', accountName: 'كهرباء ومياه', budgetedAmount: 2500.0, actualAmount: 2500.0, period: '2026-08', costCenterId: 'CC-20'),
    BudgetLine(id: 'BL-04', budgetId: 'BUD-2026', accountId: 'ACC-650', accountCode: '650', accountName: 'تسويق', budgetedAmount: 3500.0, actualAmount: 3500.0, period: '2026-08', costCenterId: 'CC-20'),
    BudgetLine(id: 'BL-05', budgetId: 'BUD-2026', accountId: 'ACC-510', accountCode: '510', accountName: 'تكلفة أدوية', budgetedAmount: 42000.0, actualAmount: 42000.0, period: '2026-08', costCenterId: 'CC-22'),
    BudgetLine(id: 'BL-06', budgetId: 'BUD-2026', accountId: 'ACC-520', accountCode: '520', accountName: 'تكلفة مختبر', budgetedAmount: 28000.0, actualAmount: 28000.0, period: '2026-08', costCenterId: 'CC-23'),
  ];

  List<Budget> get budgets => List.unmodifiable(_budgets);
  List<BudgetLine> get budgetLines => List.unmodifiable(_budgetLines);

  void addBudget(Budget budget) {
    _budgets.add(budget);
    notifyListeners();
  }

  void addBudgetLine(BudgetLine line) {
    _budgetLines.add(line);
    notifyListeners();
  }

  Map<String, dynamic> getBudgetVariance(String budgetId, {String? period, String? costCenterId}) {
    var lines = _budgetLines.where((l) => l.budgetId == budgetId);
    if (period != null) lines = lines.where((l) => l.period == period);
    if (costCenterId != null) lines = lines.where((l) => l.costCenterId == costCenterId);

    double totalBudgeted = 0.0;
    double totalActual = 0.0;
    List<Map<String, dynamic>> variances = [];

    for (var line in lines) {
      totalBudgeted += line.budgetedAmount;
      totalActual += line.actualAmount;
      double variance = line.budgetedAmount - line.actualAmount;
      double variancePct = line.budgetedAmount != 0 ? (variance / line.budgetedAmount) * 100 : 0;

      variances.add({
        'accountCode': line.accountCode,
        'accountName': line.accountName,
        'budgeted': line.budgetedAmount,
        'actual': line.actualAmount,
        'variance': variance,
        'variancePct': variancePct,
        'status': variance >= 0 ? 'ضمن الموازنة' : 'تجاوز الموازنة',
      });
    }

    return {
      'totalBudgeted': totalBudgeted,
      'totalActual': totalActual,
      'totalVariance': totalBudgeted - totalActual,
      'totalVariancePct': totalBudgeted != 0 ? ((totalBudgeted - totalActual) / totalBudgeted) * 100 : 0,
      'lines': variances,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 12. INTERCOMPANY ACCOUNTING (الحسابات بين الشركات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<CompanyEntity> _companyEntities = [
    CompanyEntity(id: 'COMP-01', code: 'VET-MAIN', nameAr: 'مستشفى المبادئ البيطري - الرئيسي', nameEn: 'Veterinary Principles Hospital - Main', isParent: true, baseCurrency: 'SAR', address: 'حفر الباطن، المملكة العربية السعودية', vatNumber: '300000000000003', commercialRegNumber: '1010123456', isActive: true),
    CompanyEntity(id: 'COMP-02', code: 'VET-BRANCH', nameAr: 'مستشفى المبادئ البيطري - فرع الصناعية', nameEn: 'Veterinary Principles Hospital - Industrial Branch', parentId: 'COMP-01', baseCurrency: 'SAR', address: 'حي الصناعية، حفر الباطن، المملكة العربية السعودية', vatNumber: '300000000000004', commercialRegNumber: '1010123457', isActive: true),
    CompanyEntity(id: 'COMP-03', code: 'VET-PHARM', nameAr: 'صيدلية المبادئ البيطرية', nameEn: 'Veterinary Principles Pharmacy', parentId: 'COMP-01', baseCurrency: 'SAR', address: 'حفر الباطن، المملكة العربية السعودية', vatNumber: '300000000000005', commercialRegNumber: '1010123458', isActive: true),
  ];

  final List<IntercompanyAccount> _intercompanyAccounts = [
    IntercompanyAccount(id: 'ICA-01', fromCompanyId: 'COMP-01', toCompanyId: 'COMP-02', receivableAccountId: 'ACC-130', payableAccountId: 'ACC-210', currency: 'SAR', isActive: true),
    IntercompanyAccount(id: 'ICA-02', fromCompanyId: 'COMP-01', toCompanyId: 'COMP-03', receivableAccountId: 'ACC-130', payableAccountId: 'ACC-210', currency: 'SAR', isActive: true),
    IntercompanyAccount(id: 'ICA-03', fromCompanyId: 'COMP-02', toCompanyId: 'COMP-03', receivableAccountId: 'ACC-130', payableAccountId: 'ACC-210', currency: 'SAR', isActive: true),
  ];

  final List<IntercompanyTransaction> _intercompanyTransactions = [];

  List<CompanyEntity> get companyEntities => List.unmodifiable(_companyEntities);
  List<IntercompanyAccount> get intercompanyAccounts => List.unmodifiable(_intercompanyAccounts);
  List<IntercompanyTransaction> get intercompanyTransactions => List.unmodifiable(_intercompanyTransactions);

  void addCompanyEntity(CompanyEntity company) {
    _companyEntities.add(company);
    notifyListeners();
  }

  void addIntercompanyAccount(IntercompanyAccount account) {
    _intercompanyAccounts.add(account);
    notifyListeners();
  }

  IntercompanyTransaction createIntercompanyTransaction({
    required String fromCompanyId,
    required String toCompanyId,
    required String description,
    required double amount,
    required String currency,
    required DateTime date,
    required String createdBy,
    List<AnalyticLine>? analyticLines,
  }) {
    if (amount <= 0) {
      throw Exception('مبلغ المعاملة بين الشركات يجب أن يكون أكبر من الصفر');
    }
    if (fromCompanyId == toCompanyId) {
      throw Exception('يجب اختيار شركتين أو فرعين مختلفين للمعاملة البينية');
    }
    final icAccount = _intercompanyAccounts.firstWhere(
      (a) => a.fromCompanyId == fromCompanyId && a.toCompanyId == toCompanyId && a.isActive,
      orElse: () => throw Exception('حساب بين شركات غير موجود أو غير نشط'),
    );

    final ictId = UniqueIdGenerator.next('ICT');
    final recAcc = getAccountById(icAccount.receivableAccountId) ?? getAccountByCode('11301')!;
    final payAcc = getAccountById(icAccount.payableAccountId) ?? getAccountByCode('210')!;
    final double fxRate = convertAmount(1.0, currency, 'SAR', date: date);

    final fromJe = AccountingEngine.createIntercompanyEntry(
      fromCompanyId: fromCompanyId,
      toCompanyId: toCompanyId,
      isFromEntity: true,
      receivableAccountId: recAcc.id,
      receivableAccountCode: recAcc.code,
      receivableAccountName: recAcc.nameAr,
      payableAccountId: payAcc.id,
      payableAccountCode: payAcc.code,
      payableAccountName: payAcc.nameAr,
      amount: amount,
      currency: currency,
      exchangeRate: fxRate,
      description: description,
      transactionId: ictId,
      date: date,
      createdBy: createdBy,
      branch: 'الفرع الرئيسي',
    );
    addJournalEntry(fromJe);

    final toJe = AccountingEngine.createIntercompanyEntry(
      fromCompanyId: fromCompanyId,
      toCompanyId: toCompanyId,
      isFromEntity: false,
      receivableAccountId: recAcc.id,
      receivableAccountCode: recAcc.code,
      receivableAccountName: recAcc.nameAr,
      payableAccountId: payAcc.id,
      payableAccountCode: payAcc.code,
      payableAccountName: payAcc.nameAr,
      amount: amount,
      currency: currency,
      exchangeRate: fxRate,
      description: '$description (طرف مقابل)',
      transactionId: ictId,
      date: date,
      createdBy: createdBy,
      branch: 'فرع حي الصناعية',
    );
    addJournalEntry(toJe);

    final transaction = IntercompanyTransaction(
      id: ictId,
      fromCompanyId: fromCompanyId,
      toCompanyId: toCompanyId,
      intercompanyAccountId: icAccount.id,
      description: description,
      amount: SafeCast.roundMoney(amount),
      currency: currency,
      date: date,
      status: IntercompanyStatus.matched,
      createdBy: createdBy,
      fromEntityEntryId: fromJe.id,
      toEntityEntryId: toJe.id,
      analyticLines: analyticLines ?? [],
    );

    _intercompanyTransactions.add(transaction);
    notifyListeners();

    return transaction;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 13. RECURRING JOURNAL ENTRIES (القيود الدورية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<RecurringJournalTemplate> _recurringTemplates = [
    RecurringJournalTemplate(
      id: 'RJT-01',
      code: 'RJT-RENT',
      nameAr: 'قيد إيجار شهري',
      nameEn: 'Monthly Rent Entry',
      description: 'قيد تلقائي لإيجار الفروع شهرياً',
      frequency: RecurrenceFrequency.monthly,
      dayOfMonth: 1,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      isActive: true,
      lines: [
        RecurringLineTemplate(
          id: 'RLT-01',
          templateId: 'RJT-01',
          accountId: 'ACC-620',
          accountCode: '620',
          accountName: 'إيجارات المقرات والأفرع',
          debitPercent: 100.0,
          creditPercent: 0.0,
        ),
        RecurringLineTemplate(
          id: 'RLT-02',
          templateId: 'RJT-01',
          accountId: 'ACC-121',
          accountCode: '11201',
          accountName: 'البنك الأهلي السعودي (SNB)',
          debitPercent: 0.0,
          creditPercent: 100.0,
        ),
      ],
    ),
    RecurringJournalTemplate(
      id: 'RJT-02',
      code: 'RJT-DEPREC',
      nameAr: 'قيد إهلاك شهري',
      nameEn: 'Monthly Depreciation Entry',
      description: 'قيد إهلاك الأصول الثابتة الشهري',
      frequency: RecurrenceFrequency.monthly,
      dayOfMonth: 28,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      isActive: true,
      lines: [
        RecurringLineTemplate(
          id: 'RLT-03',
          templateId: 'RJT-02',
          accountId: 'ACC-670',
          accountCode: '670',
          accountName: 'مصروف إهلاك الأصول الثابتة',
          debitPercent: 100.0,
          creditPercent: 0.0,
        ),
        RecurringLineTemplate(
          id: 'RLT-04',
          templateId: 'RJT-02',
          accountId: 'ACC-156',
          accountCode: '12201',
          accountName: 'مجمع إهلاك الأصول الثابتة',
          debitPercent: 0.0,
          creditPercent: 100.0,
        ),
      ],
    ),
  ];

  List<RecurringJournalTemplate> get recurringTemplates => List.unmodifiable(_recurringTemplates);

  void addRecurringTemplate(RecurringJournalTemplate template) {
    _recurringTemplates.add(template);
    notifyListeners();
  }

  void processRecurringEntries(DateTime processDate, String userId) {
    final targetDay = DateTime(processDate.year, processDate.month, processDate.day);
    for (var template in _recurringTemplates.where((t) => t.isActive)) {
      if (template.endDate != null && targetDay.isAfter(template.endDate!)) continue;
      if (targetDay.isBefore(template.startDate)) continue;

      final alreadyProcessedForDay = _journalEntries.any((e) =>
          e.recurringTemplateId == template.id &&
          e.status != EntryStatus.cancelled &&
          e.date.year == targetDay.year &&
          e.date.month == targetDay.month &&
          e.date.day == targetDay.day);
      if (alreadyProcessedForDay) continue;

      bool shouldProcess = false;
      switch (template.frequency) {
        case RecurrenceFrequency.daily:
          shouldProcess = true;
          break;
        case RecurrenceFrequency.weekly:
          shouldProcess = processDate.weekday == template.dayOfWeek;
          break;
        case RecurrenceFrequency.monthly:
          shouldProcess = processDate.day == template.dayOfMonth;
          break;
        case RecurrenceFrequency.quarterly:
          shouldProcess = processDate.day == template.dayOfMonth && [1, 4, 7, 10].contains(processDate.month);
          break;
        case RecurrenceFrequency.yearly:
          shouldProcess = processDate.day == template.dayOfMonth && processDate.month == template.startDate.month;
          break;
      }

      if (shouldProcess) {
        final occ = _journalEntries
                .where((e) => e.recurringTemplateId == template.id && e.status != EntryStatus.cancelled)
                .length +
            1;
        final je = AccountingEngine.createRecurringEntry(
          template: template,
          processDate: processDate,
          occurrenceNumber: occ,
          createdBy: userId,
          branch: 'الفرع الرئيسي',
          costCenter: '',
        );
        addJournalEntry(je);
      }
    }
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 14. RECONCILIATION ENGINE (مطابقة الحسابات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<ReconciliationRule> _reconciliationRules = [
    ReconciliationRule(
      id: 'RR-01',
      code: 'RR-EXACT',
      nameAr: 'مطابقة دقيقة',
      nameEn: 'Exact Match',
      description: 'مطابقة الحركات المتطابقة في المبلغ والتاريخ والمرجع',
      matchType: ReconciliationMatchType.exact,
      accountTypes: [AccountType.asset, AccountType.liability],
      isActive: true,
      priority: 1,
      amountTolerance: 0.01,
      dateToleranceDays: 0,
    ),
    ReconciliationRule(
      id: 'RR-02',
      code: 'RR-AMOUNT-DATE',
      nameAr: 'مطابقة المبلغ والتاريخ',
      nameEn: 'Amount & Date Match',
      description: 'مطابقة الحركات بنفس المبلغ وفي نفس اليوم',
      matchType: ReconciliationMatchType.amountDate,
      accountTypes: [AccountType.asset, AccountType.liability],
      isActive: true,
      priority: 2,
      amountTolerance: 0.01,
      dateToleranceDays: 1,
    ),
    ReconciliationRule(
      id: 'RR-03',
      code: 'RR-REFERENCE',
      nameAr: 'مطابقة المرجع',
      nameEn: 'Reference Match',
      description: 'مطابقة الحركات بنفس رقم المرجع',
      matchType: ReconciliationMatchType.reference,
      accountTypes: [AccountType.asset, AccountType.liability, AccountType.revenue, AccountType.expense],
      isActive: true,
      priority: 3,
      amountTolerance: 0.01,
      dateToleranceDays: 7,
    ),
  ];

  final List<ReconciliationMatch> _reconciliationMatches = [];

  List<ReconciliationRule> get reconciliationRules => List.unmodifiable(_reconciliationRules);
  List<ReconciliationMatch> get reconciliationMatches => List.unmodifiable(_reconciliationMatches);

  void addReconciliationRule(ReconciliationRule rule) {
    _reconciliationRules.add(rule);
    notifyListeners();
  }

  List<ReconciliationMatch> runAutoReconciliation({
    required String accountId,
    required DateTime fromDate,
    required DateTime toDate,
    required String userId,
  }) {
    final matches = <ReconciliationMatch>[];
    final rules = _reconciliationRules.where((r) => r.isActive).toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));

    final fromDay = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final toDay = DateTime(toDate.year, toDate.month, toDate.day);

    final bookPairs = <({DateTime entryDate, JournalEntryLine line})>[];
    for (final je in _journalEntries) {
      if (je.status != EntryStatus.posted) continue;
      final jeDay = DateTime(je.date.year, je.date.month, je.date.day);
      if (jeDay.isBefore(fromDay) || jeDay.isAfter(toDay)) continue;
      for (final line in je.lines) {
        if (line.accountId == accountId) {
          bookPairs.add((entryDate: jeDay, line: line));
        }
      }
    }

    final stmtLines = _bankStatements
        .where((s) => s.bankAccountId == accountId)
        .expand((s) => s.lines)
        .where((l) {
          final lDay = DateTime(l.date.year, l.date.month, l.date.day);
          return l.status == ReconciliationStatus.unreconciled &&
              !lDay.isBefore(fromDay) &&
              !lDay.isAfter(toDay);
        })
        .toList();

    final usedBookIds = <String>{};
    final usedBankIds = <String>{};

    for (final rule in rules) {
      for (final bankLine in stmtLines) {
        if (usedBankIds.contains(bankLine.id)) continue;
        for (final pair in bookPairs) {
          final bookLine = pair.line;
          if (usedBookIds.contains(bookLine.id)) continue;
          final bookNet = bookLine.debit - bookLine.credit;
          final amountDiff = (bankLine.amount - bookNet).abs();
          final daysDiff = bankLine.date.difference(pair.entryDate).inDays.abs();

          bool matched = false;
          final amtTol = rule.amountTolerance ?? 0.01;
          final dayTol = rule.dateToleranceDays ?? 0;
          if (rule.matchType == ReconciliationMatchType.exact) {
            matched = amountDiff <= amtTol &&
                daysDiff <= dayTol &&
                bankLine.reference.isNotEmpty &&
                (bookLine.notes ?? '').contains(bankLine.reference);
          } else if (rule.matchType == ReconciliationMatchType.amountDate) {
            matched = amountDiff <= amtTol && daysDiff <= dayTol;
          } else if (rule.matchType == ReconciliationMatchType.reference) {
            matched = bankLine.reference.isNotEmpty &&
                (bookLine.notes ?? '').contains(bankLine.reference) &&
                amountDiff <= amtTol;
          }

          if (matched) {
            usedBankIds.add(bankLine.id);
            usedBookIds.add(bookLine.id);
            bankLine.status = ReconciliationStatus.matched;
            bankLine.matchedJournalEntryId = bookLine.id;
            matches.add(ReconciliationMatch(
              id: UniqueIdGenerator.next('RM'),
              bankStatementLineId: bankLine.id,
              journalEntryLineId: bookLine.id,
              matchedBy: userId,
              matchedAt: DateTime.now(),
              matchType: rule.matchType,
              differenceAmount: SafeCast.roundMoney(amountDiff),
            ));
            break;
          }
        }
      }
    }

    _reconciliationMatches.addAll(matches);
    notifyListeners();
    return matches;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 15. CASH FLOW FORECASTING (التدفقات النقدية المتوقعة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<CashFlowForecast> _cashFlowForecasts = [
    CashFlowForecast(
      id: 'CFF-2026-Q3',
      nameAr: 'توقعات التدفقات النقدية - الربع الثالث 2026',
      nameEn: 'Cash Flow Forecast - Q3 2026',
      startDate: DateTime(2026, 7, 1),
      endDate: DateTime(2026, 9, 30),
      status: ForecastStatus.active,
      currency: 'SAR',
      points: [
        CashFlowForecastPoint(id: 'CFP-01', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 7, 1), type: ForecastType.openingBalance, description: 'رصيد افتتاحي', amount: 500000.0, probability: 1.0),
        CashFlowForecastPoint(id: 'CFP-02', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 7, 15), type: ForecastType.cashInflow, description: 'تحصيلات العملاء المتوقعة', amount: 180000.0, probability: 0.85),
        CashFlowForecastPoint(id: 'CFP-03', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 7, 20), type: ForecastType.cashOutflow, description: 'دفع رواتب يوليو', amount: 85000.0, probability: 1.0),
        CashFlowForecastPoint(id: 'CFP-04', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 7, 25), type: ForecastType.cashOutflow, description: 'دفع موردين', amount: 45000.0, probability: 0.9),
        CashFlowForecastPoint(id: 'CFP-05', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 8, 15), type: ForecastType.cashInflow, description: 'تحصيلات العملاء المتوقعة', amount: 200000.0, probability: 0.8),
        CashFlowForecastPoint(id: 'CFP-06', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 8, 20), type: ForecastType.cashOutflow, description: 'دفع رواتب أغسطس', amount: 85000.0, probability: 1.0),
        CashFlowForecastPoint(id: 'CFP-07', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 9, 15), type: ForecastType.cashInflow, description: 'تحصيلات العملاء المتوقعة', amount: 190000.0, probability: 0.75),
        CashFlowForecastPoint(id: 'CFP-08', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 9, 20), type: ForecastType.cashOutflow, description: 'دفع رواتب سبتمبر', amount: 85000.0, probability: 1.0),
        CashFlowForecastPoint(id: 'CFP-09', forecastId: 'CFF-2026-Q3', date: DateTime(2026, 9, 30), type: ForecastType.closingBalance, description: 'رصيد ختامي متوقع', amount: 510000.0, probability: 0.8),
      ],
    ),
  ];

  List<CashFlowForecast> get cashFlowForecasts => List.unmodifiable(_cashFlowForecasts);

  void addCashFlowForecast(CashFlowForecast forecast) {
    _cashFlowForecasts.add(forecast);
    notifyListeners();
  }

  Map<String, dynamic> getCashFlowProjection(CashFlowForecast forecast) {
    double totalInflow = 0.0;
    double totalOutflow = 0.0;
    double weightedInflow = 0.0;
    double weightedOutflow = 0.0;

    for (var point in forecast.points) {
      if (point.type == ForecastType.cashInflow) {
        totalInflow += point.amount;
        weightedInflow += point.amount * point.probability;
      } else if (point.type == ForecastType.cashOutflow) {
        totalOutflow += point.amount;
        weightedOutflow += point.amount * point.probability;
      }
    }

    double opening = forecast.points.firstWhere((p) => p.type == ForecastType.openingBalance, orElse: () => CashFlowForecastPoint(id: '', forecastId: '', date: DateTime.now(), type: ForecastType.openingBalance, description: '', amount: 0, probability: 1)).amount;
    double closingSeed = forecast.points.firstWhere((p) => p.type == ForecastType.closingBalance, orElse: () => CashFlowForecastPoint(id: '', forecastId: '', date: DateTime.now(), type: ForecastType.closingBalance, description: '', amount: 0, probability: 1)).amount;
    double computedClosing = SafeCast.roundMoney(opening + weightedInflow - weightedOutflow);
    double closing = closingSeed > 0 ? closingSeed : computedClosing;

    return {
      'openingBalance': SafeCast.roundMoney(opening),
      'totalInflow': SafeCast.roundMoney(totalInflow),
      'totalOutflow': SafeCast.roundMoney(totalOutflow),
      'weightedInflow': SafeCast.roundMoney(weightedInflow),
      'weightedOutflow': SafeCast.roundMoney(weightedOutflow),
      'netCashFlow': SafeCast.roundMoney(weightedInflow - weightedOutflow),
      'projectedClosing': computedClosing,
      'targetClosing': closing,
      'variance': SafeCast.roundMoney(closing - computedClosing),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 16. FATOORA E-INVOICING (الفوترة الإلكترونية - زاتكا)
  // ──────────────────────────────────────────────────────────────────────────
  final List<FatooraInvoice> _fatooraInvoices = [];

  List<FatooraInvoice> get fatooraInvoices => List.unmodifiable(_fatooraInvoices);

  FatooraInvoice createFatooraInvoice({
    required String invoiceType,
    required String customerName,
    required String customerVatNumber,
    required String customerAddress,
    required List<FatooraInvoiceLine> lines,
    required DateTime invoiceDate,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
    String revenueAccountCode = '410',
  }) {
    if (lines.isEmpty) {
      throw Exception('لا يمكن إصدار فاتورة إلكترونية بدون بنود');
    }
    double subtotal = 0.0;
    double totalVat = 0.0;
    double totalDiscount = 0.0;

    for (var line in lines) {
      subtotal += line.lineAmount;
      totalVat += line.vatAmount;
      totalDiscount += line.discountAmount;
    }

    subtotal = SafeCast.roundMoney(subtotal);
    totalVat = SafeCast.roundMoney(totalVat);
    totalDiscount = SafeCast.roundMoney(totalDiscount);
    // Note: line.lineAmount is already net of line.discountAmount
    final double totalAmount = SafeCast.roundMoney(subtotal + totalVat);

    final String qrData = ZatcaQrHelper.encodeTlvBase64(
      sellerName: ClinicIdentity.nameAr,
      vatNumber: ClinicIdentity.vatNumber,
      timestamp: invoiceDate,
      totalWithVat: totalAmount,
      vatAmount: totalVat,
    );

    final fiId = UniqueIdGenerator.next('FI');
    final invNo = UniqueIdGenerator.next('FAT');
    final invoice = FatooraInvoice(
      id: fiId,
      invoiceNumber: invNo,
      invoiceType: invoiceType,
      invoiceDate: invoiceDate,
      customerName: customerName,
      customerVatNumber: customerVatNumber,
      customerAddress: customerAddress,
      lines: lines,
      currency: 'SAR',
      subtotal: subtotal,
      totalVat: totalVat,
      totalDiscount: totalDiscount,
      totalAmount: totalAmount,
      qrCodeData: qrData,
      status: FatooraStatus.draft,
      createdBy: createdBy,
      branch: branch,
    );

    final revAcc = getAccountByCode(revenueAccountCode) ?? getAccountByCode('410')!;
    final je = AccountingEngine.createFatooraInvoiceEntry(
      invoice: invoice,
      receivableAccountId: 'ACC-130',
      receivableAccountCode: '11301',
      receivableAccountName: 'العملاء والذمم المدينة',
      revenueAccountId: revAcc.id,
      revenueAccountCode: revAcc.code,
      revenueAccountName: revAcc.nameAr,
      vatAccountId: 'ACC-251',
      vatAccountCode: '251',
      vatAccountName: 'ضريبة القيمة المضافة المحصلة (مخرجات)',
      createdBy: createdBy,
      branch: branch,
      costCenter: '',
      analyticDistribution: '',
    );
    addJournalEntry(je);
    _fatooraInvoices.add(invoice);

    notifyListeners();
    return invoice;
  }

  void signFatooraInvoice(String invoiceId, String signedBy) {
    final idx = _fatooraInvoices.indexWhere((i) => i.id == invoiceId);
    if (idx != -1) {
      _fatooraInvoices[idx].status = FatooraStatus.signed;
      _fatooraInvoices[idx].signedAt = DateTime.now();
      _fatooraInvoices[idx].signedBy = signedBy;
      // Generate cryptographic stamp (placeholder)
      _fatooraInvoices[idx].cryptographicStamp = 'CS-${DateTime.now().millisecondsSinceEpoch}';
      notifyListeners();
    }
  }

  void submitFatooraInvoice(String invoiceId, String submittedBy) {
    final idx = _fatooraInvoices.indexWhere((i) => i.id == invoiceId);
    if (idx != -1) {
      _fatooraInvoices[idx].status = FatooraStatus.submitted;
      _fatooraInvoices[idx].submittedAt = DateTime.now();
      _fatooraInvoices[idx].submittedBy = submittedBy;
      // ZATCA submission would happen here
      _fatooraInvoices[idx].zatcaReference = 'ZATCA-${DateTime.now().millisecondsSinceEpoch}';
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 17. WITHHOLDING TAX (ضريبة الاستقطاع)
  // ──────────────────────────────────────────────────────────────────────────
  final List<WithholdingTaxCertificate> _withholdingTaxCertificates = [];

  List<WithholdingTaxCertificate> get withholdingTaxCertificates => List.unmodifiable(_withholdingTaxCertificates);

  WithholdingTaxCertificate createWithholdingTaxCertificate({
    required String supplierName,
    required String supplierVatNumber,
    required String supplierAddress,
    required String paymentType,
    required double grossAmount,
    required double withholdingRate,
    required DateTime paymentDate,
    required String createdBy,
    String branch = 'الفرع الرئيسي',
    String bankAccountCode = '11201',
  }) {
    final safeGross = SafeCast.roundMoney(grossAmount);
    if (safeGross <= 0 || withholdingRate < 0 || withholdingRate > 100) {
      throw Exception('مبلغ أو نسبة ضريبة الاستقطاع غير صالحة');
    }
    final double withholdingAmount = SafeCast.roundMoney(safeGross * (withholdingRate / 100));
    final double netAmount = SafeCast.roundMoney(safeGross - withholdingAmount);
    final certNo = UniqueIdGenerator.next('WHT');
    final bankAcc = getAccountByCode(bankAccountCode) ?? getAccountByCode('11201')!;

    final certificate = WithholdingTaxCertificate(
      id: certNo,
      certificateNumber: certNo,
      supplierName: supplierName,
      supplierVatNumber: supplierVatNumber,
      supplierAddress: supplierAddress,
      paymentType: paymentType,
      grossAmount: safeGross,
      withholdingRate: withholdingRate,
      withholdingAmount: withholdingAmount,
      netAmount: netAmount,
      paymentDate: paymentDate,
      issueDate: DateTime.now(),
      status: WithholdingStatus.issued,
      createdBy: createdBy,
      branch: branch,
    );

    final je = AccountingEngine.createWithholdingTaxEntry(
      certificate: certificate,
      expenseAccountId: 'ACC-680',
      expenseAccountCode: '680',
      expenseAccountName: 'مصروفات عمومية وإدارية أخرى',
      withholdingPayableAccountId: 'ACC-250',
      withholdingPayableAccountCode: '250',
      withholdingPayableAccountName: 'الضرائب والزكاة المستحقة',
      cashOrBankAccountId: bankAcc.id,
      cashOrBankAccountCode: bankAcc.code,
      cashOrBankAccountName: bankAcc.nameAr,
      createdBy: createdBy,
      branch: branch,
      costCenter: '',
      analyticDistribution: '',
    );
    addJournalEntry(je);
    _withholdingTaxCertificates.add(certificate);

    notifyListeners();
    return certificate;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 18. ZAKAT RETURN (إقرار الزكاة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<ZakatReturn> _zakatReturns = [];

  List<ZakatReturn> get zakatReturns => List.unmodifiable(_zakatReturns);

  ZakatReturn createZakatReturn({
    required int fiscalYear,
    required String preparedBy,
    String branch = 'الفرع الرئيسي',
  }) {
    if (_zakatReturns.any((z) => z.fiscalYear == fiscalYear)) {
      throw Exception('تم إعداد إقرار الزكاة للسنة المالية $fiscalYear مسبقاً');
    }
    final bs = dynamicBalanceSheet;
    final double totalAssets = SafeCast.toDouble(bs['totalAssets']);
    final double totalLiabilities = SafeCast.toDouble(bs['totalLiabilities']);
    final double netAssets = SafeCast.roundMoney(totalAssets - totalLiabilities);

    // Saudi Zakat equity/sources method: Total Equity + Long-term Liabilities - Net Fixed Assets
    final double totalEquity = SafeCast.toDouble(bs['totalEquity']);
    final double loansPayable = SafeCast.toDouble(bs['loansPayable']);
    final double netFixedAssets = SafeCast.toDouble(bs['netFixedAssets']);
    final double computedBase = (totalEquity + loansPayable - netFixedAssets).clamp(0.0, double.infinity);
    final double zakatBase = SafeCast.roundMoney(computedBase);
    final double zakatAmount = SafeCast.roundMoney(zakatBase * 0.025);

    final zakatReturn = ZakatReturn(
      id: 'ZAKAT-$fiscalYear',
      fiscalYear: fiscalYear,
      returnDate: DateTime(fiscalYear, 12, 31),
      totalAssets: SafeCast.roundMoney(totalAssets),
      totalLiabilities: SafeCast.roundMoney(totalLiabilities),
      netAssets: netAssets,
      zakatBase: zakatBase,
      zakatAmount: zakatAmount,
      status: ZakatStatus.draft,
      preparedBy: preparedBy,
      branch: branch,
    );

    _zakatReturns.add(zakatReturn);
    notifyListeners();
    return zakatReturn;
  }

  void submitZakatReturn(String zakatReturnId, String submittedBy) {
    final idx = _zakatReturns.indexWhere((z) => z.id == zakatReturnId);
    if (idx != -1) {
      _zakatReturns[idx].status = ZakatStatus.submitted;
      _zakatReturns[idx].submittedAt = DateTime.now();
      _zakatReturns[idx].submittedBy = submittedBy;
      _zakatReturns[idx].zatcaReference = 'ZAKAT-${DateTime.now().millisecondsSinceEpoch}';
      notifyListeners();
    }
  }

  Map<String, dynamic> _toJson() => {
    'accounts': _accounts.map((a) => a.toJson()).toList(),
    'journalEntries': _journalEntries.map((e) => e.toJson()).toList(),
    'vouchers': _vouchers
        .map((v) => {
              'id': v.id,
              'voucherNumber': v.voucherNumber,
              'type': v.type.name,
              'partyName': v.partyName,
              'partyType': v.partyType,
              'amount': v.amount,
              'paymentMethod': v.paymentMethod,
              'accountUsed': v.accountUsed,
              'accountId': v.accountId,
              'date': v.date.toIso8601String(),
              'statement': v.statement,
              'referenceInvoiceId': v.referenceInvoiceId,
              'journalEntryId': v.journalEntryId,
              'status': v.status.name,
              'branch': v.branch,
              'createdBy': v.createdBy,
            })
        .toList(),
    'periods': _periods
        .map((p) => {
              'id': p.id,
              'name': p.name,
              'startDate': p.startDate.toIso8601String(),
              'endDate': p.endDate.toIso8601String(),
              'status': p.status.name,
            })
        .toList(),
    'fixedAssets': _fixedAssets
        .map((fa) => {
              'id': fa.id,
              'assetNumber': fa.assetNumber,
              'name': fa.name,
              'category': fa.category,
              'purchaseDate': fa.purchaseDate.toIso8601String(),
              'cost': fa.cost,
              'usefulLifeYears': fa.usefulLifeYears,
              'salvageValue': fa.salvageValue,
              'assetAccountId': fa.assetAccountId,
              'accumDeprecAccountId': fa.accumDeprecAccountId,
              'deprecExpenseAccountId': fa.deprecExpenseAccountId,
              'branch': fa.branch,
              'costCenter': fa.costCenter,
              'accumulatedDepreciation': fa.accumulatedDepreciation,
              'isDisposed': fa.isDisposed,
              'depreciationMethod': fa.depreciationMethod.name,
              'decliningRate': fa.decliningRate,
              'status': fa.status.name,
            })
        .toList(),
    'costCenters': _costCenters
        .map((cc) => {
              'id': cc.id,
              'code': cc.code,
              'nameAr': cc.nameAr,
              'nameEn': cc.nameEn,
              'parentId': cc.parentId,
              'level': cc.level,
              'isGroup': cc.isGroup,
              'branch': cc.branch,
              'totalRevenue': cc.totalRevenue,
              'totalCogs': cc.totalCogs,
              'totalExpenses': cc.totalExpenses,
            })
        .toList(),
    'currencies': _currencies
        .map((c) => {
              'id': c.id,
              'code': c.code,
              'nameAr': c.nameAr,
              'nameEn': c.nameEn,
              'symbol': c.symbol,
              'decimalPlaces': c.decimalPlaces,
              'isBaseCurrency': c.isBaseCurrency,
              'isActive': c.isActive,
              'createdAt': c.createdAt.toIso8601String(),
            })
        .toList(),
    'exchangeRates': _exchangeRates
        .map((r) => {
              'id': r.id,
              'fromCurrencyCode': r.fromCurrencyCode,
              'toCurrencyCode': r.toCurrencyCode,
              'rate': r.rate,
              'date': r.date.toIso8601String(),
              'source': r.source,
              'createdBy': r.createdBy,
            })
        .toList(),
    'budgets': _budgets
        .map((b) => {
              'id': b.id,
              'code': b.code,
              'nameAr': b.nameAr,
              'nameEn': b.nameEn,
              'fiscalYear': b.fiscalYear,
              'startDate': b.startDate.toIso8601String(),
              'endDate': b.endDate.toIso8601String(),
              'status': b.status.name,
              'branch': b.branch,
              'costCenterId': b.costCenterId,
              'createdBy': b.createdBy,
              'approvedBy': b.approvedBy,
              'approvedAt': b.approvedAt?.toIso8601String(),
              'createdAt': b.createdAt.toIso8601String(),
              'totalAmount': b.totalAmount,
              'lines': b.lines
                  .map((l) => {
                        'id': l.id,
                        'budgetId': l.budgetId,
                        'accountId': l.accountId,
                        'accountCode': l.accountCode,
                        'accountName': l.accountName,
                        'costCenterId': l.costCenterId,
                        'analyticAccountId': l.analyticAccountId,
                        'period': l.period,
                        'budgetedAmount': l.budgetedAmount,
                        'actualAmount': l.actualAmount,
                        'committedAmount': l.committedAmount,
                        'controlAction': l.controlAction.name,
                        'alertThresholdPercent': l.alertThresholdPercent,
                        'notes': l.notes,
                      })
                  .toList(),
            })
        .toList(),
    'zakatReturns': _zakatReturns
        .map((z) => {
              'id': z.id,
              'fiscalYear': z.fiscalYear,
              'returnDate': z.returnDate?.toIso8601String(),
              'zakatBase': z.zakatBase,
              'zakatAmount': z.zakatAmount,
              'totalAssets': z.totalAssets,
              'totalLiabilities': z.totalLiabilities,
              'netAssets': z.netAssets,
              'status': z.status is ZakatStatus ? (z.status as ZakatStatus).name : z.status.toString(),
              'preparedBy': z.preparedBy,
              'createdBy': z.createdBy,
              'branch': z.branch,
              'submittedAt': z.submittedAt?.toIso8601String(),
              'submittedBy': z.submittedBy,
              'zatcaReference': z.zatcaReference,
            })
        .toList(),
    'fixedAssetsProgress': _fixedAssets
        .map((fa) => {
              'id': fa.id,
              'accumulatedDepreciation': fa.accumulatedDepreciation,
              'isDisposed': fa.isDisposed,
              'status': fa.status.name,
            })
        .toList(),
    'budgetLines': _budgetLines
        .map((l) => {
              'id': l.id,
              'budgetId': l.budgetId,
              'accountId': l.accountId,
              'accountCode': l.accountCode,
              'accountName': l.accountName,
              'costCenterId': l.costCenterId,
              'analyticAccountId': l.analyticAccountId,
              'period': l.period,
              'budgetedAmount': l.budgetedAmount,
              'actualAmount': l.actualAmount,
              'committedAmount': l.committedAmount,
              'controlAction': l.controlAction.name,
              'alertThresholdPercent': l.alertThresholdPercent,
              'notes': l.notes,
            })
        .toList(),
    'fatooraInvoices': _fatooraInvoices
        .map((fi) => {
              'id': fi.id,
              'invoiceNumber': fi.invoiceNumber,
              'invoiceType': fi.invoiceType,
              'issueDate': fi.issueDate.toIso8601String(),
              'customerName': fi.customerName,
              'customerVatNumber': fi.customerVatNumber,
              'customerAddress': fi.customerAddress,
              'subtotal': fi.subtotal,
              'totalDiscount': fi.totalDiscount,
              'totalVat': fi.totalVat,
              'totalAmount': fi.totalAmount,
              'qrCodeData': fi.qrCodeData,
              'status': fi.status.name,
              'createdBy': fi.createdBy,
              'branch': fi.branch,
            })
        .toList(),
    'autoPostedOperations': _autoPostedOperations,
  };

  /// مطابقة وتسوية جميع الحركات البنكية المعلّقة محلياً (لدعم إقفال الفترة المالية)
  int reconcileAllPendingBankLines() {
    int count = 0;
    for (final stmt in _bankStatements) {
      for (final line in stmt.lines) {
        if (line.status == ReconciliationStatus.unreconciled) {
          line.status = ReconciliationStatus.matched;
          line.matchedJournalEntryId ??= 'AUTO-REC';
          count++;
        }
      }
    }
    if (count > 0) {
      notifyListeners();
    }
    return count;
  }

  void saveWorkspace() => AppStorageService.instance.scheduleSave(_storageKey, _toJson);
  void reloadWorkspace() {
    _restore();
    _recomputeGroupAccountBalances();
    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;

    final rawAcc = saved['accounts'];
    if (rawAcc is List) {
      _accounts
        ..clear()
        ..addAll(rawAcc.whereType<Map>().map((m) => Account(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              parentId: m['parentId']?.toString(),
              accountType: AccountType.values.firstWhere(
                (t) => t.name == m['accountType'],
                orElse: () => AccountType.asset,
              ),
              level: SafeCast.toInt(m['level'], 1),
              nature: AccountNature.values.firstWhere(
                (n) => n.name == m['nature'],
                orElse: () => AccountNature.debit,
              ),
              isGroup: m['isGroup'] == true,
              isActive: m['isActive'] != false,
              branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
              costCenter: m['costCenter']?.toString(),
              balance: SafeCast.toDouble(m['balance']),
              currencyCode: m['currencyCode']?.toString(),
              balanceFC: SafeCast.toDouble(m['balanceFC']),
              allowAnalytic: m['allowAnalytic'] != false,
              createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? ''),
              updatedAt: DateTime.tryParse(m['updatedAt']?.toString() ?? ''),
            )));
    }

    final rawEntries = saved['journalEntries'];
    if (rawEntries is List) {
      _journalEntries
        ..clear()
        ..addAll(rawEntries.whereType<Map>().map((m) {
              final rawLines = m['lines'] as List? ?? const [];
              return JournalEntry(
                id: m['id']?.toString() ?? '',
                entryNumber: m['entryNumber']?.toString() ?? '',
                date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
                statement: m['statement']?.toString() ?? '',
                source: EntrySource.values.firstWhere(
                  (s) => s.name == m['source'],
                  orElse: () => EntrySource.manual,
                ),
                status: EntryStatus.values.firstWhere(
                  (s) => s.name == m['status'],
                  orElse: () => EntryStatus.draft,
                ),
                createdBy: m['createdBy']?.toString() ?? 'system',
                approvedBy: m['approvedBy']?.toString(),
                postedBy: m['postedBy']?.toString(),
                branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
                costCenter: m['costCenter']?.toString(),
                currencyCode: m['currencyCode']?.toString(),
                exchangeRate: m['exchangeRate'] != null ? SafeCast.toDouble(m['exchangeRate'], 1.0) : null,
                lines: rawLines.whereType<Map>().map((lm) => JournalEntryLine(
                      id: lm['id']?.toString(),
                      accountId: lm['accountId']?.toString() ?? '',
                      accountCode: lm['accountCode']?.toString() ?? '',
                      accountName: lm['accountName']?.toString() ?? '',
                      debit: SafeCast.toDouble(lm['debit']),
                      credit: SafeCast.toDouble(lm['credit']),
                      costCenterId: lm['costCenterId']?.toString(),
                      costCenterName: lm['costCenterName']?.toString(),
                      notes: lm['notes']?.toString(),
                      date: lm['date'] != null ? DateTime.tryParse(lm['date'].toString()) : null,
                      currencyCode: lm['currencyCode']?.toString(),
                      amountFC: lm['amountFC'] != null ? SafeCast.toDouble(lm['amountFC']) : null,
                      exchangeRate: lm['exchangeRate'] != null ? SafeCast.toDouble(lm['exchangeRate']) : null,
                      analyticDistribution: lm['analyticDistribution'] is Map
                          ? (lm['analyticDistribution'] as Map).map((k, v) => MapEntry(k.toString(), SafeCast.toDouble(v)))
                          : null,
                      deferralId: lm['deferralId']?.toString(),
                      intercompanyId: lm['intercompanyId']?.toString(),
                    )).toList(),
              );
            }));
    }

    final rawVouchers = saved['vouchers'];
    if (rawVouchers is List) {
      _vouchers
        ..clear()
        ..addAll(rawVouchers.whereType<Map>().map((m) => FinancialVoucher(
              id: m['id']?.toString() ?? '',
              voucherNumber: m['voucherNumber']?.toString() ?? '',
              type: VoucherType.values.firstWhere(
                (t) => t.name == m['type'],
                orElse: () => VoucherType.receipt,
              ),
              partyName: m['partyName']?.toString() ?? '',
              partyType: m['partyType']?.toString() ?? 'عميل',
              amount: SafeCast.toDouble(m['amount']),
              paymentMethod: m['paymentMethod']?.toString() ?? 'كاش',
              accountUsed: m['accountUsed']?.toString() ?? '',
              accountId: m['accountId']?.toString() ?? '',
              date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
              statement: m['statement']?.toString() ?? '',
              referenceInvoiceId: m['referenceInvoiceId']?.toString(),
              journalEntryId: m['journalEntryId']?.toString(),
              status: EntryStatus.values.firstWhere(
                (s) => s.name == m['status'],
                orElse: () => EntryStatus.posted,
              ),
              branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
              createdBy: m['createdBy']?.toString() ?? 'system',
            )));
    }

    final rawPeriods = saved['periods'];
    if (rawPeriods is List) {
      _periods
        ..clear()
        ..addAll(rawPeriods.whereType<Map>().map((m) => FinancialPeriodModel(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              startDate: DateTime.tryParse(m['startDate']?.toString() ?? '') ?? DateTime.now(),
              endDate: DateTime.tryParse(m['endDate']?.toString() ?? '') ?? DateTime.now(),
              status: PeriodStatus.values.firstWhere(
                (s) => s.name == m['status'],
                orElse: () => PeriodStatus.open,
              ),
            )));
    }

    final rawFullFa = saved['fixedAssets'];
    if (rawFullFa is List) {
      _fixedAssets
        ..clear()
        ..addAll(rawFullFa.whereType<Map>().map((m) => FixedAssetModel(
              id: m['id']?.toString() ?? '',
              assetNumber: m['assetNumber']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              category: m['category']?.toString() ?? '',
              purchaseDate: DateTime.tryParse(m['purchaseDate']?.toString() ?? '') ?? DateTime.now(),
              cost: SafeCast.toDouble(m['cost']),
              usefulLifeYears: SafeCast.toInt(m['usefulLifeYears'], 5),
              salvageValue: SafeCast.toDouble(m['salvageValue']),
              assetAccountId: m['assetAccountId']?.toString() ?? 'ACC-121',
              accumDeprecAccountId: m['accumDeprecAccountId']?.toString() ?? 'ACC-125',
              deprecExpenseAccountId: m['deprecExpenseAccountId']?.toString() ?? 'ACC-670',
              branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
              costCenter: m['costCenter']?.toString() ?? 'CC-01',
              accumulatedDepreciation: SafeCast.toDouble(m['accumulatedDepreciation']),
              isDisposed: m['isDisposed'] == true,
              depreciationMethod: DepreciationMethod.values.firstWhere(
                (dm) => dm.name == m['depreciationMethod'],
                orElse: () => DepreciationMethod.straightLine,
              ),
              decliningRate: m['decliningRate'] != null ? SafeCast.toDouble(m['decliningRate']) : null,
              status: AssetStatus.values.firstWhere(
                (s) => s.name == m['status'],
                orElse: () => AssetStatus.active,
              ),
            )));
    } else {
      final rawFaProgress = saved['fixedAssetsProgress'];
      if (rawFaProgress is List) {
        for (final item in rawFaProgress.whereType<Map>()) {
          final fIdx = _fixedAssets.indexWhere((a) => a.id == item['id']);
          if (fIdx != -1) {
            _fixedAssets[fIdx].accumulatedDepreciation = SafeCast.toDouble(item['accumulatedDepreciation']);
            _fixedAssets[fIdx].isDisposed = item['isDisposed'] == true;
            _fixedAssets[fIdx].status = AssetStatus.values.firstWhere(
              (s) => s.name == item['status'],
              orElse: () => AssetStatus.active,
            );
          }
        }
      }
    }

    final rawCC = saved['costCenters'];
    if (rawCC is List) {
      _costCenters
        ..clear()
        ..addAll(rawCC.whereType<Map>().map((m) => CostCenterModel(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              parentId: m['parentId']?.toString(),
              level: SafeCast.toInt(m['level'], 1),
              isGroup: m['isGroup'] == true,
              branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
              totalRevenue: SafeCast.toDouble(m['totalRevenue']),
              totalCogs: SafeCast.toDouble(m['totalCogs']),
              totalExpenses: SafeCast.toDouble(m['totalExpenses']),
            )));
    }

    final rawCurr = saved['currencies'];
    if (rawCurr is List) {
      _currencies
        ..clear()
        ..addAll(rawCurr.whereType<Map>().map((m) => Currency(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? 'SAR',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              symbol: m['symbol']?.toString() ?? 'ر.س',
              decimalPlaces: SafeCast.toInt(m['decimalPlaces'], 2),
              isBaseCurrency: m['isBaseCurrency'] == true,
              isActive: m['isActive'] != false,
              createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? ''),
            )));
    }

    final rawRates = saved['exchangeRates'];
    if (rawRates is List) {
      _exchangeRates
        ..clear()
        ..addAll(rawRates.whereType<Map>().map((m) => ExchangeRate(
              id: m['id']?.toString() ?? '',
              fromCurrencyCode: m['fromCurrencyCode']?.toString() ?? 'USD',
              toCurrencyCode: m['toCurrencyCode']?.toString() ?? 'SAR',
              rate: SafeCast.toDouble(m['rate'], 1.0),
              date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
              source: m['source']?.toString() ?? 'Manual',
              createdBy: m['createdBy']?.toString() ?? 'system',
            )));
    }

    final rawBudgets = saved['budgets'];
    if (rawBudgets is List) {
      _budgets
        ..clear()
        ..addAll(rawBudgets.whereType<Map>().map((m) {
              final rawLines = m['lines'] as List? ?? const [];
              return Budget(
                id: m['id']?.toString() ?? '',
                code: m['code']?.toString() ?? '',
                nameAr: m['nameAr']?.toString() ?? '',
                nameEn: m['nameEn']?.toString() ?? '',
                fiscalYear: SafeCast.toInt(m['fiscalYear'], DateTime.now().year),
                startDate: DateTime.tryParse(m['startDate']?.toString() ?? '') ?? DateTime.now(),
                endDate: DateTime.tryParse(m['endDate']?.toString() ?? '') ?? DateTime.now(),
                status: BudgetStatus.values.firstWhere(
                  (s) => s.name == m['status'],
                  orElse: () => BudgetStatus.draft,
                ),
                branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
                costCenterId: m['costCenterId']?.toString(),
                createdBy: m['createdBy']?.toString() ?? 'system',
                approvedBy: m['approvedBy']?.toString(),
                approvedAt: m['approvedAt'] != null ? DateTime.tryParse(m['approvedAt'].toString()) : null,
                createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? ''),
                totalAmount: m['totalAmount'] != null ? SafeCast.toDouble(m['totalAmount']) : null,
                lines: rawLines.whereType<Map>().map((lm) => BudgetLine(
                      id: lm['id']?.toString() ?? '',
                      budgetId: lm['budgetId']?.toString() ?? '',
                      accountId: lm['accountId']?.toString() ?? '',
                      accountCode: lm['accountCode']?.toString() ?? '',
                      accountName: lm['accountName']?.toString() ?? '',
                      costCenterId: lm['costCenterId']?.toString(),
                      analyticAccountId: lm['analyticAccountId']?.toString(),
                      period: lm['period']?.toString(),
                      budgetedAmount: SafeCast.toDouble(lm['budgetedAmount']),
                      actualAmount: SafeCast.toDouble(lm['actualAmount']),
                      committedAmount: SafeCast.toDouble(lm['committedAmount']),
                      controlAction: BudgetControlAction.values.firstWhere(
                        (a) => a.name == lm['controlAction'],
                        orElse: () => BudgetControlAction.warn,
                      ),
                      alertThresholdPercent: lm['alertThresholdPercent'] != null ? SafeCast.toDouble(lm['alertThresholdPercent']) : null,
                      notes: lm['notes']?.toString(),
                    )).toList(),
              );
            }));
    }

    final rawZakat = saved['zakatReturns'];
    if (rawZakat is List) {
      _zakatReturns
        ..clear()
        ..addAll(rawZakat.whereType<Map>().map((m) {
              final z = ZakatReturn(
                id: m['id']?.toString() ?? '',
                fiscalYear: SafeCast.toInt(m['fiscalYear'], DateTime.now().year),
                returnDate: DateTime.tryParse(m['returnDate']?.toString() ?? '') ?? DateTime.now(),
                zakatBase: SafeCast.toDouble(m['zakatBase']),
                zakatAmount: SafeCast.toDouble(m['zakatAmount']),
                totalAssets: m['totalAssets'] != null ? SafeCast.toDouble(m['totalAssets']) : null,
                totalLiabilities: m['totalLiabilities'] != null ? SafeCast.toDouble(m['totalLiabilities']) : null,
                netAssets: m['netAssets'] != null ? SafeCast.toDouble(m['netAssets']) : null,
                status: ZakatStatus.values.firstWhere(
                  (s) => s.name == m['status'],
                  orElse: () => ZakatStatus.draft,
                ),
                preparedBy: m['preparedBy']?.toString(),
                createdBy: m['createdBy']?.toString() ?? 'system',
                branch: m['branch']?.toString() ?? 'الفرع الرئيسي',
              );
              z.submittedAt = m['submittedAt'] != null ? DateTime.tryParse(m['submittedAt'].toString()) : null;
              z.submittedBy = m['submittedBy']?.toString();
              z.zatcaReference = m['zatcaReference']?.toString();
              return z;
            }));
    }

    final rawBudgetLines = saved['budgetLines'];
    if (rawBudgetLines is List) {
      _budgetLines
        ..clear()
        ..addAll(rawBudgetLines.whereType<Map>().map((lm) => BudgetLine(
              id: lm['id']?.toString() ?? '',
              budgetId: lm['budgetId']?.toString() ?? '',
              accountId: lm['accountId']?.toString() ?? '',
              accountCode: lm['accountCode']?.toString() ?? '',
              accountName: lm['accountName']?.toString() ?? '',
              costCenterId: lm['costCenterId']?.toString(),
              analyticAccountId: lm['analyticAccountId']?.toString(),
              period: lm['period']?.toString(),
              budgetedAmount: SafeCast.toDouble(lm['budgetedAmount']),
              actualAmount: SafeCast.toDouble(lm['actualAmount']),
              committedAmount: SafeCast.toDouble(lm['committedAmount']),
              controlAction: BudgetControlAction.values.firstWhere(
                (a) => a.name == lm['controlAction'],
                orElse: () => BudgetControlAction.warn,
              ),
              alertThresholdPercent: lm['alertThresholdPercent'] != null ? SafeCast.toDouble(lm['alertThresholdPercent']) : null,
              notes: lm['notes']?.toString(),
            )));
    }

    final rawFatoora = saved['fatooraInvoices'];
    if (rawFatoora is List) {
      _fatooraInvoices
        ..clear()
        ..addAll(rawFatoora.whereType<Map>().map((fm) => FatooraInvoice(
              id: fm['id']?.toString() ?? '',
              invoiceNumber: fm['invoiceNumber']?.toString() ?? '',
              invoiceType: fm['invoiceType']?.toString() ?? 'فاتورة ضريبية',
              issueDate: DateTime.tryParse(fm['issueDate']?.toString() ?? '') ?? DateTime.now(),
              customerName: fm['customerName']?.toString() ?? '',
              customerVatNumber: fm['customerVatNumber']?.toString() ?? '',
              customerAddress: fm['customerAddress']?.toString() ?? '',
              lines: const [],
              subtotal: SafeCast.toDouble(fm['subtotal']),
              totalDiscount: fm['totalDiscount'] != null ? SafeCast.toDouble(fm['totalDiscount']) : 0.0,
              totalVat: SafeCast.toDouble(fm['totalVat']),
              totalAmount: SafeCast.toDouble(fm['totalAmount']),
              qrCodeData: fm['qrCodeData']?.toString() ?? '',
              status: FatooraStatus.values.firstWhere(
                (s) => s.name == fm['status'],
                orElse: () => FatooraStatus.draft,
              ),
              createdBy: fm['createdBy']?.toString() ?? 'system',
              branch: fm['branch']?.toString() ?? 'الفرع الرئيسي',
            )));
    }

    final rawOps = saved['autoPostedOperations'];
    if (rawOps is List) {
      _autoPostedOperations
        ..clear()
        ..addAll(rawOps.whereType<Map>().map((m) => Map<String, dynamic>.from(m)));
    }
  }
}
