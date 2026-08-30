import 'package:flutter/material.dart';

class VeterinaryProvider with ChangeNotifier {
  // Animal Species List
  final List<String> _speciesList = ['إبل', 'ماعز', 'خراف', 'قطط'];

  List<String> get speciesList => List.unmodifiable(_speciesList);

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

  // Update Species
  void updateSpecies(String oldName, String newName) {
    final cleanedOld = oldName.trim();
    final cleanedNew = newName.trim();
    if (cleanedNew.isEmpty || cleanedOld == cleanedNew) return;

    final index = _speciesList.indexOf(cleanedOld);
    if (index != -1) {
      _speciesList[index] = cleanedNew;

      // Update associated diseases
      for (var disease in _diseasesList) {
        if (disease['species'] == cleanedOld) {
          disease['species'] = cleanedNew;
        }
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

  void addSupplier(String name, String company, String phone, String email) {
    final cleanedName = name.trim();
    if (cleanedName.isNotEmpty) {
      _suppliersList.add({
        'name': cleanedName,
        'company': company.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
      });
      notifyListeners();
    }
  }

  void updateSupplier(int index, String name, String company, String phone, String email) {
    final cleanedName = name.trim();
    if (index >= 0 && index < _suppliersList.length && cleanedName.isNotEmpty) {
      final oldName = _suppliersList[index]['name'] ?? '';
      _suppliersList[index] = {
        'name': cleanedName,
        'company': company.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
      };
      
      // Update supplier name in pharmacy products if it has changed
      if (oldName != cleanedName) {
        for (var product in _pharmacyProductsList) {
          if (product['supplier'] == oldName) {
            product['supplier'] = cleanedName;
          }
        }
      }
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
      'purchasePrice': 150.0,
      'sellingPrice': 170.0,
      'isActive': true,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'supplier': 'أحمد علي الحربي',
      'sku': 'LIP-ATV-20MG-30',
      'purchasePrice': 150.0,
      'sellingPrice': 170.0,
      'isActive': true,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'supplier': 'محمد خالد أبو السعود',
      'sku': 'LIP-ATV-20MG-30',
      'purchasePrice': 150.0,
      'sellingPrice': 170.0,
      'isActive': true,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'supplier': 'محمد خالد أبو السعود',
      'sku': 'LIP-ATV-20MG-30',
      'purchasePrice': 150.0,
      'sellingPrice': 170.0,
      'isActive': true,
    },
  ];

  List<Map<String, dynamic>> get pharmacyProductsList => List.unmodifiable(_pharmacyProductsList);

  void addPharmacyProduct(String name, String activeIngredients, String supplier, String sku, double purchasePrice, double sellingPrice, bool isActive) {
    final cleanedName = name.trim();
    if (cleanedName.isNotEmpty) {
      _pharmacyProductsList.add({
        'name': cleanedName,
        'activeIngredients': activeIngredients.trim(),
        'supplier': supplier.trim().isNotEmpty ? supplier.trim() : 'غير محدد',
        'sku': sku.trim().isNotEmpty ? sku.trim() : 'N/A',
        'purchasePrice': purchasePrice,
        'sellingPrice': sellingPrice,
        'isActive': isActive,
      });
      notifyListeners();
    }
  }

  void updatePharmacyProduct(int index, String name, String activeIngredients, String supplier, String sku, double purchasePrice, double sellingPrice, bool isActive) {
    final cleanedName = name.trim();
    if (index >= 0 && index < _pharmacyProductsList.length && cleanedName.isNotEmpty) {
      _pharmacyProductsList[index] = {
        'name': cleanedName,
        'activeIngredients': activeIngredients.trim(),
        'supplier': supplier.trim().isNotEmpty ? supplier.trim() : 'غير محدد',
        'sku': sku.trim().isNotEmpty ? sku.trim() : 'N/A',
        'purchasePrice': purchasePrice,
        'sellingPrice': sellingPrice,
        'isActive': isActive,
      };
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

  // ──────────────────────────────────────────────────────────────────────────
  // PHARMACY INVENTORY STATE
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pharmacyInventoryList = [
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 95,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 32,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 190,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 72,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 32,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 95,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 190,
      'reorderPoint': 150,
    },
    {
      'name': 'بانادول',
      'activeIngredients': 'باراسيتامول - الكافيين',
      'minStockLevel': 5,
      'unitDosage': '25 مللي جرام',
      'sku': 'LIP-ATV-20MG-30',
      'availableQty': 72,
      'reorderPoint': 150,
    },
  ];

  List<Map<String, dynamic>> get pharmacyInventoryList => List.unmodifiable(_pharmacyInventoryList);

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
      'branchName': 'مختبر المبادئ البيطري',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'status': 'معلق',
      'items': [
        {'id': 1, 'name': 'Amoxicillin', 'qty': 250, 'unit': 'وحدة', 'batchNo': '1291'},
        {'id': 2, 'name': 'Amoxicillin', 'qty': 250, 'unit': 'وحدة', 'batchNo': '1291'},
      ]
    },
    {
      'id': '1231-0981-1209-6710',
      'date': '2 - 8 - 2026',
      'branchName': 'مختبر المبادئ البيطري',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'status': 'معلق',
      'items': [
        {'id': 1, 'name': 'Panadol', 'qty': 150, 'unit': 'علبة', 'batchNo': '1292'},
        {'id': 2, 'name': 'Ibuprofen', 'qty': 100, 'unit': 'عبوة', 'batchNo': '1293'},
      ]
    },
    {
      'id': '1231-0981-1209-6711',
      'date': '2 - 8 - 2026',
      'branchName': 'مختبر المبادئ البيطري',
      'branchLocation': 'حفر الباطن - حي الصناعية',
      'branchPhone': '0593347161',
      'status': 'تم الصرف',
      'items': [
        {'id': 1, 'name': 'Penicillin', 'qty': 300, 'unit': 'حقنة', 'batchNo': '1294'},
      ]
    },
  ];

  List<Map<String, dynamic>> get supplyOrdersList => List.unmodifiable(_supplyOrdersList);

  void addSupplyOrder(String orderId, String branchName, String branchLocation, String branchPhone, List<Map<String, dynamic>> items) {
    _supplyOrdersList.insert(0, {
      'id': orderId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'branchName': branchName,
      'branchLocation': branchLocation,
      'branchPhone': branchPhone,
      'status': 'معلق',
      'items': items,
    });
    notifyListeners();
  }

  void dispatchSupplyOrder(String orderId) {
    final idx = _supplyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      _supplyOrdersList[idx]['status'] = 'تم الصرف';
      notifyListeners();
    }
  }

  void confirmSupplyOrderReceipt(String orderId) {
    final idx = _supplyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      _supplyOrdersList[idx]['status'] = 'تم الاستلام بالفرع';
      notifyListeners();
    }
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
          'name': 'بانادول 500 ملغ',
          'requestedQty': 500,
          'supplier': 'محمد خالد أبو السعود',
          'purchaseCost': 150.0,
          'sellingPrice': 170.0,
          'batchNo': '',
          'expiryDate': '',
        },
        {
          'name': 'أموكسيسيلين 250 ملغ',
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
      'notes': 'طلب شراء دوري لتغذية المستودع المركزي',
      'items': [
        {
          'name': 'إيبوبروفين بيطري',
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
      'notes': 'طلب مكتمل وتم إدراج الدفعات بالمخزن الرئيسي',
      'items': [
        {
          'name': 'فلاجيل 100 ملغ',
          'requestedQty': 200,
          'supplier': 'محمد خالد أبو السعود',
          'purchaseCost': 30.0,
          'sellingPrice': 45.0,
          'batchNo': 'BATCH-9812',
          'expiryDate': '15/12/2028',
        },
      ]
    },
  ];

  List<Map<String, dynamic>> get purchaseRequisitionsList => List.unmodifiable(_purchaseRequisitionsList);

  void addPurchaseRequisition(String notes, List<Map<String, dynamic>> items) {
    final newId = 'PR-2026-08${(_purchaseRequisitionsList.length + 1).toString().padLeft(2, '0')}';
    _purchaseRequisitionsList.insert(0, {
      'id': newId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'requestedBy': 'مسؤول المخزن الرئيسي',
      'status': 'بانتظار موافقة المدير',
      'notes': notes,
      'items': items,
    });
    notifyListeners();
  }

  void approvePurchaseRequisitionByManager(String requisitionId, List<Map<String, dynamic>> updatedItems) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      _purchaseRequisitionsList[idx]['items'] = updatedItems;
      _purchaseRequisitionsList[idx]['status'] = 'تم الاعتماد - تحويل للمحاسب';
      notifyListeners();
    }
  }

  void issuePurchaseOrderAccountant(String requisitionId) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      _purchaseRequisitionsList[idx]['status'] = 'تم إصدار أمر الشراء (PO)';
      notifyListeners();
    }
  }

  void receiveAndStockPurchaseShipment(String requisitionId, List<Map<String, dynamic>> finalStockedItems) {
    final idx = _purchaseRequisitionsList.indexWhere((r) => r['id'] == requisitionId);
    if (idx != -1) {
      _purchaseRequisitionsList[idx]['items'] = finalStockedItems;
      _purchaseRequisitionsList[idx]['status'] = 'تم استلام الشحنة وتدريجها';
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // MAIN WAREHOUSE INVENTORY STATE (مخزون المخزن الرئيسي)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _mainWarehouseInventoryList = [
    {
      'sku': 'MW-PAN-500',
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
      'expiryDate': '2026-09-10',
      'status': 'منخفض',
    },
    {
      'sku': 'MW-VET-VIT',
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
  ];

  List<Map<String, dynamic>> get mainWarehouseInventoryList => List.unmodifiable(_mainWarehouseInventoryList);

  void addMainWarehouseItem({
    required String name,
    required String category,
    required String activeIngredients,
    required String sku,
    required int mainQty,
    required int minStockLevel,
    required String unit,
    required double costPrice,
    required double sellingPrice,
    required String supplier,
    required String batchNo,
    required String expiryDate,
  }) {
    final status = mainQty <= 0
        ? 'غير متوفر'
        : mainQty < minStockLevel
            ? 'منخفض'
            : 'متوفر';

    _mainWarehouseInventoryList.insert(0, {
      'sku': sku.trim().isNotEmpty ? sku.trim() : 'MW-${DateTime.now().millisecondsSinceEpoch}',
      'name': name.trim(),
      'category': category,
      'activeIngredients': activeIngredients,
      'mainQty': mainQty,
      'minStockLevel': minStockLevel,
      'unit': unit,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'supplier': supplier,
      'batchNo': batchNo,
      'expiryDate': expiryDate,
      'status': status,
    });
    notifyListeners();
  }

  void updateMainWarehouseQty(int index, int newQty) {
    if (index >= 0 && index < _mainWarehouseInventoryList.length) {
      _mainWarehouseInventoryList[index]['mainQty'] = newQty;
      final minLevel = _mainWarehouseInventoryList[index]['minStockLevel'] as int? ?? 50;
      _mainWarehouseInventoryList[index]['status'] = newQty <= 0
          ? 'غير متوفر'
          : newQty < minLevel
              ? 'منخفض'
              : 'متوفر';
      notifyListeners();
    }
  }

  void transferStockToPharmacy(int mainWarehouseIndex, int qtyToTransfer) {
    if (mainWarehouseIndex >= 0 && mainWarehouseIndex < _mainWarehouseInventoryList.length) {
      final item = _mainWarehouseInventoryList[mainWarehouseIndex];
      final currentMainQty = item['mainQty'] as int;
      if (currentMainQty >= qtyToTransfer) {
        // Deduct from Main Warehouse
        item['mainQty'] = currentMainQty - qtyToTransfer;
        final minLevel = item['minStockLevel'] as int? ?? 50;
        item['status'] = item['mainQty'] <= 0
            ? 'غير متوفر'
            : item['mainQty'] < minLevel
                ? 'منخفض'
                : 'متوفر';

        // Add/Update in Pharmacy Inventory
        final pharmIdx = _pharmacyInventoryList.indexWhere((p) => p['name'] == item['name']);
        if (pharmIdx != -1) {
          _pharmacyInventoryList[pharmIdx]['availableQty'] =
              (_pharmacyInventoryList[pharmIdx]['availableQty'] as int) + qtyToTransfer;
        } else {
          _pharmacyInventoryList.add({
            'name': item['name'],
            'activeIngredients': item['activeIngredients'],
            'minStockLevel': item['minStockLevel'],
            'unitDosage': item['unit'],
            'sku': item['sku'],
            'availableQty': qtyToTransfer,
            'reorderPoint': item['minStockLevel'],
          });
        }
        notifyListeners();
      }
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PHARMACY PURCHASE ORDERS & DISPENSING STATE (طلبات الشراء في الصيدلية)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _pharmacyOrdersList = [
    {
      'id': '1231-0981-1209-6709',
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
        {'id': 1, 'name': 'مسكن آلام ريماديل 50 ملغ', 'qty': 2, 'unitPrice': 120.0, 'total': 240.0},
        {'id': 2, 'name': 'مرهم مطهر ومضاد للالتهاب', 'qty': 1, 'unitPrice': 85.0, 'total': 85.0},
      ],
      'grandTotal': 1481.0,
    },
    {
      'id': '1231-0981-1209-6710',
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
        {'id': 1, 'name': 'فيتامينات ومقويات للخيول', 'qty': 1, 'unitPrice': 250.0, 'total': 250.0},
      ],
      'grandTotal': 390.0,
    },
    {
      'id': 'DIR-2026-9901',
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
        {'id': 1, 'name': 'قطرة عيون ومطهر أذن للقطط', 'qty': 1, 'unitPrice': 60.0, 'total': 60.0},
        {'id': 2, 'name': 'أقراص طاردة للديدان', 'qty': 1, 'unitPrice': 45.0, 'total': 45.0},
      ],
      'grandTotal': 105.0,
    },
  ];

  List<Map<String, dynamic>> get pharmacyOrdersList => List.unmodifiable(_pharmacyOrdersList);

  void addDirectPharmacyOrder({
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required List<Map<String, dynamic>> medicines,
  }) {
    double total = 0;
    for (var m in medicines) {
      total += (m['total'] as num).toDouble();
    }

    final newId = 'DIR-2026-${(_pharmacyOrdersList.length + 1000)}';
    _pharmacyOrdersList.insert(0, {
      'id': newId,
      'date': '${DateTime.now().day} - ${DateTime.now().month} - ${DateTime.now().year}',
      'clientName': clientName,
      'phone': phone,
      'bookingNo': 'مباشر',
      'animalName': animalName,
      'gender': 'غير محدد',
      'species': species,
      'breed': 'غير محدد',
      'birthDate': '-',
      'age': '-',
      'weight': '-',
      'color': '-',
      'allergies': 'لا يوجد',
      'source': 'توجه المريض للصيدلية مباشرة',
      'status': 'قيد الانتظار',
      'vitals': [],
      'diagnosis': 'شراء مباشر من الصيدلية بدون حجز سابق.',
      'medicalOperations': [],
      'labTests': [],
      'prescribedMedicines': medicines,
      'grandTotal': total,
    });
    notifyListeners();
  }

  void dispensePharmacyOrder(String orderId) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      _pharmacyOrdersList[idx]['status'] = 'تم الصرف';
      notifyListeners();
    }
  }

  void cancelPharmacyOrder(String orderId) {
    final idx = _pharmacyOrdersList.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      _pharmacyOrdersList[idx]['status'] = 'ملغاة';
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // INVOICES & PAYMENT COLLECTION STATE (إدارة تحصيل الفواتير والخزينة)
  // ──────────────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _invoicesList = [
    {
      'id': 'INV-2026-1001',
      'date': '2026-08-27',
      'time': '09:30 AM',
      'clientName': 'عبدالرحمن بن سعد الشمري',
      'phone': '0551234567',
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
  ];

  List<Map<String, dynamic>> get invoicesList => List.unmodifiable(_invoicesList);

  // Financial Metrics & KPI Getters
  double get totalCollectedToday {
    double total = 0.0;
    final todayStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
    for (var inv in _invoicesList) {
      if (inv['paymentHistory'] != null) {
        for (var pay in (inv['paymentHistory'] as List)) {
          if ((pay['date'] as String).contains(todayStr) || pay['date'].toString().startsWith('2026-08-27')) {
            total += (pay['amount'] as num).toDouble();
          }
        }
      }
    }
    return total;
  }

  double get totalUnpaidAmount {
    double total = 0.0;
    for (var inv in _invoicesList) {
      if (inv['paymentStatus'] != 'ملغاة') {
        total += (inv['remainingAmount'] as num).toDouble();
      }
    }
    return total;
  }

  int get unpaidInvoicesCount {
    return _invoicesList.where((inv) => inv['paymentStatus'] == 'غير مدفوعة').length;
  }

  int get partialInvoicesCount {
    return _invoicesList.where((inv) => inv['paymentStatus'] == 'مدفوعة جزئياً').length;
  }

  double get totalVatCollectedToday {
    double total = 0.0;
    for (var inv in _invoicesList) {
      if (inv['paymentStatus'] == 'مدفوعة' || inv['paymentStatus'] == 'مدفوعة جزئياً') {
        total += (inv['taxAmount'] as num).toDouble();
      }
    }
    return total;
  }

  // Invoice Collection CRUD Actions
  void collectInvoicePayment(String invoiceId, double paymentAmount, String method, {String notes = ''}) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx != -1) {
      final inv = _invoicesList[idx];
      final currentPaid = (inv['paidAmount'] as num).toDouble();
      final grandTotal = (inv['grandTotal'] as num).toDouble();
      final newPaid = currentPaid + paymentAmount;
      final newRemaining = (grandTotal - newPaid).clamp(0.0, grandTotal);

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

      final receiptNo = 'REC-${(8800 + _invoicesList.length + (inv['paymentHistory'] as List).length)}';
      final nowStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')} ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}';

      (inv['paymentHistory'] as List).add({
        'receiptNo': receiptNo,
        'date': nowStr,
        'amount': paymentAmount,
        'method': method,
        'cashier': 'أحمد موظف الاستقبال',
      });

      notifyListeners();
    }
  }

  void createDirectInvoice({
    required String clientName,
    required String phone,
    required String animalName,
    required String species,
    required String serviceType,
    required List<Map<String, dynamic>> items,
    double discount = 0.0,
    String notes = '',
    String paymentMethod = 'كاش',
    double paidAmount = 0.0,
  }) {
    double subtotal = 0.0;
    for (var item in items) {
      subtotal += (item['total'] as num).toDouble();
    }
    const taxRate = 0.15;
    final taxableAmount = (subtotal - discount).clamp(0.0, double.infinity);
    final taxAmount = taxableAmount * taxRate;
    final grandTotal = taxableAmount + taxAmount;
    final actualPaid = paidAmount > grandTotal ? grandTotal : paidAmount;
    final remaining = (grandTotal - actualPaid).clamp(0.0, grandTotal);

    String status = 'غير مدفوعة';
    if (actualPaid >= grandTotal && grandTotal > 0) {
      status = 'مدفوعة';
    } else if (actualPaid > 0) {
      status = 'مدفوعة جزئياً';
    }

    final newId = 'INV-2026-${(1000 + _invoicesList.length + 1)}';
    final nowStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
    final timeStr = '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}';

    final paymentHistory = <Map<String, dynamic>>[];
    if (actualPaid > 0) {
      paymentHistory.add({
        'receiptNo': 'REC-${(8800 + _invoicesList.length + 1)}',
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
      'animalName': animalName,
      'species': species,
      'serviceType': serviceType,
      'items': items,
      'subtotal': subtotal,
      'discount': discount,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'grandTotal': grandTotal,
      'paidAmount': actualPaid,
      'remainingAmount': remaining,
      'paymentStatus': status,
      'paymentMethod': actualPaid > 0 ? paymentMethod : 'غير محدد',
      'notes': notes,
      'paymentHistory': paymentHistory,
    });

    notifyListeners();
  }

  void cancelInvoice(String invoiceId) {
    final idx = _invoicesList.indexWhere((inv) => inv['id'] == invoiceId);
    if (idx != -1) {
      _invoicesList[idx]['paymentStatus'] = 'ملغاة';
      notifyListeners();
    }
  }
}


