import 'package:flutter/material.dart';

class FinancialProvider with ChangeNotifier {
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
    final newId = 'EXP-2026-${(_expenses.length + 1).toString().padLeft(3, '0')}';
    _expenses.insert(0, {
      'id': newId,
      'date': date,
      'statement': statement,
      'category': category,
      'branch': branch,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'accountUsed': accountUsed,
      'supplier': supplier,
      'notes': notes,
      'hasAttachment': false,
    });

    // Deduct from matching treasury or bank account
    final trIdx = _treasuries.indexWhere((t) => t['name'] == accountUsed);
    if (trIdx != -1) {
      _treasuries[trIdx]['currentBalance'] = (_treasuries[trIdx]['currentBalance'] as double) - amount;
      _treasuries[trIdx]['totalPayments'] = (_treasuries[trIdx]['totalPayments'] as double) + amount;
    } else {
      final bkIdx = _bankAccounts.indexWhere((b) => b['name'] == accountUsed);
      if (bkIdx != -1) {
        _bankAccounts[bkIdx]['currentBalance'] = (_bankAccounts[bkIdx]['currentBalance'] as double) - amount;
        _bankAccounts[bkIdx]['totalPayments'] = (_bankAccounts[bkIdx]['totalPayments'] as double) + amount;
      }
    }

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
    final newId = 'VOU-${(_vouchersHistory.length + 100)}';
    final nowStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': 'سند قبض',
      'account': account,
      'amount': amount,
      'date': nowStr,
      'party': party,
      'notes': notes,
    });

    final trIdx = _treasuries.indexWhere((t) => t['name'] == account);
    if (trIdx != -1) {
      _treasuries[trIdx]['currentBalance'] = (_treasuries[trIdx]['currentBalance'] as double) + amount;
      _treasuries[trIdx]['totalReceipts'] = (_treasuries[trIdx]['totalReceipts'] as double) + amount;
    } else {
      final bkIdx = _bankAccounts.indexWhere((b) => b['name'] == account);
      if (bkIdx != -1) {
        _bankAccounts[bkIdx]['currentBalance'] = (_bankAccounts[bkIdx]['currentBalance'] as double) + amount;
        _bankAccounts[bkIdx]['totalReceipts'] = (_bankAccounts[bkIdx]['totalReceipts'] as double) + amount;
      }
    }

    notifyListeners();
  }

  void addPaymentVoucher({
    required String account,
    required double amount,
    required String party,
    required String notes,
  }) {
    final newId = 'VOU-${(_vouchersHistory.length + 100)}';
    final nowStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': 'سند صرف',
      'account': account,
      'amount': amount,
      'date': nowStr,
      'party': party,
      'notes': notes,
    });

    final trIdx = _treasuries.indexWhere((t) => t['name'] == account);
    if (trIdx != -1) {
      _treasuries[trIdx]['currentBalance'] = (_treasuries[trIdx]['currentBalance'] as double) - amount;
      _treasuries[trIdx]['totalPayments'] = (_treasuries[trIdx]['totalPayments'] as double) + amount;
    } else {
      final bkIdx = _bankAccounts.indexWhere((b) => b['name'] == account);
      if (bkIdx != -1) {
        _bankAccounts[bkIdx]['currentBalance'] = (_bankAccounts[bkIdx]['currentBalance'] as double) - amount;
        _bankAccounts[bkIdx]['totalPayments'] = (_bankAccounts[bkIdx]['totalPayments'] as double) + amount;
      }
    }

    notifyListeners();
  }

  void executeFinancialTransfer({
    required String fromAccount,
    required String toAccount,
    required double amount,
    required String transferType,
    required String notes,
  }) {
    final newId = 'TRF-${(_vouchersHistory.length + 500)}';
    final nowStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    _vouchersHistory.insert(0, {
      'id': newId,
      'type': transferType,
      'account': '$fromAccount ⬅️ $toAccount',
      'amount': amount,
      'date': nowStr,
      'party': 'تحويل داخلي بين الحسابات',
      'notes': notes,
    });

    // Deduct from source account
    final fromTr = _treasuries.indexWhere((t) => t['name'] == fromAccount);
    if (fromTr != -1) {
      _treasuries[fromTr]['currentBalance'] = (_treasuries[fromTr]['currentBalance'] as double) - amount;
    } else {
      final fromBk = _bankAccounts.indexWhere((b) => b['name'] == fromAccount);
      if (fromBk != -1) {
        _bankAccounts[fromBk]['currentBalance'] = (_bankAccounts[fromBk]['currentBalance'] as double) - amount;
      }
    }

    // Add to target account
    final toTr = _treasuries.indexWhere((t) => t['name'] == toAccount);
    if (toTr != -1) {
      _treasuries[toTr]['currentBalance'] = (_treasuries[toTr]['currentBalance'] as double) + amount;
    } else {
      final toBk = _bankAccounts.indexWhere((b) => b['name'] == toAccount);
      if (toBk != -1) {
        _bankAccounts[toBk]['currentBalance'] = (_bankAccounts[toBk]['currentBalance'] as double) + amount;
      }
    }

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
    if (idx != -1) {
      final net = (_payrollItems[idx]['netSalary'] as num).toDouble();
      _payrollItems[idx]['paidAmount'] = net;
      _payrollItems[idx]['remaining'] = 0.0;
      _payrollItems[idx]['status'] = 'تم الاعتماد وإنشاء القيد';

      // Create expense entry
      addExpense(
        statement: 'صرف راتب ${_payrollItems[idx]['name']}',
        category: 'رواتب',
        amount: net,
        date: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
        branch: 'الفرع الرئيسي',
        paymentMethod: accountUsed.contains('خزينة') ? 'خزينة' : 'تحويل بنكي',
        accountUsed: accountUsed,
        notes: 'قيد محاسبي تلقائي ناتج عن اعتماد مسير الرواتب الشهرية',
      );

      notifyListeners();
    }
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

    final salariesExp = _expenses.where((e) => e['category'] == 'رواتب').fold(0.0, (s, e) => s + (e['amount'] as num).toDouble()) + 32200.0;
    final rentExp = _expenses.where((e) => e['category'] == 'إيجارات').fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());
    final utilitiesExp = _expenses.where((e) => e['category'] == 'كهرباء ومياه').fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());
    final maintenanceExp = _expenses.where((e) => e['category'] == 'صيانة').fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());
    final marketingExp = _expenses.where((e) => e['category'] == 'تسويق').fold(0.0, (s, e) => s + (e['amount'] as num).toDouble());
    const internetExp = 1400.0;
    const adminExp = 3200.0;
    const otherExp = 1800.0;

    final totalOperatingExpenses = salariesExp + rentExp + utilitiesExp + maintenanceExp + marketingExp + internetExp + adminExp + otherExp;
    final operatingProfit = grossProfit - totalOperatingExpenses;
    const taxRate = 0.15;
    final taxAmount = (operatingProfit * taxRate).clamp(0.0, double.infinity);
    final netProfitAfterTax = operatingProfit - taxAmount;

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
      'totalOperatingExpenses': totalOperatingExpenses,
      'operatingProfit': operatingProfit,
      'taxAmount': taxAmount,
      'netProfitAfterTax': netProfitAfterTax,
    };
  }

  // Balance Sheet Data
  Map<String, dynamic> get balanceSheetData {
    final cashTreasury = totalTreasuryBalance;
    final cashBanks = totalBankBalance;
    const receivables = 45000.0; // العملاء
    const inventory = 125000.0; // المخزون
    const otherCurrentAssets = 12000.0;
    final totalCurrentAssets = cashTreasury + cashBanks + receivables + inventory + otherCurrentAssets;

    const fixedEquipment = 180000.0; // أجهزة
    const fixedFurniture = 45000.0; // أثاث
    const fixedVehicles = 95000.0; // سيارات
    const fixedMedicalDevices = 340000.0; // أجهزة طبية
    const fixedComputers = 35000.0; // كمبيوترات
    const totalFixedAssets = fixedEquipment + fixedFurniture + fixedVehicles + fixedMedicalDevices + fixedComputers;

    final totalAssets = totalCurrentAssets + totalFixedAssets;

    final suppliersPayable = totalSupplierPayables; // الموردين
    const salariesPayable = 26600.0; // رواتب مستحقة
    const expensesPayable = 8500.0; // مصروفات مستحقة
    const loansPayable = 120000.0; // قروض
    const otherLiabilities = 15000.0;
    final totalLiabilities = suppliersPayable + salariesPayable + expensesPayable + loansPayable + otherLiabilities;

    const capital = 600000.0; // رأس المال
    const retainedEarnings = 150000.0; // الأرباح المحتجزة
    final periodProfit = (incomeStatementData['netProfitAfterTax'] as num).toDouble();
    final totalEquity = capital + retainedEarnings + periodProfit;

    final totalLiabilitiesAndEquity = totalLiabilities + totalEquity;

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
      'isBalanced': (totalAssets - totalLiabilitiesAndEquity).abs() < 1.0,
    };
  }

  // Cash Flow Statement Data
  Map<String, dynamic> get cashFlowData {
    const clientReceipts = 345000.0;
    const supplierPayments = -115000.0;
    const salariesPayments = -42000.0;
    const rentPayments = -15000.0;
    const operatingExpensesPayments = -12500.0;
    const operatingCashFlow = clientReceipts + supplierPayments + salariesPayments + rentPayments + operatingExpensesPayments;

    const purchaseEquipment = -25000.0;
    const purchaseMedicalDevices = -35000.0;
    const saleOfAssets = 10000.0;
    const investingCashFlow = purchaseEquipment + purchaseMedicalDevices + saleOfAssets;

    const capitalAddition = 0.0;
    const newLoans = 50000.0;
    const loanRepayment = -20000.0;
    const dividendsPaid = -30000.0;
    const financingCashFlow = capitalAddition + newLoans + loanRepayment + dividendsPaid;

    final netCashChange = operatingCashFlow + investingCashFlow + financingCashFlow;
    const startPeriodCash = 538100.0;
    final endPeriodCash = startPeriodCash + netCashChange;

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
}
