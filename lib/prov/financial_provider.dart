import 'package:flutter/material.dart';
import '../core/clinic_identity.dart';
import '../services/app_storage_service.dart';

class FinancialProvider with ChangeNotifier {
  static const String _storageKey = 'financial';

  FinancialProvider() {
    _restore();
  }

  @override
  void notifyListeners() {
    AppStorageService.instance.scheduleSave(_storageKey, _toJson);
    super.notifyListeners();
  }
  // ──────────────────────────────────────────────────────────────────────────
  // 1. TREASURY & BANKS STATE (الخزائن والحسابات البنكية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _treasuries = [
    {
      'id': 'TR-01',
      'name': 'خزينة الفرع الرئيسي',
      'type': 'خزينة',
      'currentBalance': 48500.0,
      'totalReceipts': 65000.0,
      'totalPayments': 16500.0,
      'branch': 'الفرع الرئيسي - حفر الباطن',
    },
    {
      'id': 'TR-02',
      'name': 'خزينة الفرع الثاني',
      'type': 'خزينة',
      'currentBalance': 22300.0,
      'totalReceipts': 30000.0,
      'totalPayments': 7700.0,
      'branch': 'فرع حي الصناعية',
    },
    {
      'id': 'TR-03',
      'name': 'خزينة الصيدلية',
      'type': 'خزينة',
      'currentBalance': 15800.0,
      'totalReceipts': 24000.0,
      'totalPayments': 8200.0,
      'branch': 'قسم الصيدلية المركزية',
    },
  ];

  final List<Map<String, dynamic>> _bankAccounts = [
    {
      'id': 'BK-01',
      'name': 'البنك الأهلي السعودي (SNB)',
      'type': 'بنك',
      'accountNo': 'SA88 1000 0001 2345 6789 0001',
      'currentBalance': 185000.0,
      'totalReceipts': 250000.0,
      'totalPayments': 65000.0,
    },
    {
      'id': 'BK-02',
      'name': 'مصرف الراجحي',
      'type': 'بنك',
      'accountNo': 'SA44 8000 0002 9876 5432 0002',
      'currentBalance': 320000.0,
      'totalReceipts': 410000.0,
      'totalPayments': 90000.0,
    },
    {
      'id': 'BK-03',
      'name': 'حساب الشركة الرئيسي (بنك الرياض)',
      'type': 'بنك',
      'accountNo': 'SA12 2000 0003 1122 3344 0003',
      'currentBalance': 95000.0,
      'totalReceipts': 140000.0,
      'totalPayments': 45000.0,
    },
  ];

  List<Map<String, dynamic>> get treasuries => List.unmodifiable(_treasuries);
  List<Map<String, dynamic>> get bankAccounts => List.unmodifiable(_bankAccounts);

  double get totalTreasuryBalance {
    return _treasuries.fold(0.0, (sum, t) => sum + (t['currentBalance'] as num).toDouble());
  }

  double get totalBankBalance {
    return _bankAccounts.fold(0.0, (sum, b) => sum + (b['currentBalance'] as num).toDouble());
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 2. EXPENSES STATE (إدارة المصروفات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _expenses = [
    {
      'id': 'EXP-2026-001',
      'date': '2026-08-20',
      'statement': 'فاتورة كهرباء ومياه الفرع الرئيسي',
      'category': 'كهرباء ومياه',
      'branch': 'الفرع الرئيسي',
      'amount': 2500.0,
      'paymentMethod': 'تحويل بنكي',
      'accountUsed': 'البنك الأهلي السعودي (SNB)',
      'supplier': 'شركة الكهرباء الوطنية',
      'notes': 'سداد شهر أغسطس 2026',
      'hasAttachment': true,
    },
    {
      'id': 'EXP-2026-002',
      'date': '2026-08-21',
      'statement': 'راتب ومستحقات طبيب بيطري إضافي',
      'category': 'رواتب',
      'branch': 'الفرع الرئيسي',
      'amount': 8000.0,
      'paymentMethod': 'خزينة',
      'accountUsed': 'خزينة الفرع الرئيسي',
      'supplier': 'د. خالد العمري',
      'notes': 'راتب شهر يوليو المستحق',
      'hasAttachment': false,
    },
    {
      'id': 'EXP-2026-003',
      'date': '2026-08-22',
      'statement': 'صيانة ومعايرة جهاز CBC المخبري',
      'category': 'صيانة',
      'branch': 'المعمل المركزي',
      'amount': 1200.0,
      'paymentMethod': 'تحويل بنكي',
      'accountUsed': 'مصرف الراجحي',
      'supplier': 'شركة التقنية الطبية البيطرية',
      'notes': 'صيانة دورية وتغيير قطع غيار',
      'hasAttachment': true,
    },
    {
      'id': 'EXP-2026-004',
      'date': '2026-08-25',
      'statement': 'إيجار مقر الفرع الثاني (مقدم)',
      'category': 'إيجارات',
      'branch': 'فرع حي الصناعية',
      'amount': 15000.0,
      'paymentMethod': 'تحويل بنكي',
      'accountUsed': 'حساب الشركة الرئيسي (بنك الرياض)',
      'supplier': 'مؤسسة العقارات الذهبية',
      'notes': 'دفعة الإيجار نصف السنوية',
      'hasAttachment': true,
    },
    {
      'id': 'EXP-2026-005',
      'date': '2026-08-26',
      'statement': 'حملة تسويق إلكتروني وتواصل اجتماعي',
      'category': 'تسويق',
      'branch': 'الفرع الرئيسي',
      'amount': 3500.0,
      'paymentMethod': 'تحويل بنكي',
      'accountUsed': 'البنك الأهلي السعودي (SNB)',
      'supplier': 'وكالة الإبداع الرقمي',
      'notes': 'حملة التوعية برعاية الإبل والمواشي',
      'hasAttachment': false,
    },
  ];

  List<Map<String, dynamic>> get expenses => List.unmodifiable(_expenses);

  double get totalExpenses {
    return _expenses.fold(0.0, (sum, e) => sum + (e['amount'] as num).toDouble());
  }

  /// مطابقة اسم الخزينة أو البنك بشكل مرن وإرجاع تعديل الرصيد مع منع السحب على المكشوف
  void _adjustTreasuryOrBankBalance(String accountName, double delta, {bool trackReceipt = false, bool trackPayment = false}) {
    final norm = accountName.trim();
    int trIdx = _treasuries.indexWhere((t) => t['name'] == norm);
    int bkIdx = _bankAccounts.indexWhere((b) => b['name'] == norm);
    if (trIdx == -1 && bkIdx == -1) {
      if (norm.contains('الصيدلية')) {
        trIdx = _treasuries.indexWhere((t) => (t['name'] as String).contains('الصيدلية'));
      } else if (norm.contains('الفرع الثاني')) {
        trIdx = _treasuries.indexWhere((t) => (t['name'] as String).contains('الفرع الثاني'));
      } else if (norm.contains('خزينة') || norm == 'كاش' || norm == 'نقدي' || norm == 'نقدية') {
        if (_treasuries.isNotEmpty) trIdx = 0;
      }
    }
    if (trIdx != -1 && trIdx < _treasuries.length) {
      final current = SafeCast.toDouble(_treasuries[trIdx]['currentBalance']);
      final nextBal = SafeCast.roundMoney(current + delta);
      if (delta < 0 && nextBal < -0.001) {
        throw Exception('الرصيد المتاح في ${_treasuries[trIdx]['name']} (${current.toStringAsFixed(2)} ر.س) غير كافٍ للعملية');
      }
      _treasuries[trIdx]['currentBalance'] = nextBal < 0 ? 0.0 : nextBal;
      if (trackReceipt) {
        _treasuries[trIdx]['totalReceipts'] = SafeCast.roundMoney(SafeCast.toDouble(_treasuries[trIdx]['totalReceipts']) + delta.abs());
      }
      if (trackPayment) {
        _treasuries[trIdx]['totalPayments'] = SafeCast.roundMoney(SafeCast.toDouble(_treasuries[trIdx]['totalPayments']) + delta.abs());
      }
      return;
    }

    if (bkIdx == -1) {
      if (norm.contains('الراجحي')) {
        bkIdx = _bankAccounts.indexWhere((b) => (b['name'] as String).contains('الراجحي'));
      } else if (norm.contains('الرياض')) {
        bkIdx = _bankAccounts.indexWhere((b) => (b['name'] as String).contains('الرياض'));
      } else if (norm.contains('الأهلي') || norm.contains('SNB') || norm.contains('بنك') || norm.contains('شبكة') || norm.contains('مدى') || norm.contains('تحويل')) {
        if (_bankAccounts.isNotEmpty) bkIdx = 0;
      }
    }
    if (bkIdx != -1 && bkIdx < _bankAccounts.length) {
      final current = SafeCast.toDouble(_bankAccounts[bkIdx]['currentBalance']);
      final nextBal = SafeCast.roundMoney(current + delta);
      if (delta < 0 && nextBal < -0.001) {
        throw Exception('الرصيد المتاح في ${_bankAccounts[bkIdx]['name']} (${current.toStringAsFixed(2)} ر.س) غير كافٍ للعملية');
      }
      _bankAccounts[bkIdx]['currentBalance'] = nextBal < 0 ? 0.0 : nextBal;
      if (trackReceipt) {
        _bankAccounts[bkIdx]['totalReceipts'] = SafeCast.roundMoney(SafeCast.toDouble(_bankAccounts[bkIdx]['totalReceipts']) + delta.abs());
      }
      if (trackPayment) {
        _bankAccounts[bkIdx]['totalPayments'] = SafeCast.roundMoney(SafeCast.toDouble(_bankAccounts[bkIdx]['totalPayments']) + delta.abs());
      }
      return;
    }
    throw Exception('تعذر تحديد الخزينة أو الحساب البنكي: $accountName');
  }

  void addTreasury({
    required String name,
    required String branch,
    double openingBalance = 0.0,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('اسم الخزينة مطلوب');
    if (_treasuries.any((t) => t['name'] == cleanName) || _bankAccounts.any((b) => b['name'] == cleanName)) {
      throw Exception('يوجد حساب مالي بنفس الاسم مسبقاً');
    }
    _treasuries.add({
      'id': UniqueIdGenerator.next('TR'),
      'name': cleanName,
      'type': 'خزينة',
      'currentBalance': SafeCast.roundMoney(openingBalance),
      'totalReceipts': SafeCast.roundMoney(openingBalance),
      'totalPayments': 0.0,
      'branch': branch.trim().isEmpty ? ClinicIdentity.mainBranchName : branch.trim(),
    });
    notifyListeners();
  }

  void addBankAccount({
    required String name,
    required String bankName,
    required String iban,
    double openingBalance = 0.0,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('اسم الحساب البنكي مطلوب');
    if (_treasuries.any((t) => t['name'] == cleanName) || _bankAccounts.any((b) => b['name'] == cleanName)) {
      throw Exception('يوجد حساب مالي بنفس الاسم مسبقاً');
    }
    _bankAccounts.add({
      'id': UniqueIdGenerator.next('BK'),
      'name': cleanName,
      'type': bankName.trim().isEmpty ? 'حساب جاري تجاري' : bankName.trim(),
      'bank': bankName.trim().isEmpty ? cleanName : bankName.trim(),
      'accountNo': iban.trim(),
      'iban': iban.trim(),
      'currentBalance': SafeCast.roundMoney(openingBalance),
      'totalReceipts': SafeCast.roundMoney(openingBalance),
      'totalPayments': 0.0,
    });
    notifyListeners();
  }

  void addExpense({
    required String statement,
    required String category,
    required double amount,
    required String date,
    required String branch,
    required String paymentMethod,
    required String accountUsed,
    String supplier = '',
    String notes = '',
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ المصروف يجب أن يكون أكبر من الصفر');
    }
    _adjustTreasuryOrBankBalance(accountUsed, -safeAmt, trackPayment: true);

    final newId = UniqueIdGenerator.next('EXP');
    _expenses.insert(0, {
      'id': newId,
      'date': date,
      'statement': statement,
      'category': category,
      'branch': branch,
      'amount': safeAmt,
      'paymentMethod': paymentMethod,
      'accountUsed': accountUsed,
      'supplier': supplier,
      'notes': notes,
      'hasAttachment': false,
    });

    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 3. VOUCHERS & TRANSFERS STATE (سندات القبض/الصرف والتحويلات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _vouchersHistory = [
    {
      'id': 'VOU-101',
      'type': 'سند قبض',
      'account': 'خزينة الفرع الرئيسي',
      'amount': 5000.0,
      'date': '2026-08-26',
      'party': 'العميل عبدالله الشمري',
      'notes': 'دفعة مقدمة لعقد رعاية إبل',
    },
    {
      'id': 'VOU-102',
      'type': 'سند صرف',
      'account': 'البنك الأهلي السعودي (SNB)',
      'amount': 2500.0,
      'date': '2026-08-25',
      'party': 'شركة الكهرباء الوطنية',
      'notes': 'سداد فاتورة الكهرباء',
    },
    {
      'id': 'TRF-501',
      'type': 'تحويل من خزينة إلى بنك',
      'account': 'خزينة الفرع الرئيسي ⬅️ البنك الأهلي',
      'amount': 15000.0,
      'date': '2026-08-24',
      'party': 'تحويل إيداع نقدية للأهلي',
      'notes': 'إيداع الفائض اليومي بالبنك',
    },
  ];

  List<Map<String, dynamic>> get vouchersHistory => List.unmodifiable(_vouchersHistory);

  void addReceiptVoucher({
    required String account,
    required double amount,
    required String party,
    required String notes,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ سند القبض يجب أن يكون أكبر من الصفر');
    }
    _adjustTreasuryOrBankBalance(account, safeAmt, trackReceipt: true);

    final newId = UniqueIdGenerator.next('VOU');
    final nowStr = SafeCast.formatDate(DateTime.now());

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': 'سند قبض',
      'account': account,
      'amount': safeAmt,
      'date': nowStr,
      'party': party,
      'notes': notes,
    });

    notifyListeners();
  }

  void addPaymentVoucher({
    required String account,
    required double amount,
    required String party,
    required String notes,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ سند الصرف يجب أن يكون أكبر من الصفر');
    }
    _adjustTreasuryOrBankBalance(account, -safeAmt, trackPayment: true);

    final newId = UniqueIdGenerator.next('VOU');
    final nowStr = SafeCast.formatDate(DateTime.now());

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': 'سند صرف',
      'account': account,
      'amount': safeAmt,
      'date': nowStr,
      'party': party,
      'notes': notes,
    });

    notifyListeners();
  }

  void executeFinancialTransfer({
    required String fromAccount,
    required String toAccount,
    required double amount,
    required String transferType,
    required String notes,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ التحويل المالي يجب أن يكون أكبر من الصفر');
    }
    if (fromAccount.trim() == toAccount.trim()) {
      throw Exception('لا يمكن التحويل من الحساب إلى نفس الحساب');
    }
    _adjustTreasuryOrBankBalance(fromAccount, -safeAmt, trackPayment: true);
    try {
      _adjustTreasuryOrBankBalance(toAccount, safeAmt, trackReceipt: true);
    } catch (e) {
      // Roll back source debit if target lookup fails
      _adjustTreasuryOrBankBalance(fromAccount, safeAmt);
      rethrow;
    }

    final newId = UniqueIdGenerator.next('TRF');
    final nowStr = SafeCast.formatDate(DateTime.now());

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': transferType,
      'account': '$fromAccount ⬅️ $toAccount',
      'amount': safeAmt,
      'date': nowStr,
      'party': 'تحويل داخلي بين الحسابات',
      'notes': notes,
    });

    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 4. SUPPLIERS ACCOUNT STATEMENTS (كشوف حسابات الموردين)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _supplierTransactions = [
    {
      'supplierName': 'محمد خالد أبو السعود',
      'company': 'المتحدة للأدوية البيطرية',
      'transactions': [
        {'id': 'PUR-901', 'type': 'فاتورة شراء', 'date': '2026-08-01', 'amount': 15000.0, 'credit': 15000.0, 'debit': 0.0, 'balance': 15000.0},
        {'id': 'PAY-401', 'type': 'دفعة سداد', 'date': '2026-08-10', 'amount': 8000.0, 'credit': 0.0, 'debit': 8000.0, 'balance': 7000.0},
        {'id': 'RET-101', 'type': 'مرتجع مشتريات', 'date': '2026-08-15', 'amount': 1000.0, 'credit': 0.0, 'debit': 1000.0, 'balance': 6000.0},
      ],
    },
    {
      'supplierName': 'أحمد علي الحربي',
      'company': 'ألفا للخدمات البيطرية',
      'transactions': [
        {'id': 'PUR-902', 'type': 'فاتورة شراء', 'date': '2026-08-05', 'amount': 24000.0, 'credit': 24000.0, 'debit': 0.0, 'balance': 24000.0},
        {'id': 'PAY-402', 'type': 'دفعة سداد', 'date': '2026-08-18', 'amount': 14000.0, 'credit': 0.0, 'debit': 14000.0, 'balance': 10000.0},
      ],
    },
    {
      'supplierName': 'سعيد عبد الله الغامدي',
      'company': 'مؤسسة الغامدي الطبية',
      'transactions': [
        {'id': 'PUR-903', 'type': 'فاتورة شراء', 'date': '2026-08-12', 'amount': 18000.0, 'credit': 18000.0, 'debit': 0.0, 'balance': 18000.0},
        {'id': 'PAY-403', 'type': 'دفعة سداد', 'date': '2026-08-20', 'amount': 18000.0, 'credit': 0.0, 'debit': 18000.0, 'balance': 0.0},
      ],
    },
  ];

  List<Map<String, dynamic>> get supplierTransactions => List.unmodifiable(_supplierTransactions);

  double get totalSupplierPayables {
    double total = 0.0;
    for (var s in _supplierTransactions) {
      final txs = s['transactions'] as List;
      if (txs.isNotEmpty) {
        total += (txs.last['balance'] as num).toDouble();
      }
    }
    return total;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 5. PAYROLL & AUTOMATIC JOURNAL ENTRIES (الرواتب والحسابات والقيود)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _payrollItems = [
    {
      'empId': 'EMP-01',
      'name': 'د. محمد بن عبدالعزيز الشمري',
      'role': 'طبيب بيطري استشاري',
      'basicSalary': 12000.0,
      'allowances': 2000.0,
      'deductions': 0.0,
      'commission': 1500.0,
      'advances': 500.0,
      'netSalary': 15000.0,
      'paidAmount': 0.0,
      'remaining': 15000.0,
      'status': 'بانتظار الاعتماد',
    },
    {
      'empId': 'EMP-02',
      'name': 'د. سارة بنت أحمد المطيري',
      'role': 'أخصائي تحاليل مخبرية',
      'basicSalary': 9500.0,
      'allowances': 1500.0,
      'deductions': 200.0,
      'commission': 800.0,
      'advances': 0.0,
      'netSalary': 11600.0,
      'paidAmount': 0.0,
      'remaining': 11600.0,
      'status': 'بانتظار الاعتماد',
    },
    {
      'empId': 'EMP-03',
      'name': 'أحمد موظف الاستقبال',
      'role': 'مسؤول استقبال وخزينة',
      'basicSalary': 4500.0,
      'allowances': 800.0,
      'deductions': 0.0,
      'commission': 300.0,
      'advances': 0.0,
      'netSalary': 5600.0,
      'paidAmount': 5600.0,
      'remaining': 0.0,
      'status': 'تم الاعتماد وإنشاء القيد',
    },
  ];

  List<Map<String, dynamic>> get payrollItems => List.unmodifiable(_payrollItems);

  void approveAndPaySalary(String empId, String accountUsed) {
    final idx = _payrollItems.indexWhere((p) => p['empId'] == empId);
    if (idx == -1) {
      throw Exception('لم يتم العثور على سجل راتب الموظف ($empId)');
    }
    final status = _payrollItems[idx]['status']?.toString() ?? '';
    final remaining = SafeCast.toDouble(_payrollItems[idx]['remaining']);
    if (status.contains('تم الاعتماد') || remaining <= 0) {
      throw Exception('تم صرف راتب ${_payrollItems[idx]['name']} مسبقاً');
    }
    final net = SafeCast.roundMoney(SafeCast.toDouble(_payrollItems[idx]['netSalary']));
    if (net <= 0) {
      throw Exception('صافي الراتب غير صالح للصرف');
    }

    // Deduct & record expense FIRST so insufficient balance aborts cleanly
    addExpense(
      statement: 'صرف راتب ${_payrollItems[idx]['name']}',
      category: 'رواتب',
      amount: net,
      date: SafeCast.formatDate(DateTime.now()),
      branch: ClinicIdentity.mainBranchName,
      paymentMethod: accountUsed.contains('خزينة') ? 'خزينة' : 'تحويل بنكي',
      accountUsed: accountUsed,
      notes: 'قيد محاسبي تلقائي ناتج عن اعتماد مسير الرواتب الشهرية',
    );

    _payrollItems[idx]['paidAmount'] = net;
    _payrollItems[idx]['remaining'] = 0.0;
    _payrollItems[idx]['status'] = 'تم الاعتماد وإنشاء القيد';

    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 5B. SHARED HR PAYROLL & ADJUSTMENTS LEDGER (ربط الحضور والإجازات بالرواتب)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _hrPayrollItems = [
    {
      'empId': 'EMP-101',
      'empName': 'د. أحمد محمود السالم',
      'role': 'طبيب بيطري أول',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 14500.0,
      'allowances': 3000.0,
      'overtime': 750.0,
      'bonus': 500.0,
      'deductions': 1305.0,
      'netSalary': 17445.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
      'notes': 'بونص تميز تغطية عيادة + ساعات إضافية',
    },
    {
      'empId': 'EMP-102',
      'empName': 'د. سارة فهد القحطاني',
      'role': 'أخصائية مختبرات بيطرية',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 12000.0,
      'allowances': 2500.0,
      'overtime': 0.0,
      'bonus': 0.0,
      'deductions': 1230.0,
      'netSalary': 13270.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
      'notes': 'خصم تأخير 45 دقيقة',
    },
    {
      'empId': 'EMP-103',
      'empName': 'م. خالد عبدالله الدوسري',
      'role': 'مدير الفرع',
      'branch': 'فرع جدة',
      'basicSalary': 16500.0,
      'allowances': 4000.0,
      'overtime': 1200.0,
      'bonus': 1000.0,
      'deductions': 1485.0,
      'netSalary': 21215.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
      'notes': 'مكافأة الإدارة وإنجاز أهداف الفروع',
    },
    {
      'empId': 'EMP-104',
      'empName': 'عمر عبد الرحمن الشمري',
      'role': 'موظف استقبال وتنسيق',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 6500.0,
      'allowances': 1200.0,
      'overtime': 0.0,
      'bonus': 200.0,
      'deductions': 585.0,
      'netSalary': 7315.0,
      'status': 'قيد المعالجة',
      'paymentDate': '--',
      'notes': 'مكافأة انضباط المواعيد',
    },
    {
      'empId': 'EMP-105',
      'empName': 'د. ياسر طارق الغامدي',
      'role': 'جراح بيطري متخصص',
      'branch': 'فرع الدمام',
      'basicSalary': 15800.0,
      'allowances': 3500.0,
      'overtime': 950.0,
      'bonus': 0.0,
      'deductions': 2150.0,
      'netSalary': 18100.0,
      'status': 'بانتظار الاعتماد',
      'paymentDate': '--',
      'notes': 'خصم إجازة غير مدفوعة الأجر (10 أيام)',
    },
    {
      'empId': 'EMP-106',
      'empName': 'ريم محمد المطيري',
      'role': 'محاسبة صيدلية ومستودع',
      'branch': 'فرع جدة',
      'basicSalary': 8500.0,
      'allowances': 1800.0,
      'overtime': 300.0,
      'bonus': 0.0,
      'deductions': 1165.0,
      'netSalary': 9435.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
      'notes': 'خصم يوم غياب بدون عذر',
    },
  ];

  final List<Map<String, dynamic>> _hrAdjustmentsLedger = [
    {
      'id': 'ADJ-001',
      'empName': 'د. أحمد محمود السالم',
      'type': 'بونص مكافأة',
      'amount': 500.0,
      'category': 'تميز أداء وتغطية',
      'date': '2026-08-15',
      'notes': 'مكافأة تغطية عيادة طوارئ بيطرية',
    },
    {
      'id': 'ADJ-002',
      'empName': 'د. سارة فهد القحطاني',
      'type': 'خصم جزاء',
      'amount': 150.0,
      'category': 'تأخير حضور',
      'date': '2026-08-20',
      'notes': 'خصم تأخير 45 دقيقة عن موعد الدوام الرسمي',
    },
    {
      'id': 'ADJ-003',
      'empName': 'د. ياسر طارق الغامدي',
      'type': 'خصم جزاء',
      'amount': 728.0,
      'category': 'إجازة بدون راتب',
      'date': '2026-08-25',
      'notes': 'خصم 10 أيام إجازة غير مدفوعة حسب الطلب REQ-2026-078',
    },
    {
      'id': 'ADJ-004',
      'empName': 'ريم محمد المطيري',
      'type': 'خصم جزاء',
      'amount': 400.0,
      'category': 'غياب بدون عذر',
      'date': '2026-08-28',
      'notes': 'خصم غياب يوم كامل بدون إذن مسبق',
    },
  ];

  List<Map<String, dynamic>> get hrPayrollItems => List.unmodifiable(_hrPayrollItems);
  List<Map<String, dynamic>> get hrAdjustmentsLedger => List.unmodifiable(_hrAdjustmentsLedger);

  /// تطبيق مكافأة أو خصم من شاشات الحضور / الإجازات / الرواتب مباشرة على كشف المرتبات
  void applyHrAdjustment({
    required String empName,
    required bool isBonus,
    required double amount,
    required String category,
    required String notes,
    String? periodName,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) return;
    final nowStr = SafeCast.formatDate(DateTime.now());
    final normEmp = empName.trim().toLowerCase();

    final idx = _hrPayrollItems.indexWhere((e) => (e['empName']?.toString().trim().toLowerCase() ?? '') == normEmp);
    if (idx != -1) {
      final item = _hrPayrollItems[idx];
      final paidPeriods = (item['paidPeriods'] as List?)?.map((e) => e.toString()).toSet() ?? const <String>{};
      if (periodName != null && periodName.trim().isNotEmpty && paidPeriods.contains(periodName.trim())) {
        throw Exception('لا يمكن تعديل مسير راتب تم صرفه بالفعل للموظف $empName لفترة ${periodName.trim()}');
      }
    }

    _hrAdjustmentsLedger.insert(0, {
      'id': UniqueIdGenerator.next('ADJ'),
      'empName': empName,
      'type': isBonus ? 'بونص مكافأة' : 'خصم جزاء',
      'amount': safeAmt,
      'category': category,
      'date': nowStr,
      'notes': notes,
    });

    if (idx != -1) {
      final item = _hrPayrollItems[idx];
      if (isBonus) {
        item['bonus'] = SafeCast.roundMoney(SafeCast.toDouble(item['bonus']) + safeAmt);
        item['netSalary'] = SafeCast.roundMoney(SafeCast.toDouble(item['netSalary']) + safeAmt);
      } else {
        item['deductions'] = SafeCast.roundMoney(SafeCast.toDouble(item['deductions']) + safeAmt);
        item['netSalary'] = SafeCast.roundMoney((SafeCast.toDouble(item['netSalary']) - safeAmt).clamp(0.0, double.infinity));
      }
      if (notes.isNotEmpty) {
        item['notes'] = '${item['notes']} | $notes';
      }
    }

    final accIdx = _payrollItems.indexWhere((e) {
      final name = e['name']?.toString().trim().toLowerCase() ?? '';
      return name == normEmp ||
          (name.length >= 4 && (name.contains(normEmp) || normEmp.contains(name)));
    });
    if (accIdx != -1 && _payrollItems[accIdx]['status'] == 'بانتظار الاعتماد') {
      final accItem = _payrollItems[accIdx];
      if (isBonus) {
        accItem['commission'] = SafeCast.roundMoney(SafeCast.toDouble(accItem['commission']) + safeAmt);
        accItem['netSalary'] = SafeCast.roundMoney(SafeCast.toDouble(accItem['netSalary']) + safeAmt);
        accItem['remaining'] = SafeCast.roundMoney(SafeCast.toDouble(accItem['remaining']) + safeAmt);
      } else {
        accItem['deductions'] = SafeCast.roundMoney(SafeCast.toDouble(accItem['deductions']) + safeAmt);
        accItem['netSalary'] = SafeCast.roundMoney((SafeCast.toDouble(accItem['netSalary']) - safeAmt).clamp(0.0, double.infinity));
        accItem['remaining'] = SafeCast.roundMoney((SafeCast.toDouble(accItem['remaining']) - safeAmt).clamp(0.0, double.infinity));
      }
    }

    notifyListeners();
  }

  List<Map<String, dynamic>> markHrPayrollPosted({
    String? onlyEmpId,
    String? onlyBranch,
    String? periodName,
  }) {
    final nowStr = SafeCast.formatDate(DateTime.now());
    final cleanPeriod = (periodName ?? 'الشهر الحالي').trim();
    final posted = <Map<String, dynamic>>[];
    for (final item in _hrPayrollItems) {
      if (onlyEmpId != null && item['empId'] != onlyEmpId) continue;
      if (onlyBranch != null && onlyBranch != 'الكل' && item['branch'] != onlyBranch) continue;
      final paidPeriods = (item['paidPeriods'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
      if (!paidPeriods.contains(cleanPeriod)) {
        paidPeriods.add(cleanPeriod);
        item['paidPeriods'] = paidPeriods;
        item['lastPaidPeriod'] = cleanPeriod;
        item['status'] = 'تم الصرف';
        item['paymentDate'] = nowStr;
        posted.add(Map<String, dynamic>.from(item));
      }
    }
    if (posted.isNotEmpty) notifyListeners();
    return posted;
  }

  /// تسجيل فاتورة مشتريات مورد ناتجة عن استلام شحنة بالمخزن الرئيسي
  void recordSupplierPurchaseBill({
    required String billId,
    required String supplierName,
    required String company,
    required double amount,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) return;
    final nowStr = SafeCast.formatDate(DateTime.now());
    final idx = _supplierTransactions.indexWhere((s) => s['supplierName'] == supplierName);
    if (idx != -1) {
      final txs = List<Map<String, dynamic>>.from(_supplierTransactions[idx]['transactions'] as List);
      final prevBal = txs.isNotEmpty ? SafeCast.toDouble(txs.last['balance']) : 0.0;
      txs.add({
        'id': billId,
        'type': 'فاتورة توريد مخزن',
        'date': nowStr,
        'amount': safeAmt,
        'credit': safeAmt,
        'debit': 0.0,
        'balance': SafeCast.roundMoney(prevBal + safeAmt),
      });
      _supplierTransactions[idx]['transactions'] = txs;
    } else {
      _supplierTransactions.add({
        'supplierName': supplierName,
        'company': company.isNotEmpty ? company : supplierName,
        'transactions': [
          {
            'id': billId,
            'type': 'فاتورة توريد مخزن',
            'date': nowStr,
            'amount': safeAmt,
            'credit': safeAmt,
            'debit': 0.0,
            'balance': safeAmt,
          },
        ],
      });
    }
    notifyListeners();
  }

  /// تسجيل سداد لمورد في دفتر الأستاذ المساعد والخزينة/البنك
  void recordSupplierPayment({
    required String supplierName,
    required String billId,
    required double amount,
    required String accountUsed,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ السداد للمورد يجب أن يكون أكبر من الصفر');
    }
    final idx = _supplierTransactions.indexWhere((s) => s['supplierName'] == supplierName);
    if (idx == -1) {
      throw Exception('المورد غير مسجل في كشف حساب الموردين: $supplierName');
    }
    final txs = List<Map<String, dynamic>>.from(_supplierTransactions[idx]['transactions'] as List);
    final prevBal = txs.isNotEmpty ? SafeCast.toDouble(txs.last['balance']) : 0.0;
    if (safeAmt > prevBal + 0.01) {
      throw Exception('مبلغ السداد (${safeAmt.toStringAsFixed(2)}) أكبر من المستحق للمورد (${prevBal.toStringAsFixed(2)} ر.س)');
    }

    // Post cash/bank payment FIRST so insufficient balance aborts cleanly
    addPaymentVoucher(
      account: accountUsed,
      amount: safeAmt,
      party: supplierName,
      notes: 'سداد فاتورة المورد $billId',
    );

    final nowStr = SafeCast.formatDate(DateTime.now());
    txs.add({
      'id': UniqueIdGenerator.next('PAY-$billId'),
      'type': 'دفعة سداد',
      'date': nowStr,
      'amount': safeAmt,
      'credit': 0.0,
      'debit': safeAmt,
      'balance': SafeCast.roundMoney((prevBal - safeAmt).clamp(0.0, double.infinity)),
    });
    _supplierTransactions[idx]['transactions'] = txs;
    notifyListeners();
  }

  /// مزامنة تعديل اسم أو شركة المورد في دفتر الأستاذ المساعد للموردين
  void renameSupplierInLedger(String oldName, String newName, {String? company}) {
    final cleanOld = oldName.trim();
    final cleanNew = newName.trim();
    if (cleanOld.isEmpty || cleanNew.isEmpty) return;
    bool changed = false;
    for (final s in _supplierTransactions) {
      if ((s['supplierName'] ?? '').toString().trim() == cleanOld) {
        s['supplierName'] = cleanNew;
        if (company != null && company.trim().isNotEmpty) {
          s['company'] = company.trim();
        }
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 6. FINANCIAL STATEMENTS CALCULATIONS (قائمة الدخل، الميزانية، التدفقات)
  // ──────────────────────────────────────────────────────────────────────────

  // Income Statement (P&L) Data
  Map<String, dynamic> get incomeStatementData {
    const vetRevenues = 145000.0;
    const pharmacyRevenues = 98000.0;
    const labRevenues = 112000.0;
    const otherRevenues = 15000.0;
    const totalRevenues = vetRevenues + pharmacyRevenues + labRevenues + otherRevenues;

    const medicinesCost = 42000.0;
    const labSuppliesCost = 28000.0;
    const servicesCost = 18000.0;
    const totalCogs = medicinesCost + labSuppliesCost + servicesCost;

    final grossProfit = totalRevenues - totalCogs;

    final salariesExp = _expenses.where((e) => e['category'] == 'رواتب').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])) + 32200.0;
    final rentExp = _expenses.where((e) => e['category'] == 'إيجارات').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount']));
    final utilitiesExp = _expenses.where((e) => e['category'] == 'كهرباء ومياه').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount']));
    final maintenanceExp = _expenses.where((e) => e['category'] == 'صيانة').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount']));
    final marketingExp = _expenses.where((e) => e['category'] == 'تسويق').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount']));
    final internetExp = _expenses.where((e) => e['category'] == 'إنترنت واتصالات').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])) + 1400.0;
    const adminExp = 3200.0;
    final otherExp = _expenses.where((e) => e['category'] == 'مصروفات إدارية').fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])) + 1800.0;

    final totalOperatingExpenses = salariesExp + rentExp + utilitiesExp + maintenanceExp + marketingExp + internetExp + adminExp + otherExp;
    final operatingProfit = grossProfit - totalOperatingExpenses;
    const taxRate = 0.15;
    final taxAmount = SafeCast.roundMoney((operatingProfit * taxRate).clamp(0.0, double.infinity));
    final netProfitAfterTax = SafeCast.roundMoney(operatingProfit - taxAmount);

    return {
      'vetRevenues': vetRevenues,
      'pharmacyRevenues': pharmacyRevenues,
      'labRevenues': labRevenues,
      'otherRevenues': otherRevenues,
      'totalRevenues': totalRevenues,
      'medicinesCost': medicinesCost,
      'labSuppliesCost': labSuppliesCost,
      'servicesCost': servicesCost,
      'totalCogs': totalCogs,
      'grossProfit': grossProfit,
      'salariesExp': salariesExp,
      'rentExp': rentExp,
      'utilitiesExp': utilitiesExp,
      'maintenanceExp': maintenanceExp,
      'marketingExp': marketingExp,
      'internetExp': internetExp,
      'adminExp': adminExp,
      'otherExp': otherExp,
      'totalOperatingExpenses': SafeCast.roundMoney(totalOperatingExpenses),
      'operatingProfit': SafeCast.roundMoney(operatingProfit),
      'taxAmount': taxAmount,
      'netProfitAfterTax': netProfitAfterTax,
    };
  }

  // Balance Sheet Data
  Map<String, dynamic> get balanceSheetData {
    final cashTreasury = totalTreasuryBalance;
    final cashBanks = totalBankBalance;
    const receivables = 45000.0;
    const inventory = 125000.0;
    const otherCurrentAssets = 0.0;
    final totalCurrentAssets = SafeCast.roundMoney(cashTreasury + cashBanks + receivables + inventory + otherCurrentAssets);

    const fixedEquipment = 180000.0;
    const fixedFurniture = 45000.0;
    const fixedVehicles = 95000.0;
    const fixedMedicalDevices = 340000.0;
    const fixedComputers = 35000.0;
    const accumDeprec = 75000.0;
    const totalFixedAssetsGross = fixedEquipment + fixedFurniture + fixedVehicles + fixedMedicalDevices + fixedComputers;
    const totalFixedAssets = totalFixedAssetsGross - accumDeprec;

    final totalAssets = SafeCast.roundMoney(totalCurrentAssets + totalFixedAssets);

    final suppliersPayable = totalSupplierPayables;
    const salariesPayable = 26600.0;
    const expensesPayable = 8500.0;
    const loansPayable = 120000.0;
    const otherLiabilities = 15000.0;
    final totalLiabilities = SafeCast.roundMoney(suppliersPayable + salariesPayable + expensesPayable + loansPayable + otherLiabilities);

    const capital = 996100.0;
    const retainedEarnings = 150000.0;
    final periodProfit = SafeCast.toDouble(incomeStatementData['operatingProfit']);
    final totalEquity = SafeCast.roundMoney(capital + retainedEarnings + periodProfit);

    final totalLiabilitiesAndEquity = SafeCast.roundMoney(totalLiabilities + totalEquity);
    final difference = SafeCast.roundMoney(totalAssets - totalLiabilitiesAndEquity);

    return {
      'cashTreasury': cashTreasury,
      'cashBanks': cashBanks,
      'receivables': receivables,
      'inventory': inventory,
      'otherCurrentAssets': otherCurrentAssets,
      'totalCurrentAssets': totalCurrentAssets,
      'fixedEquipment': fixedEquipment,
      'fixedFurniture': fixedFurniture,
      'fixedVehicles': fixedVehicles,
      'fixedMedicalDevices': fixedMedicalDevices,
      'fixedComputers': fixedComputers,
      'accumDeprec': accumDeprec,
      'totalFixedAssets': totalFixedAssets,
      'totalAssets': totalAssets,
      'suppliersPayable': suppliersPayable,
      'salariesPayable': salariesPayable,
      'expensesPayable': expensesPayable,
      'loansPayable': loansPayable,
      'otherLiabilities': otherLiabilities,
      'totalLiabilities': totalLiabilities,
      'capital': capital,
      'retainedEarnings': retainedEarnings,
      'periodProfit': periodProfit,
      'totalEquity': totalEquity,
      'totalLiabilitiesAndEquity': totalLiabilitiesAndEquity,
      'difference': difference,
      'isBalanced': difference.abs() < 1.0,
    };
  }

  // Cash Flow Statement Data (anchored dynamically to actual treasury + bank ending cash)
  Map<String, dynamic> get cashFlowData {
    final receiptsFromVouchers = _vouchersHistory
        .where((v) => v['type'] == 'سند قبض')
        .fold(0.0, (s, v) => s + SafeCast.toDouble(v['amount']));
    final clientReceipts = SafeCast.roundMoney(340000.0 + receiptsFromVouchers);

    final supplierPaymentsFromVouchers = _vouchersHistory
        .where((v) => v['type'] == 'سند صرف')
        .fold(0.0, (s, v) => s + SafeCast.toDouble(v['amount']));
    final supplierPayments = SafeCast.roundMoney(-(115000.0 + supplierPaymentsFromVouchers));

    final salariesPayments = SafeCast.roundMoney(-(_expenses
            .where((e) => e['category'] == 'رواتب')
            .fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])) +
        34200.0));
    final rentPayments = SafeCast.roundMoney(-_expenses
        .where((e) => e['category'] == 'إيجارات')
        .fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])));
    final operatingExpensesPayments = SafeCast.roundMoney(-_expenses
        .where((e) => e['category'] != 'رواتب' && e['category'] != 'إيجارات')
        .fold(0.0, (s, e) => s + SafeCast.toDouble(e['amount'])));
    final operatingCashFlow = SafeCast.roundMoney(
        clientReceipts + supplierPayments + salariesPayments + rentPayments + operatingExpensesPayments);

    const purchaseEquipment = -25000.0;
    const purchaseMedicalDevices = -35000.0;
    const saleOfAssets = 10000.0;
    const investingCashFlow = purchaseEquipment + purchaseMedicalDevices + saleOfAssets;

    const capitalAddition = 0.0;
    const newLoans = 50000.0;
    const loanRepayment = -20000.0;
    const dividendsPaid = -30000.0;
    const financingCashFlow = capitalAddition + newLoans + loanRepayment + dividendsPaid;

    final netCashChange = SafeCast.roundMoney(operatingCashFlow + investingCashFlow + financingCashFlow);
    final endPeriodCash = SafeCast.roundMoney(totalTreasuryBalance + totalBankBalance);
    final startPeriodCash = SafeCast.roundMoney(endPeriodCash - netCashChange);

    return {
      'clientReceipts': clientReceipts,
      'supplierPayments': supplierPayments,
      'salariesPayments': salariesPayments,
      'rentPayments': rentPayments,
      'operatingExpensesPayments': operatingExpensesPayments,
      'operatingCashFlow': operatingCashFlow,
      'purchaseEquipment': purchaseEquipment,
      'purchaseMedicalDevices': purchaseMedicalDevices,
      'saleOfAssets': saleOfAssets,
      'investingCashFlow': investingCashFlow,
      'capitalAddition': capitalAddition,
      'newLoans': newLoans,
      'loanRepayment': loanRepayment,
      'dividendsPaid': dividendsPaid,
      'financingCashFlow': financingCashFlow,
      'netCashChange': netCashChange,
      'startPeriodCash': startPeriodCash,
      'endPeriodCash': endPeriodCash,
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 7. UNIFIED HR, ROLES, ATTENDANCE & LEAVES STATE (الموارد البشرية والصلاحيات)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _jobRoles = [
    {
      'title': 'مدير فرع',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': true,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': true,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': true,
        'إدارة الموردين وطلبات الشراء': true,
        'عرض التقارير المالية': true,
        'إدارة بيانات العملاء والحيوانات': true,
        'إدارة النظام والموارد البشرية': true,
      },
    },
    {
      'title': 'موظف استقبال',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': true,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': true,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'طبيب بيطري',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'فني مختبر',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'صيدلي',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': true,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'محاسب',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': true,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': true,
        'إدارة الموردين وطلبات الشراء': true,
        'عرض التقارير المالية': true,
        'إدارة بيانات العملاء والحيوانات': false,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'موظف نظافة',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': false,
        'إدارة النظام والموارد البشرية': false,
      },
    },
    {
      'title': 'موظف امن',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': false,
        'إدارة النظام والموارد البشرية': false,
      },
    },
  ];

  final List<Map<String, dynamic>> _hrEmployees = [
    {
      'id': 'EMP-101',
      'name': 'د. أحمد محمود السالم',
      'systemRole': 'طبيب بيطري',
      'role': 'طبيب بيطري أول - قسم الكشوفات والعمليات',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '0501234567',
      'email': 'ahmed.salem@vetprinciples.com',
      'salary': 14500.0,
      'hireDate': '2022-03-15',
      'status': 'نشط',
      'totalEntitlement': 30,
      'usedDays': 12,
      'remainingDays': 18,
      'carriedOver': 5,
    },
    {
      'id': 'EMP-102',
      'name': 'د. سارة فهد القحطاني',
      'systemRole': 'فني مختبر',
      'role': 'أخصائية مختبرات بيطرية وقسم الفحوصات',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '0559876543',
      'email': 'sara.qahtani@vetprinciples.com',
      'salary': 12000.0,
      'hireDate': '2023-01-10',
      'status': 'نشط',
      'totalEntitlement': 30,
      'usedDays': 8,
      'remainingDays': 22,
      'carriedOver': 0,
    },
    {
      'id': 'EMP-103',
      'name': 'م. خالد عبدالله الدوسري',
      'systemRole': 'مدير فرع',
      'role': 'مدير فرع جدة والإدارة الفنية',
      'branch': 'فرع جدة',
      'phone': '0543218765',
      'email': 'khalid.dosari@vetprinciples.com',
      'salary': 16500.0,
      'hireDate': '2021-06-01',
      'status': 'نشط',
      'totalEntitlement': 30,
      'usedDays': 20,
      'remainingDays': 10,
      'carriedOver': 10,
    },
    {
      'id': 'EMP-104',
      'name': 'عمر عبد الرحمن الشمري',
      'systemRole': 'موظف استقبال',
      'role': 'موظف استقبال وتنسيق مراجعين',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '0564443322',
      'email': 'omar.shammari@vetprinciples.com',
      'salary': 6500.0,
      'hireDate': '2023-08-20',
      'status': 'في إجازة',
      'totalEntitlement': 30,
      'usedDays': 5,
      'remainingDays': 25,
      'carriedOver': 0,
    },
    {
      'id': 'EMP-105',
      'name': 'د. ياسر طارق الغامدي',
      'systemRole': 'طبيب بيطري',
      'role': 'جراح بيطري متخصص في العمليات الدقيقة',
      'branch': 'فرع الدمام',
      'phone': '0507778899',
      'email': 'yasser.ghamdi@vetprinciples.com',
      'salary': 15800.0,
      'hireDate': '2022-11-05',
      'status': 'نشط',
      'totalEntitlement': 30,
      'usedDays': 15,
      'remainingDays': 15,
      'carriedOver': 3,
    },
    {
      'id': 'EMP-106',
      'name': 'ريم محمد المطيري',
      'systemRole': 'محاسب',
      'role': 'محاسبة صيدلية ومسئولة حسابات',
      'branch': 'فرع جدة',
      'phone': '0531112233',
      'email': 'reem.mutairi@vetprinciples.com',
      'salary': 8500.0,
      'hireDate': '2024-02-01',
      'status': 'نشط',
      'totalEntitlement': 30,
      'usedDays': 14,
      'remainingDays': 16,
      'carriedOver': 2,
    },
  ];

  final List<Map<String, dynamic>> _attendanceLogs = [
    {
      'id': 'ATT-001',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-101',
      'empName': 'د. أحمد محمود السالم',
      'role': 'طبيب بيطري أول',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '08:00 ص',
      'checkOut': '04:30 م',
      'workHours': '8.5 ساعة',
      'overtime': '0.5 ساعة',
      'delay': '0 دقيقة',
      'status': 'منظم',
      'notes': 'التزام ممتاز بالمواعيد',
      'linkedAction': 'إضافة بونص إضافي (0.5 ساعة)',
      'adjustmentApplied': false,
    },
    {
      'id': 'ATT-002',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-102',
      'empName': 'د. سارة فهد القحطاني',
      'role': 'أخصائية مختبرات بيطرية',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '08:45 ص',
      'checkOut': '04:00 م',
      'workHours': '7.25 ساعة',
      'overtime': '0 ساعة',
      'delay': '45 دقيقة',
      'status': 'متأخر',
      'notes': 'تأخير بعذر ازدحام مروري',
      'linkedAction': 'تسجيل خصم تأخير 45 دقيقة',
      'adjustmentApplied': false,
    },
    {
      'id': 'ATT-003',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-103',
      'empName': 'م. خالد عبدالله الدوسري',
      'role': 'مدير الفرع',
      'branch': 'فرع جدة',
      'checkIn': '07:55 ص',
      'checkOut': '05:00 م',
      'workHours': '9.0 ساعات',
      'overtime': '1.0 ساعة',
      'delay': '0 دقيقة',
      'status': 'منظم',
      'notes': 'اجتماع إدارة فنية',
      'linkedAction': 'إضافة بونص إضافي (1 ساعة)',
      'adjustmentApplied': false,
    },
    {
      'id': 'ATT-004',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-104',
      'empName': 'عمر عبد الرحمن الشمري',
      'role': 'موظف استقبال وتنسيق',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'workHours': '0 ساعة',
      'overtime': '0 ساعة',
      'delay': '0 دقيقة',
      'status': 'في إجازة',
      'notes': 'إجازة سنوية معتمدة برقم REQ-2026-079',
      'linkedAction': 'مرتبط برصيد الإجازات المعتمد',
      'adjustmentApplied': false,
    },
    {
      'id': 'ATT-005',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-105',
      'empName': 'د. ياسر طارق الغامدي',
      'role': 'جراح بيطري متخصص',
      'branch': 'فرع الدمام',
      'checkIn': '08:10 ص',
      'checkOut': '04:30 م',
      'workHours': '8.33 ساعة',
      'overtime': '0.3 ساعة',
      'delay': '10 دقائق',
      'status': 'منظم',
      'notes': 'عملية جراحية طارئة',
      'linkedAction': null,
      'adjustmentApplied': false,
    },
    {
      'id': 'ATT-006',
      'date': SafeCast.formatDate(DateTime.now()),
      'empId': 'EMP-106',
      'empName': 'ريم محمد المطيري',
      'role': 'محاسبة صيدلية ومستودع',
      'branch': 'فرع جدة',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'workHours': '0 ساعة',
      'overtime': '0 ساعة',
      'delay': '8 ساعات',
      'status': 'غائب',
      'notes': 'غائب بدون إذن مسبق - يستوجب إجراء جزاء',
      'linkedAction': 'تسجيل خصم غائب يوم كامل (خصم جزاء)',
      'adjustmentApplied': false,
    },
  ];

  final List<Map<String, dynamic>> _leavePolicies = [
    {
      'id': 'POL-01',
      'title': 'الإجازة السنوية الاعتيادية',
      'daysAllowed': 30,
      'payPercentage': 100,
      'carryOverAllowed': true,
      'maxCarryOver': 15,
      'minNoticeDays': 7,
      'iconKey': 'date_range',
      'colorHex': 0xFF1E88E5,
      'description': 'إجازة سنوية مدفوعة الأجر بالكامل تستحق بعد إتمام الفترة التجريبية.',
    },
    {
      'id': 'POL-02',
      'title': 'الإجازة المرضية',
      'daysAllowed': 15,
      'payPercentage': 100,
      'carryOverAllowed': false,
      'maxCarryOver': 0,
      'minNoticeDays': 0,
      'iconKey': 'medical',
      'colorHex': 0xFFE53935,
      'description': 'إجازة طارئة للمحتوى الصحي تتطلب تقريراً طبياً معتمداً.',
    },
    {
      'id': 'POL-03',
      'title': 'الإجازة الطارئة (العارضة)',
      'daysAllowed': 5,
      'payPercentage': 100,
      'carryOverAllowed': false,
      'maxCarryOver': 0,
      'minNoticeDays': 0,
      'iconKey': 'warning',
      'colorHex': 0xFFFB8C00,
      'description': 'تُمنح للحالات الطارئة جداً وتخصم من رصيد الإجازات بدون إذن مسبق.',
    },
    {
      'id': 'POL-04',
      'title': 'إجازة بدون راتب',
      'daysAllowed': 30,
      'payPercentage': 0,
      'carryOverAllowed': false,
      'maxCarryOver': 0,
      'minNoticeDays': 14,
      'iconKey': 'money_off',
      'colorHex': 0xFF757575,
      'description': 'إجازة اختيارية بموافقة الإدارة وتؤثر على صافي مستحقات كشف المرتبات.',
    },
    {
      'id': 'POL-05',
      'title': 'إجازة الأمومة والوضع',
      'daysAllowed': 70,
      'payPercentage': 100,
      'carryOverAllowed': false,
      'maxCarryOver': 0,
      'minNoticeDays': 30,
      'iconKey': 'family',
      'colorHex': 0xFF8E24AA,
      'description': 'إجازة خاصة بالموظفات وتصرف بكامل المزايا وفق نظام العمل.',
    },
    {
      'id': 'POL-06',
      'title': 'إجازة الدراسة والامتحانات',
      'daysAllowed': 10,
      'payPercentage': 100,
      'carryOverAllowed': false,
      'maxCarryOver': 0,
      'minNoticeDays': 10,
      'iconKey': 'school',
      'colorHex': 0xFF43A047,
      'description': 'تُمنح للموظفين الملتحقين بالدراسات العليا والامتحانات المهنية.',
    },
  ];

  final List<Map<String, dynamic>> _leaveRequests = [
    {
      'id': 'REQ-2026-081',
      'empId': 'EMP-101',
      'empName': 'د. أحمد محمود السالم',
      'role': 'طبيب بيطري أول',
      'branch': 'فرع الرياض الرئيسي',
      'leaveType': 'إجازة سنوية اعتيادية',
      'startDate': '2026-09-10',
      'endDate': '2026-09-20',
      'totalDays': 10,
      'remainingBalanceBefore': 18,
      'substituteEmp': 'د. ياسر طارق الغامدي',
      'reason': 'إجازة عائلية سنوية خطط لها مسبقاً.',
      'status': 'بانتظار الاعتماد',
      'requestDate': '2026-09-02',
      'approverNote': '',
      'linkedDeductionBonus': null,
    },
    {
      'id': 'REQ-2026-080',
      'empId': 'EMP-102',
      'empName': 'د. سارة فهد القحطاني',
      'role': 'أخصائي مختبر',
      'branch': 'فرع الرياض الرئيسي',
      'leaveType': 'إجازة مرضية',
      'startDate': '2026-09-01',
      'endDate': '2026-09-04',
      'totalDays': 4,
      'remainingBalanceBefore': 22,
      'substituteEmp': 'ريم محمد المطيري',
      'reason': 'وعكة صحية حادة متصلة بعذر طبي مرفق.',
      'status': 'معتمدة',
      'requestDate': '2026-08-31',
      'approverNote': 'تمت الموافقة وتحديث جدول الحضور والإنصراف تلقائياً.',
      'linkedDeductionBonus': null,
    },
    {
      'id': 'REQ-2026-079',
      'empId': 'EMP-104',
      'empName': 'عمر عبد الرحمن الشمري',
      'role': 'موظف استقبال',
      'branch': 'فرع الرياض الرئيسي',
      'leaveType': 'إجازة طارئة',
      'startDate': '2026-08-28',
      'endDate': '2026-08-29',
      'totalDays': 2,
      'remainingBalanceBefore': 25,
      'substituteEmp': 'م. خالد عبدالله الدوسري',
      'reason': 'ظرف عائلي طارئ.',
      'status': 'معتمدة',
      'requestDate': '2026-08-28',
      'approverNote': 'إجازة عارضة معتمدة.',
      'linkedDeductionBonus': null,
    },
    {
      'id': 'REQ-2026-078',
      'empId': 'EMP-105',
      'empName': 'د. ياسر طارق الغامدي',
      'role': 'طبيب بيطري',
      'branch': 'فرع الدمام',
      'leaveType': 'إجازة بدون راتب',
      'startDate': '2026-09-15',
      'endDate': '2026-09-25',
      'totalDays': 10,
      'remainingBalanceBefore': 15,
      'substituteEmp': 'د. أحمد محمود السالم',
      'reason': 'سفر شخصي خارجي.',
      'status': 'بانتظار الاعتماد',
      'requestDate': '2026-09-01',
      'approverNote': '',
      'linkedDeductionBonus': 'خصم إجازة غير مدفوعة (10 أيام)',
    },
    {
      'id': 'REQ-2026-077',
      'empId': 'EMP-106',
      'empName': 'ريم محمد المطيري',
      'role': 'محاسب',
      'branch': 'فرع جدة',
      'leaveType': 'إجازة دراسية',
      'startDate': '2026-08-10',
      'endDate': '2026-08-15',
      'totalDays': 5,
      'remainingBalanceBefore': 16,
      'substituteEmp': 'عمر عبد الرحمن الشمري',
      'reason': 'امتحانات ماجستير إدارة الأعمال.',
      'status': 'مرفوضة',
      'requestDate': '2026-08-05',
      'approverNote': 'تعذر الموافقة لتعارضها مع موعد إغلاق الحسابات الشهرية.',
      'linkedDeductionBonus': null,
    },
  ];

  List<Map<String, dynamic>> get jobRoles => List.unmodifiable(_jobRoles);
  List<Map<String, dynamic>> get hrEmployees => List.unmodifiable(_hrEmployees);
  List<Map<String, dynamic>> get attendanceLogs => List.unmodifiable(_attendanceLogs);
  List<Map<String, dynamic>> get leavePolicies => List.unmodifiable(_leavePolicies);
  List<Map<String, dynamic>> get leaveRequests => List.unmodifiable(_leaveRequests);

  int get pendingLeaveRequestsCount =>
      _leaveRequests.where((r) => r['status'] == 'بانتظار الاعتماد').length;

  int get onLeaveEmployeesCount =>
      _hrEmployees.where((e) => e['status'] == 'في إجازة').length;

  int get attendanceRatePercent {
    if (_attendanceLogs.isEmpty) return 100;
    final present = _attendanceLogs
        .where((l) => l['status'] == 'منظم' || l['status'] == 'متأخر')
        .length;
    return ((present / _attendanceLogs.length) * 100).round();
  }

  int getStaffCountForRole(String roleTitle) {
    return _hrEmployees.where((e) => e['systemRole'] == roleTitle).length;
  }

  Map<String, bool> getPermissionsForRole(String roleTitle) {
    final role = _jobRoles.where((r) => r['title'] == roleTitle).firstOrNull;
    if (role == null || role['permissions'] is! Map) return {};
    return Map<String, bool>.from(
      (role['permissions'] as Map).map((k, v) => MapEntry(k.toString(), v == true)),
    );
  }

  int getGrantedPermissionsCountForRole(String roleTitle) {
    return getPermissionsForRole(roleTitle).values.where((v) => v).length;
  }

  void addJobRole(String title) {
    final clean = title.trim();
    if (clean.isEmpty) {
      throw Exception('يرجى إدخال المسمى الوظيفي');
    }
    final exists = _jobRoles.any(
      (r) => r['title'].toString().trim().toLowerCase() == clean.toLowerCase(),
    );
    if (exists) {
      throw Exception('الدور الوظيفي "$clean" موجود مسبقاً');
    }
    _jobRoles.add({
      'title': clean,
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': false,
        'إدارة النظام والموارد البشرية': false,
      },
    });
    notifyListeners();
  }

  void toggleJobRoleStatus(String roleTitle, bool isActive) {
    if (roleTitle == 'مدير فرع' || roleTitle == 'مدير النظام') return;
    final idx = _jobRoles.indexWhere((r) => r['title'] == roleTitle);
    if (idx == -1) return;
    _jobRoles[idx]['isActive'] = isActive;
    notifyListeners();
  }

  void renameJobRole(String oldTitle, String newTitle) {
    if (oldTitle == 'مدير فرع' || oldTitle == 'مدير النظام') {
      throw Exception('لا يمكن إعادة تسمية دور الإدارة الأساسي');
    }
    final cleanNew = newTitle.trim();
    if (cleanNew.isEmpty || cleanNew == oldTitle) return;
    final duplicate = _jobRoles.any(
      (r) => r['title'].toString().trim().toLowerCase() == cleanNew.toLowerCase(),
    );
    if (duplicate) {
      throw Exception('الدور الوظيفي "$cleanNew" موجود مسبقاً');
    }
    final idx = _jobRoles.indexWhere((r) => r['title'] == oldTitle);
    if (idx == -1) return;
    _jobRoles[idx]['title'] = cleanNew;
    for (final emp in _hrEmployees) {
      if (emp['systemRole'] == oldTitle) {
        emp['systemRole'] = cleanNew;
      }
    }
    notifyListeners();
  }

  void toggleJobRolePermission(String roleTitle, String permKey, bool value) {
    if (roleTitle == 'مدير فرع' || roleTitle == 'مدير النظام') return;
    final idx = _jobRoles.indexWhere((r) => r['title'] == roleTitle);
    if (idx == -1) return;
    final perms = Map<String, bool>.from(
      (_jobRoles[idx]['permissions'] as Map).map((k, v) => MapEntry(k.toString(), v == true)),
    );
    perms[permKey] = value;
    _jobRoles[idx]['permissions'] = perms;
    notifyListeners();
  }

  void deleteJobRole(String roleTitle) {
    if (roleTitle == 'مدير فرع' || roleTitle == 'مدير النظام') {
      throw Exception('لا يمكن حذف دور الإدارة الأساسي');
    }
    final assigned = getStaffCountForRole(roleTitle);
    if (assigned > 0) {
      throw Exception('لا يمكن حذف الدور "$roleTitle" لارتباطه بعدد $assigned موظف');
    }
    _jobRoles.removeWhere((r) => r['title'] == roleTitle);
    notifyListeners();
  }

  void addHrEmployee({
    String? customId,
    required String name,
    required String systemRole,
    required String roleDetail,
    required String branch,
    required String phone,
    required String email,
    required double salary,
    required String status,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('يرجى إدخال اسم الموظف');
    if (salary < 0 || !salary.isFinite) throw Exception('الراتب غير صالح');
    int maxNum = 100;
    for (final e in _hrEmployees) {
      final m = RegExp(r'^EMP-(\d+)$').firstMatch(e['id']?.toString() ?? '');
      if (m != null) {
        final n = int.tryParse(m.group(1) ?? '') ?? 0;
        if (n > maxNum) maxNum = n;
      }
    }
    final empId = (customId != null && customId.trim().isNotEmpty)
        ? customId.trim()
        : 'EMP-${maxNum + 1}';
    if (_hrEmployees.any((e) => e['id'] == empId)) {
      throw Exception('كود الموظف ($empId) مستخدم مسبقاً');
    }
    final cleanRole = roleDetail.trim().isEmpty ? systemRole : roleDetail.trim();
    _hrEmployees.insert(0, {
      'id': empId,
      'name': cleanName,
      'systemRole': systemRole,
      'role': cleanRole,
      'branch': branch,
      'phone': phone.trim(),
      'email': email.trim(),
      'salary': salary,
      'hireDate': SafeCast.formatDate(DateTime.now()),
      'status': status,
      'totalEntitlement': 30,
      'usedDays': 0,
      'remainingDays': 30,
      'carriedOver': 0,
    });
    _hrPayrollItems.insert(0, {
      'empId': empId,
      'empName': cleanName,
      'role': cleanRole,
      'branch': branch,
      'basicSalary': salary,
      'allowances': 0.0,
      'overtime': 0.0,
      'bonus': 0.0,
      'deductions': 0.0,
      'netSalary': salary,
      'status': 'بانتظار الاعتماد',
      'paymentDate': '--',
      'notes': 'تمت إضافته مع ملف الموظف الجديد',
    });
    notifyListeners();
  }

  void updateHrEmployee({
    required String empId,
    required String name,
    required String systemRole,
    required String roleDetail,
    required String branch,
    required String phone,
    required String email,
    required double salary,
    required String status,
  }) {
    final idx = _hrEmployees.indexWhere((e) => e['id'] == empId);
    if (idx == -1) return;
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('يرجى إدخال اسم الموظف');
    if (salary < 0 || !salary.isFinite) throw Exception('الراتب غير صالح');
    final cleanRole = roleDetail.trim().isEmpty ? systemRole : roleDetail.trim();
    final oldName = _hrEmployees[idx]['name']?.toString() ?? '';
    _hrEmployees[idx]['name'] = cleanName;
    _hrEmployees[idx]['systemRole'] = systemRole;
    _hrEmployees[idx]['role'] = cleanRole;
    _hrEmployees[idx]['branch'] = branch;
    _hrEmployees[idx]['phone'] = phone.trim();
    _hrEmployees[idx]['email'] = email.trim();
    _hrEmployees[idx]['salary'] = salary;
    _hrEmployees[idx]['status'] = status;

    final pIdx = _hrPayrollItems.indexWhere((p) => p['empId'] == empId);
    if (pIdx != -1) {
      final p = _hrPayrollItems[pIdx];
      p['empName'] = cleanName;
      p['role'] = cleanRole;
      p['branch'] = branch;
      if (p['status'] != 'تم الصرف') {
        p['basicSalary'] = salary;
        final allowances = SafeCast.toDouble(p['allowances']);
        final overtime = SafeCast.toDouble(p['overtime']);
        final bonus = SafeCast.toDouble(p['bonus']);
        final deductions = SafeCast.toDouble(p['deductions']);
        p['netSalary'] = SafeCast.roundMoney((salary + allowances + overtime + bonus - deductions).clamp(0.0, double.infinity));
      }
    }
    if (oldName.isNotEmpty && oldName != cleanName) {
      for (final log in _attendanceLogs) {
        if (log['empId'] == empId || log['empName'] == oldName) {
          log['empName'] = cleanName;
          log['role'] = cleanRole;
          log['branch'] = branch;
        }
      }
      for (final req in _leaveRequests) {
        if (req['empId'] == empId || req['empName'] == oldName) {
          req['empName'] = cleanName;
          req['role'] = cleanRole;
          req['branch'] = branch;
        }
      }
    }
    notifyListeners();
  }

  void deleteHrEmployee(String empId) {
    final idx = _hrEmployees.indexWhere((e) => e['id'] == empId);
    if (idx == -1) return;
    final payIdx = _hrPayrollItems.indexWhere((p) => p['empId'] == empId);
    if (payIdx != -1 && _hrPayrollItems[payIdx]['status'] == 'تم الصرف') {
      throw Exception('لا يمكن حذف موظف لديه رواتب مصروفة؛ يمكنك إيقافه بدلاً من الحذف');
    }
    _hrEmployees.removeAt(idx);
    if (payIdx != -1) _hrPayrollItems.removeAt(payIdx);
    notifyListeners();
  }

  void toggleHrEmployeeStatus(String empId) {
    final idx = _hrEmployees.indexWhere((e) => e['id'] == empId);
    if (idx == -1) return;
    final cur = _hrEmployees[idx]['status']?.toString() ?? 'نشط';
    _hrEmployees[idx]['status'] = cur == 'نشط' ? 'موقوف' : 'نشط';
    notifyListeners();
  }

  void adjustLeaveBalance({
    required String empId,
    required int days,
    required String adjustmentType,
  }) {
    final idx = _hrEmployees.indexWhere((e) => e['id'] == empId);
    if (idx == -1) return;
    final emp = _hrEmployees[idx];
    var total = SafeCast.toInt(emp['totalEntitlement'], 30);
    var remaining = SafeCast.toInt(emp['remainingDays']);
    var used = SafeCast.toInt(emp['usedDays']);
    if (adjustmentType.contains('خصم')) {
      final d = days.abs();
      remaining = (remaining - d).clamp(0, 365);
      used += d;
    } else if (adjustmentType.contains('الاستحقاق')) {
      total = (total + days).clamp(0, 365);
      remaining = (remaining + days).clamp(0, 365);
    } else {
      remaining = (remaining + days).clamp(0, 365);
      if (days > 0) total += days;
    }
    emp['totalEntitlement'] = total;
    emp['remainingDays'] = remaining;
    emp['usedDays'] = used;
    notifyListeners();
  }

  void addAttendanceLog({
    required String empQuery,
    required String checkIn,
    required String checkOut,
    required String status,
    required String notes,
    DateTime? date,
  }) {
    final q = empQuery.trim();
    if (q.isEmpty) throw Exception('يرجى إدخال اسم أو كود الموظف');
    final emp = _hrEmployees.where((e) {
      final name = e['name'].toString().toLowerCase();
      final id = e['id'].toString().toLowerCase();
      return name.contains(q.toLowerCase()) || id == q.toLowerCase();
    }).firstOrNull;

    final resolvedEmpName = emp?['name']?.toString() ?? q;
    final resolvedEmpId = emp?['id']?.toString() ?? UniqueIdGenerator.next('EMP');
    final dateStr = SafeCast.formatDate(date ?? DateTime.now());
    if (_attendanceLogs.any((l) =>
        l['empId']?.toString() == resolvedEmpId &&
        l['date']?.toString() == dateStr)) {
      throw Exception('تم تسجيل حضور الموظف ($resolvedEmpName) مسبقاً بتاريخ $dateStr');
    }
    final isAbsent = status == 'غائب';
    final isLate = status == 'متأخر';
    String? linkedAction;
    if (isAbsent) {
      linkedAction = 'تسجيل خصم غياب يوم (400 ر.س)';
      applyHrAdjustment(
        empName: resolvedEmpName,
        isBonus: false,
        amount: 400.0,
        category: 'غياب بدون عذر',
        notes: notes.trim().isEmpty ? 'خصم غياب تلقائي من سجل الحضور' : notes.trim(),
      );
    } else if (isLate) {
      linkedAction = 'تسجيل خصم تأخير (100 ر.س)';
      applyHrAdjustment(
        empName: resolvedEmpName,
        isBonus: false,
        amount: 100.0,
        category: 'تأخير حضور',
        notes: notes.trim().isEmpty ? 'خصم تأخير تلقائي من سجل الحضور' : notes.trim(),
      );
    }

    _attendanceLogs.insert(0, {
      'id': UniqueIdGenerator.next('ATT'),
      'date': SafeCast.formatDate(date ?? DateTime.now()),
      'empId': resolvedEmpId,
      'empName': resolvedEmpName,
      'role': emp?['role']?.toString() ?? 'موظف',
      'branch': emp?['branch']?.toString() ?? ClinicIdentity.mainBranchName,
      'checkIn': isAbsent ? '--:--' : checkIn.trim(),
      'checkOut': isAbsent ? '--:--' : checkOut.trim(),
      'workHours': isAbsent ? '0 ساعة' : '8.0 ساعات',
      'overtime': '0 ساعة',
      'delay': isLate ? '30 دقيقة' : '0 دقيقة',
      'status': status,
      'notes': notes.trim().isEmpty ? 'تسجيل يدوي من الإدارة' : notes.trim(),
      'linkedAction': linkedAction,
      'adjustmentApplied': isAbsent || isLate,
    });
    notifyListeners();
  }

  void punchLiveAttendance({
    required String empId,
    required String actionType,
    required String timeStr,
    DateTime? date,
  }) {
    final dateStr = SafeCast.formatDate(date ?? DateTime.now());
    final emp = _hrEmployees.where((e) => e['id'] == empId).firstOrNull;
    if (emp == null) return;
    final idx = _attendanceLogs.indexWhere(
      (l) => l['empId'] == empId && l['date'] == dateStr,
    );
    final isCheckIn = actionType.contains('Check-In') || actionType.contains('حضور');
    if (idx != -1) {
      if (isCheckIn) {
        _attendanceLogs[idx]['checkIn'] = timeStr;
        if (_attendanceLogs[idx]['status'] == 'غائب') {
          _attendanceLogs[idx]['status'] = 'منظم';
        }
      } else {
        _attendanceLogs[idx]['checkOut'] = timeStr;
      }
      _attendanceLogs[idx]['notes'] = 'تحديث بصمة مباشر ($timeStr)';
    } else {
      _attendanceLogs.insert(0, {
        'id': UniqueIdGenerator.next('ATT'),
        'date': dateStr,
        'empId': emp['id'],
        'empName': emp['name'],
        'role': emp['role'],
        'branch': emp['branch'],
        'checkIn': isCheckIn ? timeStr : '08:00 ص',
        'checkOut': isCheckIn ? '--:--' : timeStr,
        'workHours': isCheckIn ? 'قيد الدوام' : '8.0 ساعات',
        'overtime': '0 ساعة',
        'delay': '0 دقيقة',
        'status': 'منظم',
        'notes': 'تسجيل بصمة مباشر ($actionType)',
        'linkedAction': null,
        'adjustmentApplied': false,
      });
    }
    notifyListeners();
  }

  void applyAttendanceAdjustment(String attId, {double? customAmount}) {
    final idx = _attendanceLogs.indexWhere((l) => l['id'] == attId);
    if (idx == -1) return;
    final log = _attendanceLogs[idx];
    if (log['adjustmentApplied'] == true) {
      throw Exception('تم ترحيل الجزاء/المكافأة لهذا السجل مسبقاً');
    }
    final status = log['status']?.toString() ?? '';
    final isPenalty = status == 'غائب' || status == 'متأخر';
    final amt = customAmount ?? (status == 'غائب' ? 400.0 : (status == 'متأخر' ? 100.0 : 200.0));
    applyHrAdjustment(
      empName: log['empName'].toString(),
      isBonus: !isPenalty,
      amount: amt,
      category: isPenalty ? (status == 'غائب' ? 'غياب بدون عذر' : 'تأخير حضور') : 'انضباط وعمل إضافي',
      notes: 'ترحيل تلقائي من سجل الحضور (${log['id']})',
    );
    log['adjustmentApplied'] = true;
    log['linkedAction'] = 'تم الترحيل إلى كشف المرتبات (${amt.toStringAsFixed(0)} ر.س)';
    notifyListeners();
  }

  void addLeavePolicy({
    required String title,
    required int daysAllowed,
    required int minNoticeDays,
    required bool carryOverAllowed,
    required String description,
  }) {
    final clean = title.trim();
    if (clean.isEmpty) throw Exception('يرجى إدخال اسم سياسة الإجازة');
    _leavePolicies.add({
      'id': UniqueIdGenerator.next('POL'),
      'title': clean,
      'daysAllowed': daysAllowed.clamp(1, 365),
      'payPercentage': clean.contains('بدون راتب') ? 0 : 100,
      'carryOverAllowed': carryOverAllowed,
      'maxCarryOver': carryOverAllowed ? 15 : 0,
      'minNoticeDays': minNoticeDays.clamp(0, 90),
      'iconKey': 'policy',
      'colorHex': 0xFF0F6224,
      'description': description.trim().isEmpty ? 'سياسة إجازة إدارية مضافة للنظام.' : description.trim(),
    });
    notifyListeners();
  }

  void submitLeaveRequest({
    required String empId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required int totalDays,
    required String substituteEmp,
    required String reason,
  }) {
    final emp = _hrEmployees.where((e) => e['id'] == empId).firstOrNull;
    if (emp == null) throw Exception('الموظف غير موجود');
    if (totalDays <= 0) throw Exception('عدد الأيام يجب أن يكون أكبر من صفر');
    final reqStart = DateTime.tryParse(startDate);
    final reqEnd = DateTime.tryParse(endDate);
    if (reqStart != null && reqEnd != null) {
      if (reqEnd.isBefore(reqStart)) {
        throw Exception('تاريخ نهاية الإجازة يجب أن يكون بعد تاريخ البداية');
      }
      final hasOverlap = _leaveRequests.any((r) {
        if (r['empId'] != empId) return false;
        final st = r['status']?.toString() ?? '';
        if (st == 'مرفوض' || st == 'ملغي') return false;
        final exStart = DateTime.tryParse(r['startDate']?.toString() ?? '');
        final exEnd = DateTime.tryParse(r['endDate']?.toString() ?? '');
        if (exStart == null || exEnd == null) return false;
        return !reqEnd.isBefore(exStart) && !reqStart.isAfter(exEnd);
      });
      if (hasOverlap) {
        throw Exception('يوجد طلب إجازة متداخل مع نفس الفترة لهذا الموظف');
      }
    }
    _leaveRequests.insert(0, {
      'id': UniqueIdGenerator.next('REQ'),
      'empId': emp['id'],
      'empName': emp['name'],
      'role': emp['role'],
      'branch': emp['branch'],
      'leaveType': leaveType,
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      'remainingBalanceBefore': SafeCast.toInt(emp['remainingDays']),
      'substituteEmp': substituteEmp,
      'reason': reason.trim().isEmpty ? 'إجازة رسمية مقدمة حسب النظام' : reason.trim(),
      'status': 'بانتظار الاعتماد',
      'requestDate': SafeCast.formatDate(DateTime.now()),
      'approverNote': '',
      'linkedDeductionBonus': leaveType == 'إجازة بدون راتب' ? 'خصم إجازة غير مدفوعة' : null,
    });
    notifyListeners();
  }

  void processLeaveRequest({
    required String reqId,
    required bool approve,
    required String approverNote,
    bool addAdjustment = false,
    String adjustmentType = '',
    double adjustmentAmount = 0.0,
  }) {
    final idx = _leaveRequests.indexWhere((r) => r['id'] == reqId);
    if (idx == -1) return;
    final req = _leaveRequests[idx];
    if (req['status'] != 'بانتظار الاعتماد') {
      throw Exception('تم البت في هذا الطلب مسبقاً (${req['status']})');
    }

    if (approve) {
      final empId = req['empId']?.toString() ?? '';
      final days = SafeCast.toInt(req['totalDays'], 1);
      final leaveType = req['leaveType']?.toString() ?? '';
      final eIdx = _hrEmployees.indexWhere((e) => e['id'] == empId);
      bool isActiveToday = false;
      if (eIdx != -1) {
        final emp = _hrEmployees[eIdx];
        if (leaveType.contains('سنوية')) {
          final rem = SafeCast.toInt(emp['remainingDays']);
          final deducted = days.clamp(0, rem);
          emp['remainingDays'] = (rem - deducted).clamp(0, 365);
          emp['usedDays'] = SafeCast.toInt(emp['usedDays']) + deducted;
        }
        final startDt = DateTime.tryParse(req['startDate']?.toString() ?? '');
        final endDt = DateTime.tryParse(req['endDate']?.toString() ?? '');
        final now = DateTime.now();
        final todayOnly = DateTime(now.year, now.month, now.day);
        isActiveToday = startDt == null
            ? true
            : (!todayOnly.isBefore(DateTime(startDt.year, startDt.month, startDt.day)) &&
                (endDt == null || !todayOnly.isAfter(DateTime(endDt.year, endDt.month, endDt.day))));
        if (isActiveToday) {
          emp['status'] = 'في إجازة';
        }
      }
      if (isActiveToday) {
        final todayStr = SafeCast.formatDate(DateTime.now());
        final alreadyLogged = _attendanceLogs.any(
          (l) => l['empId'] == empId && l['date'] == todayStr && l['status'] == 'في إجازة',
        );
        if (!alreadyLogged) {
          _attendanceLogs.insert(0, {
            'id': UniqueIdGenerator.next('ATT'),
            'date': todayStr,
            'empId': empId,
            'empName': req['empName'],
            'role': req['role'],
            'branch': req['branch'],
            'checkIn': '--:--',
            'checkOut': '--:--',
            'workHours': '0 ساعة',
            'overtime': '0 ساعة',
            'delay': '0 دقيقة',
            'status': 'في إجازة',
            'notes': '$leaveType معتمدة (${req['id']})',
            'linkedAction': 'مرتبط برصيد الإجازات المعتمد',
            'adjustmentApplied': addAdjustment && adjustmentAmount > 0,
          });
        }
      }

      if (addAdjustment && adjustmentAmount > 0) {
        final isBonus = !adjustmentType.contains('خصم');
        applyHrAdjustment(
          empName: (req['empName'] ?? '').toString(),
          isBonus: isBonus,
          amount: adjustmentAmount,
          category: adjustmentType,
          notes: 'ترحيل تلقائي من طلب الإجازة ${req['id']} ($leaveType)',
        );
        req['linkedDeductionBonus'] = '$adjustmentType (${adjustmentAmount.toStringAsFixed(0)} ر.س)';
      }
    }

    req['status'] = approve ? 'معتمدة' : 'مرفوضة';
    req['approverNote'] = approverNote.trim().isEmpty
        ? (approve ? 'تم الاعتماد حسب النظام' : 'تم الرفض بواسطة الإدارة')
        : approverNote.trim();
    notifyListeners();
  }

  /// صرف رواتب الموارد البشرية مع التحقق من الرصيد وتحديث الخزينة/البنك قبل تغيير الحالة
  List<Map<String, dynamic>> settleHrPayroll({
    required String accountUsed,
    String? onlyEmpId,
    String? onlyBranch,
    String? periodName,
  }) {
    final cleanPeriod = (periodName ?? 'الشهر الحالي').trim();
    final pending = _hrPayrollItems.where((item) {
      if (onlyEmpId != null && item['empId'] != onlyEmpId) return false;
      if (onlyBranch != null && onlyBranch != 'الكل' && item['branch'] != onlyBranch) return false;
      final paidPeriods = (item['paidPeriods'] as List?)?.map((e) => e.toString()).toList() ?? const [];
      if (paidPeriods.isNotEmpty) {
        return !paidPeriods.contains(cleanPeriod);
      }
      // توافق مع الحالة الأولية بدون paidPeriods (السجل التجريبي المصروف مسبقاً يخص فترة أغسطس 2026)
      if (item['status'] != 'تم الصرف') return true;
      final lastPaid = (item['lastPaidPeriod'] ?? 'أغسطس 2026').toString().trim();
      return lastPaid.isNotEmpty && lastPaid != cleanPeriod;
    }).toList();

    if (pending.isEmpty) {
      throw Exception('جميع الرواتب المحددة لفترة $cleanPeriod مصروفة مسبقاً');
    }

    final totalNet = SafeCast.roundMoney(
      pending.fold<double>(0.0, (s, e) => s + SafeCast.toDouble(e['netSalary'])),
    );
    if (totalNet <= 0) {
      throw Exception('إجمالي صافي الرواتب غير صالح للصرف');
    }

    addExpense(
      statement: onlyEmpId != null
          ? 'صرف راتب ${pending.first['empName']} ($cleanPeriod)'
          : 'صرف مسير رواتب (${pending.length} موظفين) - $cleanPeriod',
      category: 'رواتب',
      amount: totalNet,
      date: SafeCast.formatDate(DateTime.now()),
      branch: (onlyBranch != null && onlyBranch != 'الكل')
          ? onlyBranch
          : ClinicIdentity.mainBranchName,
      paymentMethod: accountUsed.contains('خزينة') ? 'خزينة' : 'تحويل بنكي',
      accountUsed: accountUsed,
      notes: 'صرف مسير رواتب من الموارد البشرية',
    );

    final nowStr = SafeCast.formatDate(DateTime.now());
    final posted = <Map<String, dynamic>>[];
    for (final item in pending) {
      final paidList = List<String>.from((item['paidPeriods'] as List?)?.map((e) => e.toString()) ?? const []);
      if (!paidList.contains(cleanPeriod)) paidList.add(cleanPeriod);
      item['paidPeriods'] = paidList;
      item['lastPaidPeriod'] = cleanPeriod;
      item['status'] = 'تم الصرف';
      item['paymentDate'] = nowStr;
      posted.add(Map<String, dynamic>.from(item));
    }
    notifyListeners();
    return posted;
  }

  Map<String, dynamic> _toJson() => {
    'treasuries': _treasuries,
    'bankAccounts': _bankAccounts,
    'expenses': _expenses,
    'vouchersHistory': _vouchersHistory,
    'supplierTransactions': _supplierTransactions,
    'payrollItems': _payrollItems,
    'hrPayrollItems': _hrPayrollItems,
    'hrAdjustmentsLedger': _hrAdjustmentsLedger,
    'jobRoles': _jobRoles,
    'hrEmployees': _hrEmployees,
    'attendanceLogs': _attendanceLogs,
    'leavePolicies': _leavePolicies,
    'leaveRequests': _leaveRequests,
  };

  void saveWorkspace() => AppStorageService.instance.scheduleSave(_storageKey, _toJson);
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;
    _restoreList(_treasuries, saved['treasuries']);
    _restoreList(_bankAccounts, saved['bankAccounts']);
    _restoreList(_expenses, saved['expenses']);
    _restoreList(_vouchersHistory, saved['vouchersHistory']);
    _restoreList(_supplierTransactions, saved['supplierTransactions']);
    _restoreList(_payrollItems, saved['payrollItems']);
    _restoreList(_hrPayrollItems, saved['hrPayrollItems']);
    _restoreList(_hrAdjustmentsLedger, saved['hrAdjustmentsLedger']);
    _restoreList(_jobRoles, saved['jobRoles']);
    _restoreList(_hrEmployees, saved['hrEmployees']);
    _restoreList(_attendanceLogs, saved['attendanceLogs']);
    _restoreList(_leavePolicies, saved['leavePolicies']);
    _restoreList(_leaveRequests, saved['leaveRequests']);
  }

  void _restoreList(List<Map<String, dynamic>> target, dynamic raw) {
    if (raw is List) {
      target
        ..clear()
        ..addAll(raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)));
    }
  }
}
