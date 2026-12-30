import 'package:flutter/material.dart';
import '../models/accounting_models.dart';
import '../services/app_storage_service.dart';

/// مزود العملات وأسعار الصرف (Currency & Exchange Rate Provider)
class CurrencyProvider extends ChangeNotifier {
  static const String _storageKey = 'currency';

  CurrencyProvider() {
    _restore();
  }
  final List<Currency> _currencies = [
    Currency(
      id: 'CUR-SAR',
      code: 'SAR',
      nameAr: 'ريال سعودي',
      nameEn: 'Saudi Riyal',
      symbol: 'ر.س',
      decimalPlaces: 2,
      isBaseCurrency: true,
      isActive: true,
    ),
    Currency(
      id: 'CUR-USD',
      code: 'USD',
      nameAr: 'دولار أمريكي',
      nameEn: 'US Dollar',
      symbol: '\$',
      decimalPlaces: 2,
      isBaseCurrency: false,
      isActive: true,
    ),
    Currency(
      id: 'CUR-EUR',
      code: 'EUR',
      nameAr: 'يورو',
      nameEn: 'Euro',
      symbol: '€',
      decimalPlaces: 2,
      isBaseCurrency: false,
      isActive: true,
    ),
    Currency(
      id: 'CUR-AED',
      code: 'AED',
      nameAr: 'درهم إماراتي',
      nameEn: 'UAE Dirham',
      symbol: 'د.إ',
      decimalPlaces: 2,
      isBaseCurrency: false,
      isActive: true,
    ),
  ];

  final List<ExchangeRate> _exchangeRates = [
    ExchangeRate(
      id: 'EXR-001',
      fromCurrencyCode: 'USD',
      toCurrencyCode: 'SAR',
      rate: 3.75,
      date: DateTime(2026, 8, 1),
      source: 'SAMA',
      createdBy: 'system',
    ),
    ExchangeRate(
      id: 'EXR-002',
      fromCurrencyCode: 'EUR',
      toCurrencyCode: 'SAR',
      rate: 4.10,
      date: DateTime(2026, 8, 1),
      source: 'SAMA',
      createdBy: 'system',
    ),
    ExchangeRate(
      id: 'EXR-003',
      fromCurrencyCode: 'AED',
      toCurrencyCode: 'SAR',
      rate: 1.02,
      date: DateTime(2026, 8, 1),
      source: 'SAMA',
      createdBy: 'system',
    ),
  ];

  // Getters
  List<Currency> get currencies => List.unmodifiable(_currencies);
  List<ExchangeRate> get exchangeRates => List.unmodifiable(_exchangeRates);

  Currency get baseCurrency => _currencies.firstWhere(
        (c) => c.isBaseCurrency,
        orElse: () => _currencies.isNotEmpty
            ? _currencies.first
            : Currency(
                id: 'CUR-SAR',
                code: 'SAR',
                nameAr: 'ريال سعودي',
                nameEn: 'Saudi Riyal',
                symbol: 'ر.س',
                decimalPlaces: 2,
                isBaseCurrency: true,
                isActive: true,
              ),
      );

