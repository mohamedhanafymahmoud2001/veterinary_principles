import 'package:flutter/material.dart';
import '../models/accounting_models.dart';
import '../services/app_storage_service.dart';

/// مزود المحاسبة التحليلية (Analytic Accounting Provider)
/// يدير الخطط التحليلية، الحسابات التحليلية، والسطور التحليلية
class AnalyticProvider extends ChangeNotifier {
  static const String _storageKey = 'analytic';

  AnalyticProvider() {
    _restore();
  }
  final List<AnalyticPlan> _analyticPlans = [
    AnalyticPlan(
      id: 'AP-01',
      code: 'ANL-CC',
      nameAr: 'مراكز التكلفة',
      nameEn: 'Cost Centers',
      defaultApplicability: AnalyticApplicability.always,
      color: 0xFF0F6224,
    ),
    AnalyticPlan(
      id: 'AP-02',
      code: 'ANL-PROJ',
      nameAr: 'المشاريع',
      nameEn: 'Projects',
      defaultApplicability: AnalyticApplicability.optional,
      color: 0xFF1E88E5,
    ),
    AnalyticPlan(
      id: 'AP-03',
      code: 'ANL-DEPT',
      nameAr: 'الأقسام',
      nameEn: 'Departments',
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
    ),
    AnalyticAccount(
      id: 'AA-02',
      planId: 'AP-01',
      code: 'CC-CLINIC',
      nameAr: 'العيادات البيطرية',
      nameEn: 'Veterinary Clinics',
      color: 0xFF1E88E5,
    ),
    AnalyticAccount(
      id: 'AA-03',
      planId: 'AP-01',
      code: 'CC-PHARM',
      nameAr: 'الصيدلية',
      nameEn: 'Pharmacy',
      color: 0xFF43A047,
    ),
    AnalyticAccount(
      id: 'AA-04',
      planId: 'AP-01',
      code: 'CC-LAB',
      nameAr: 'المختبر',
      nameEn: 'Laboratory',
      color: 0xFFFFB300,
    ),
    AnalyticAccount(
      id: 'AA-05',
      planId: 'AP-02',
      code: 'PRJ-MOBILE',
      nameAr: 'مشروع العيادة المتنقلة',
      nameEn: 'Mobile Clinic Project',
      color: 0xFF8E24AA,
    ),
    AnalyticAccount(
      id: 'AA-06',
      planId: 'AP-03',
      code: 'DEPT-HR',
      nameAr: 'الموارد البشرية',
      nameEn: 'Human Resources',
      color: 0xFFE53935,
    ),
  ];

  final List<AnalyticLine> _analyticLines = [];

  // Getters
  List<AnalyticPlan> get analyticPlans => List.unmodifiable(_analyticPlans);
  List<AnalyticAccount> get analyticAccounts => List.unmodifiable(_analyticAccounts);
  List<AnalyticLine> get analyticLines => List.unmodifiable(_analyticLines);

  void saveWorkspace() => _persist();
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;
    final plans = saved['plans'];
    if (plans is List) {
      _analyticPlans
        ..clear()
        ..addAll(plans.whereType<Map>().map((m) => AnalyticPlan(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              type: AnalyticPlanType.values.firstWhere(
                (v) => v.name == m['type'],
                orElse: () => AnalyticPlanType.custom,
              ),
              defaultApplicability: AnalyticApplicability.values.firstWhere(
                (v) => v.name == m['defaultApplicability'],
                orElse: () => AnalyticApplicability.optional,
              ),
              description: m['description']?.toString(),
              color: m['color'] is num ? (m['color'] as num).toInt() : int.tryParse('${m['color']}'),
              isActive: m['isActive'] != false,
            )));
    }
    final accs = saved['accounts'];
    if (accs is List) {
      _analyticAccounts
        ..clear()
        ..addAll(accs.whereType<Map>().map((m) => AnalyticAccount(
              id: m['id']?.toString() ?? '',
              planId: m['planId']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              parentId: m['parentId']?.toString(),
              level: (m['level'] as num?)?.toInt() ?? 1,
              isGroup: m['isGroup'] == true,
              isActive: m['isActive'] != false,
              color: m['color'],
              budgetedAmount: (m['budgetedAmount'] as num?)?.toDouble() ?? 0.0,
              actualAmount: (m['actualAmount'] as num?)?.toDouble() ?? 0.0,
              committedAmount: (m['committedAmount'] as num?)?.toDouble() ?? 0.0,
              veterinaryCaseId: m['veterinaryCaseId']?.toString(),
              employeeId: m['employeeId']?.toString(),
              departmentId: m['departmentId']?.toString(),
              customerId: m['customerId']?.toString(),
            )));
    }
    final lines = saved['lines'];
    if (lines is List) {
      _analyticLines
        ..clear()
        ..addAll(lines.whereType<Map>().map((m) => AnalyticLine(
              id: m['id']?.toString() ?? '',
              analyticAccountId: m['analyticAccountId']?.toString() ?? '',
              analyticAccountCode: m['analyticAccountCode']?.toString() ?? '',
              analyticAccountName: m['analyticAccountName']?.toString() ?? '',
              journalEntryId: m['journalEntryId']?.toString() ?? '',
              journalEntryNumber: m['journalEntryNumber']?.toString() ?? '',
              date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
              amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
              currencyCode: m['currencyCode']?.toString() ?? 'SAR',
              description: m['description']?.toString() ?? '',
              branch: m['branch']?.toString() ?? '',
              costCenterId: m['costCenterId']?.toString(),
              veterinaryCaseId: m['veterinaryCaseId']?.toString(),
              employeeId: m['employeeId']?.toString(),
            )));
    }
  }

  void _persist() {
    AppStorageService.instance.scheduleSave(_storageKey, () => {
      'plans': _analyticPlans
          .map((p) => {
                'id': p.id,
                'code': p.code,
                'nameAr': p.nameAr,
                'nameEn': p.nameEn,
                'type': p.type.name,
                'defaultApplicability': p.defaultApplicability.name,
                'description': p.description,
                'color': p.color is num ? p.color : int.tryParse('${p.color}'),
                'isActive': p.isActive,
              })
          .toList(),
      'accounts': _analyticAccounts.map((a) => a.toJson()).toList(),
      'lines': _analyticLines.map((l) => l.toJson()).toList(),
    });
  }

  // Analytic Plans
  void addAnalyticPlan(AnalyticPlan plan) {
    final upperCode = plan.code.trim().toUpperCase();
    if (_analyticPlans.any((p) => p.code.trim().toUpperCase() == upperCode)) {
      throw Exception('رمز الخطة التحليلية ($upperCode) موجود مسبقاً');
    }
    _analyticPlans.add(plan);
    _persist();
    notifyListeners();
  }

  void updateAnalyticPlan(AnalyticPlan plan) {
    final idx = _analyticPlans.indexWhere((p) => p.id == plan.id);
    if (idx != -1) {
      _analyticPlans[idx] = plan;
      _persist();
      notifyListeners();
    }
  }

  void deleteAnalyticPlan(String planId) {
    final accountIds = _analyticAccounts
        .where((a) => a.planId == planId)
        .map((a) => a.id)
        .toSet();
    _analyticPlans.removeWhere((p) => p.id == planId);
    _analyticAccounts.removeWhere((a) => a.planId == planId);
    _analyticLines.removeWhere((l) => accountIds.contains(l.analyticAccountId));
    _persist();
    notifyListeners();
  }

  AnalyticPlan? getAnalyticPlan(String id) {
    for (final p in _analyticPlans) {
      if (p.id == id) return p;
    }
    return null;
  }

  // Analytic Accounts
  void addAnalyticAccount(AnalyticAccount account) {
    final upperCode = account.code.trim().toUpperCase();
    if (_analyticAccounts.any((a) => a.code.trim().toUpperCase() == upperCode)) {
      throw Exception('رمز الحساب التحليلي ($upperCode) موجود مسبقاً');
    }
    if (account.parentId != null && account.parentId == account.id) {
      throw Exception('لا يمكن ربط الحساب التحليلي بنفسه');
    }
    _analyticAccounts.add(account);
    _persist();
    notifyListeners();
  }

  void updateAnalyticAccount(AnalyticAccount account) {
    if (account.parentId != null && account.parentId == account.id) {
      throw Exception('لا يمكن ربط الحساب التحليلي بنفسه');
    }
    final idx = _analyticAccounts.indexWhere((a) => a.id == account.id);
    if (idx != -1) {
      _analyticAccounts[idx] = account;
      _persist();
      notifyListeners();
    }
  }

  void deleteAnalyticAccount(String accountId) {
    _analyticAccounts.removeWhere((a) => a.id == accountId || a.parentId == accountId);
    _analyticLines.removeWhere((l) => l.analyticAccountId == accountId);
    _persist();
    notifyListeners();
  }

  List<AnalyticAccount> getAccountsByPlan(String planId) {
    return _analyticAccounts.where((a) => a.planId == planId).toList();
  }

  AnalyticAccount? getAnalyticAccount(String id) {
    for (final a in _analyticAccounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  // Analytic Lines
  void addAnalyticLine(AnalyticLine line) {
    _analyticLines.add(line);
    _syncActualForAccount(line.analyticAccountId, line.amount);
    _persist();
    notifyListeners();
  }

  void addAnalyticLines(List<AnalyticLine> lines) {
    _analyticLines.addAll(lines);
    for (final line in lines) {
      _syncActualForAccount(line.analyticAccountId, line.amount);
    }
    _persist();
    notifyListeners();
  }

  void _syncActualForAccount(String analyticAccountId, double delta) {
    final idx = _analyticAccounts.indexWhere((a) => a.id == analyticAccountId);
    if (idx == -1) return;
    _analyticAccounts[idx].actualAmount += delta;
  }

  List<AnalyticLine> getLinesByAccount(String analyticAccountId) {
    return _analyticLines.where((l) => l.analyticAccountId == analyticAccountId).toList();
  }

  List<AnalyticLine> getLinesByJournalEntry(String journalEntryId) {
    return _analyticLines.where((l) => l.journalEntryId == journalEntryId).toList();
  }

  List<AnalyticLine> getLinesByPlan(String planId) {
    final accountIds = _analyticAccounts
        .where((a) => a.planId == planId)
        .map((a) => a.id)
        .toSet();
    return _analyticLines.where((l) => accountIds.contains(l.analyticAccountId)).toList();
  }

  Map<String, dynamic> getAnalyticDistribution(String journalEntryId, {bool isEnglish = false}) {
    final lines = getLinesByJournalEntry(journalEntryId);
    final Map<String, double> distribution = {};

    for (var line in lines) {
      final account = getAnalyticAccount(line.analyticAccountId);
      final label = account != null
          ? (isEnglish && account.nameEn.isNotEmpty ? account.nameEn : account.nameAr)
          : line.analyticAccountId;
      distribution[label] = (distribution[label] ?? 0) + line.amount;
    }

    return {
      'totalLines': lines.length,
      'totalAmount': lines.fold(0.0, (sum, l) => sum + l.amount),
      'distribution': distribution,
    };
  }
}