  void saveWorkspace() => _persist();
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;
    final curs = saved['currencies'];
    if (curs is List) {
      _currencies
        ..clear()
        ..addAll(curs.whereType<Map>().map((m) => Currency(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              symbol: m['symbol']?.toString() ?? '',
              decimalPlaces: (m['decimalPlaces'] as num?)?.toInt() ?? 2,
              isBaseCurrency: m['isBaseCurrency'] == true,
              isActive: m['isActive'] != false,
            )));
    }
    final rates = saved['exchangeRates'];
    if (rates is List) {
      _exchangeRates
        ..clear()
        ..addAll(rates.whereType<Map>().map((m) => ExchangeRate(
              id: m['id']?.toString() ?? '',
              fromCurrencyCode: m['fromCurrencyCode']?.toString() ?? '',
              toCurrencyCode: m['toCurrencyCode']?.toString() ?? '',
              rate: (m['rate'] as num?)?.toDouble() ?? 1.0,
              date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
              source: m['source']?.toString() ?? 'Manual',
              createdBy: m['createdBy']?.toString() ?? 'system',
            )));
    }
  }

  void _persist() {
    AppStorageService.instance.scheduleSave(_storageKey, () => {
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
    });
  }

  // Currency operations
  void addCurrency(Currency currency) {
    if (_currencies.any((c) => c.code.toUpperCase() == currency.code.toUpperCase())) {
      throw Exception('رمز العملة ${currency.code} موجود مسبقاً');
    }
    if (currency.isBaseCurrency) {
      _unsetExistingBaseCurrency();
    }
    _currencies.add(currency);
    _persist();
    notifyListeners();
  }

  void _unsetExistingBaseCurrency({String? exceptId}) {
    for (int i = 0; i < _currencies.length; i++) {
      final c = _currencies[i];
      if (c.isBaseCurrency && c.id != exceptId) {
        _currencies[i] = Currency(
          id: c.id,
          code: c.code,
          nameAr: c.nameAr,
          nameEn: c.nameEn,
          symbol: c.symbol,
          decimalPlaces: c.decimalPlaces,
          isBaseCurrency: false,
          isActive: c.isActive,
        );
      }
    }
  }

  void updateCurrency(Currency currency) {
    final idx = _currencies.indexWhere((c) => c.id == currency.id);
    if (idx != -1) {
      if (currency.isBaseCurrency && !_currencies[idx].isBaseCurrency) {
        _unsetExistingBaseCurrency(exceptId: currency.id);
      }
      _currencies[idx] = currency;
      _persist();
      notifyListeners();
    }
  }

  void deleteCurrency(String currencyId) {
    final idx = _currencies.indexWhere((c) => c.id == currencyId);
    if (idx == -1) {
      throw Exception('العملة غير موجودة');
    }
    final currency = _currencies[idx];
    if (currency.isBaseCurrency) {
      throw Exception('لا يمكن حذف العملة الأساسية');
    }
    final currencyCode = currency.code;
    _currencies.removeAt(idx);
    _exchangeRates.removeWhere((r) => r.fromCurrencyCode == currencyCode || r.toCurrencyCode == currencyCode);
    _persist();
    notifyListeners();
  }

  Currency? getCurrency(String id) {
    for (final c in _currencies) {
      if (c.id == id) return c;
    }
    return null;
  }

  Currency? getCurrencyByCode(String code) {
    final upper = code.trim().toUpperCase();
    for (final c in _currencies) {
      if (c.code.toUpperCase() == upper) return c;
    }
    return null;
  }

  // Exchange Rate operations
  void addExchangeRate(ExchangeRate rate) {
    if (!rate.rate.isFinite || rate.rate <= 0) {
      throw Exception('سعر الصرف يجب أن يكون أكبر من الصفر');
    }
    _exchangeRates.add(rate);
    _persist();
    notifyListeners();
  }

  void updateExchangeRate(ExchangeRate rate) {
    if (!rate.rate.isFinite || rate.rate <= 0) {
      throw Exception('سعر الصرف يجب أن يكون أكبر من الصفر');
    }
    final idx = _exchangeRates.indexWhere((r) => r.id == rate.id);
    if (idx != -1) {
      _exchangeRates[idx] = rate;
      _persist();
      notifyListeners();
    }
  }

  void deleteExchangeRate(String rateId) {
    _exchangeRates.removeWhere((r) => r.id == rateId);
    _persist();
    notifyListeners();
  }

  List<ExchangeRate> getRatesForDate(DateTime date) {
    return _exchangeRates.where((r) =>
      r.date.year == date.year &&
      r.date.month == date.month &&
      r.date.day == date.day &&
      r.rate > 0
    ).toList();
  }

  ExchangeRate? getLatestRate(
    String fromCurrencyCode,
    String toCurrencyCode, {
    DateTime? date,
  }) {
    final cutoff = date == null
        ? null
        : DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    final rates = _exchangeRates
        .where((r) =>
            r.fromCurrencyCode.toUpperCase() == fromCurrencyCode.toUpperCase() &&
            r.toCurrencyCode.toUpperCase() == toCurrencyCode.toUpperCase() &&
            r.rate > 0 &&
            r.rate.isFinite &&
            (cutoff == null || !r.date.isAfter(cutoff)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return rates.isNotEmpty ? rates.first : null;
  }

  double? _resolveRateToCurrency(String fromCode, String toCode, {DateTime? date}) {
    if (fromCode.toUpperCase() == toCode.toUpperCase()) return 1.0;
    final direct = getLatestRate(fromCode, toCode, date: date);
    if (direct != null) return direct.rate;
    final inverse = getLatestRate(toCode, fromCode, date: date);
    if (inverse != null && inverse.rate > 0) return 1.0 / inverse.rate;
    return null;
  }

  double convertAmount(double amount, String fromCurrencyCode, String toCurrencyCode, {DateTime? date}) {
    if (fromCurrencyCode.toUpperCase() == toCurrencyCode.toUpperCase()) return amount;

    final fromCurrency = getCurrencyByCode(fromCurrencyCode);
    final toCurrency = getCurrencyByCode(toCurrencyCode);

    if (fromCurrency == null || toCurrency == null) {
      throw Exception('عملة غير موجودة');
    }

    // Direct or inverse pair
    final directOrInverse = _resolveRateToCurrency(fromCurrencyCode, toCurrencyCode, date: date);
    if (directOrInverse != null) {
      return amount * directOrInverse;
    }

    // Through base currency supporting both direct and inverse legs (e.g. USD -> SAR -> EUR)
    final base = baseCurrency;
    if (fromCurrencyCode.toUpperCase() != base.code.toUpperCase() &&
        toCurrencyCode.toUpperCase() != base.code.toUpperCase()) {
      final fromToBase = _resolveRateToCurrency(fromCurrencyCode, base.code, date: date);
      final baseToTarget = _resolveRateToCurrency(base.code, toCurrencyCode, date: date);
      if (fromToBase != null && baseToTarget != null) {
        return amount * fromToBase * baseToTarget;
      }
    }

    throw Exception('لا يوجد سعر صرف متاح بين $fromCurrencyCode و $toCurrencyCode');
  }

  Map<String, double> getAllRatesAgainstBase({DateTime? date}) {
    final base = baseCurrency;
    final Map<String, double> rates = {base.code: 1.0};

    for (var currency in _currencies.where((c) => c.code != base.code && c.isActive)) {
      final resolved = _resolveRateToCurrency(currency.code, base.code, date: date);
      if (resolved != null) {
        rates[currency.code] = resolved;
      }
    }

    return rates;
  }
}