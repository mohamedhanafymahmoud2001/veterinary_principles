import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class DailyReservationsScreen extends StatefulWidget {
  final VoidCallback? onOpenVisit;
  const DailyReservationsScreen({super.key, this.onOpenVisit});

  @override
  State<DailyReservationsScreen> createState() =>
      _DailyReservationsScreenState();
}

class _DailyReservationsScreenState extends State<DailyReservationsScreen> {
  String _selectedStatusFilter = 'all'; // 'all', 'pending', etc.
  String _selectedServiceFilter = 'all';
  String _searchQuery = '';

  // Mock Customers Data
  final List<Map<String, dynamic>> _customers = [
    {
      'id': 'c1',
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'avatar': 'assets/images/user1.png',
      'animals': [
        {
          'name': 'لوسي',
          'breed': 'شيرازي',
          'type': 'قط',
          'age': '6',
          'weight': '4',
          'color': 'أبيض',
        }
      ]
    },
    {
      'id': 'c2',
      'name': 'أحمد محمود العلي',
      'phone': '+20 192837465',
      'avatar': 'assets/images/user2.png',
      'animals': [
        {
          'name': 'ماكس',
          'breed': 'هاسكي',
          'type': 'كلب',
          'age': '12',
          'weight': '15',
          'color': 'رمادي',
        }
      ]
    },
    {
      'id': 'c3',
      'name': 'سارة عبد الله الفهد',
      'phone': '+20 152637489',
      'avatar': 'assets/images/user3.png',
      'animals': []
    },
  ];

  // Mock Reservations List
  late List<Map<String, dynamic>> _reservations;

  @override
  void initState() {
    super.initState();
    _reservations = [
      {
        'id': 1,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق', // 'معلق', 'لم يتم الحضور', 'تم الحضور', 'ملغي'
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 2,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'تم الحضور',
        'services': ['خدمة المختبر'],
        'animal': 'لوسي',
      },
      {
        'id': 3,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'ملغي',
        'services': ['خدمة الصيدلية'],
        'animal': 'لوسي',
      },
      {
        'id': 4,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 5,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 6,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'لم يتم الحضور', // Online booking waiting check-in
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 7,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة المختبر'],
        'animal': 'لوسي',
      },
      {
        'id': 8,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة الصيدلية'],
        'animal': 'لوسي',
      },
      {
        'id': 9,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 10,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 11,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة المختبر'],
        'animal': 'لوسي',
      },
      {
        'id': 12,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'لم يتم الحضور',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 13,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة الصيدلية'],
        'animal': 'لوسي',
      },
      {
        'id': 14,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'ملغي',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 15,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 16,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة المختبر'],
        'animal': 'لوسي',
      },
      {
        'id': 17,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 18,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'تم الحضور',
        'services': ['خدمة الصيدلية'],
        'animal': 'لوسي',
      },
      {
        'id': 19,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة العيادة'],
        'animal': 'لوسي',
      },
      {
        'id': 20,
        'customerName': 'محمد خالد ابن سلمان',
        'phone': '+20 182763542',
        'status': 'معلق',
        'services': ['خدمة المختبر'],
        'animal': 'لوسي',
      },
    ];
  }

  // Reservation Details Modal (Matching Screenshot)
  void _showReservationDetailsDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'تفاصيل الحجز :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showCheckInModal(item);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B7A32),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text(
                                'بدء الخدمة',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            InkWell(
                              onTap: () => Navigator.pop(ctx),
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(Icons.close,
                                    color: Colors.grey[600], size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 1. حالة الحجز
                    _buildDetailsLabel('حالة الحجز :'),
                    _buildDetailsBox(item['status'] ?? 'معلق'),
                    const SizedBox(height: 12),

                    // 2. تاريخ الحجز
                    _buildDetailsLabel('تاريخ الحجز :'),
                    _buildDetailsBox('7 / 7 / 2026', textAlign: TextAlign.center),
                    const SizedBox(height: 12),

                    // 3. العميل
                    _buildDetailsLabel('العميل :'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE5E7EB),
                            ),
                            child: const Icon(Icons.person, color: AppColors.textGray, size: 24),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['customerName'] ?? 'محمد خالد ابن سلمان',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['phone'] ?? '+20 182763542',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'رقم الحجز : ${item['id']}',
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4. الحيوان
                    _buildDetailsLabel('الحيوان :'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: const Icon(Icons.pets, color: Color(0xFF8B1E24), size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['animal'] ?? 'دوغلاس',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'السلالة : كلب بولدوغ',
                                  style: TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'ذكر',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 5. الفصيلة
                    _buildDetailsLabel('الفصيلة :'),
                    _buildDetailsBox('كلب', textAlign: TextAlign.center),
                    const SizedBox(height: 12),

                    // 6. تاريخ الولادة
                    _buildDetailsLabel('تاريخ الولادة :'),
                    _buildDetailsBox('1 / 5 / 2022', textAlign: TextAlign.center),
                    const SizedBox(height: 12),

                    // 7. العمر
                    _buildDetailsLabel('العمر :'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('4', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark)),
                          Text('سنوات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 8. الوزن
                    _buildDetailsLabel('الوزن :'),
                    _buildDetailsBox('12 كيلو'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8B1E24),
        ),
      ),
    );
  }

  Widget _buildDetailsBox(String text, {TextAlign textAlign = TextAlign.start}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: AppColors.textDark,
        ),
        textAlign: textAlign,
      ),
    );
  }

  // Check-in Modal for Online Bookings ('لم يتم الحضور')
  void _showCheckInModal(Map<String, dynamic> reservation) {
    bool pharmacyService = false;
    bool labService = false;
    bool clinicService = true;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          backgroundColor: Colors.white,
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'إثبات حضور وتحديد الخدمة :',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'العميل: ${reservation['customerName']}',
                    style: const TextStyle(
                        fontFamily: 'TajawalM', fontSize: 13.5, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'رقم الحجز: #${reservation['id']}',
                    style: const TextStyle(
                        fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تحديد الخدمات المطلوبة :',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildServiceCheckbox(
                    title: 'خدمة الصيدلية',
                    value: pharmacyService,
                    onChanged: (v) => setModalState(() => pharmacyService = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildServiceCheckbox(
                    title: 'خدمة المختبر (تحاليل)',
                    value: labService,
                    onChanged: (v) => setModalState(() => labService = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildServiceCheckbox(
                    title: 'خدمة العيادة (كشف طبي)',
                    value: clinicService,
                    onChanged: (v) => setModalState(() => clinicService = v ?? false),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          reservation['status'] = 'تم الحضور';
                          final selected = <String>[];
                          if (pharmacyService) selected.add('خدمة الصيدلية');
                          if (labService) selected.add('خدمة المختبر');
                          if (clinicService) selected.add('خدمة العيادة');
                          reservation['services'] = selected;
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم إثبات الحضور وتحديد الخدمة بنجاح')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B1E24),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'إثبات الحضور وبدء الخدمة',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCheckbox({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 13,
            color: AppColors.textDark,
          ),
        ),
        activeColor: const Color(0xFF8B1E24),
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
      ),
    );
  }

  // Launch Multi-Step Create Reservation Wizard
  void _showCreateReservationWizard() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => _CreateReservationWizardDialog(
        customers: _customers,
        onReservationCreated: (newRes) {
          setState(() {
            _reservations.insert(0, newRes);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _reservations.where((res) {
      if (_searchQuery.isNotEmpty &&
          !res['customerName'].contains(_searchQuery) &&
          !res['phone'].contains(_searchQuery)) {
        return false;
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Row(
            children: [
              const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text(
                'الاستقبال',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text(
                'الحجوزات اليومية',
                style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Top Controls Bar
          Row(
            children: [
              // Create Reservation Button
              ElevatedButton.icon(
                onPressed: _showCreateReservationWizard,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'إنشاء حجز',
                  style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B7A32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
              const SizedBox(width: 12),

              // Filter Dropdown 1: All Bookings
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatusFilter,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatusFilter = val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('كل الحجوزات')),
                      DropdownMenuItem(value: 'pending', child: Text('المعلقة')),
                      DropdownMenuItem(value: 'checked_in', child: Text('تم الحضور')),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Filter Dropdown 2: All Services
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedServiceFilter,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedServiceFilter = val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('كل الخدمات')),
                      DropdownMenuItem(value: 'clinic', child: Text('خدمة العيادة')),
                      DropdownMenuItem(value: 'lab', child: Text('خدمة المختبر')),
                      DropdownMenuItem(value: 'pharmacy', child: Text('خدمة الصيدلية')),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Search Input with Badge
              Container(
                width: 220,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'بحث',
                    hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Text(
                  'الحجوزات : 132 / 88',
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stat Summary Cards (Top Row)
          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 600 ? 2 : 4;
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 2.2,
              children: [
                _buildStatCard(count: '13', label: 'الحجوزات المعلقة'),
                _buildStatCard(count: '69', label: 'حجوزات قيد الانتظار'),
                _buildStatCard(count: '5', label: 'حجوزات ملغية'),
                _buildStatCard(count: '3', label: 'حجوزات قيد الزيارة'),
              ],
            );
          }),
          const SizedBox(height: 24),

          // Reservation Grid Cards
          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 600
                ? 2
                : constraints.maxWidth < 900
                    ? 3
                    : 5;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.5,
              ),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return _buildReservationCard(item);
              },
            );
          }),
          const SizedBox(height: 30),

          // Pagination Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {},
                child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              ),
              const SizedBox(width: 8),
              _buildPageDot('1', isActive: true),
              _buildPageDot('2'),
              _buildPageDot('3'),
              _buildPageDot('4'),
              _buildPageDot('5'),
              _buildPageDot('6'),
              _buildPageDot('7'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...', style: TextStyle(color: AppColors.textGray)),
              ),
              _buildPageDot('23'),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {},
                child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({required String count, required String label}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF7A0C0C),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReservationCard(Map<String, dynamic> item) {
    final String status = item['status'];
    Color badgeBorderColor = const Color(0xFFD1D5DB);
    Color badgeTextColor = const Color(0xFF6B7280);
    String badgeText = status;

    if (status == 'لم يتم الحضور') {
      badgeBorderColor = const Color(0xFFD97706);
      badgeTextColor = const Color(0xFFD97706);
    } else if (status == 'تم الحضور') {
      badgeBorderColor = const Color(0xFF9333EA);
      badgeTextColor = const Color(0xFF9333EA);
    } else if (status == 'ملغي') {
      badgeBorderColor = const Color(0xFFDC2626);
      badgeTextColor = const Color(0xFFDC2626);
    }

    return InkWell(
      onTap: () => _showReservationDetailsDialog(item),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // User Row
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3F4F6),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: const Icon(Icons.person, color: AppColors.textGray, size: 22),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['customerName'],
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item['phone'],
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 10.5,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 12, color: Color(0xFFF3F4F6)),

            // Booking Details & Status Badge Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('رقم الحجز: ',
                            style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                        Text('${item['id']}',
                            style: const TextStyle(
                                fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text('حالة الحجز: ',
                            style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                      ],
                    ),
                  ],
                ),
                // Interactive Badge Button
                InkWell(
                  onTap: () {
                    _showReservationDetailsDialog(item);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: badgeBorderColor, width: 1.2),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 11,
                        color: badgeTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageDot(String label, {bool isActive = false}) {
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? const Color(0xFF7A0C0C) : Colors.white,
        border: Border.all(color: isActive ? const Color(0xFF7A0C0C) : const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 12,
            color: isActive ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── WIZARD DIALOG ───────────────────────────
class _CreateReservationWizardDialog extends StatefulWidget {
  final List<Map<String, dynamic>> customers;
  final Function(Map<String, dynamic> newReservation) onReservationCreated;

  const _CreateReservationWizardDialog({
    required this.customers,
    required this.onReservationCreated,
  });

  @override
  State<_CreateReservationWizardDialog> createState() =>
      __CreateReservationWizardDialogState();
}

class __CreateReservationWizardDialogState
    extends State<_CreateReservationWizardDialog> {
  int _step = 1; // 1: Select Customer, 2: Select/Add Animal, 3: Select Service

  Map<String, dynamic>? _selectedCustomer;
  Map<String, dynamic>? _selectedAnimal;

  // New Animal Form Fields (if adding new animal)
  final _animalNameCtrl = TextEditingController();
  final _animalBreedCtrl = TextEditingController();
  final _animalAgeCtrl = TextEditingController();
  final _animalWeightCtrl = TextEditingController();
  final _animalColorCtrl = TextEditingController();
  String _animalType = 'قط';

  // Services Selected
  bool _pharmacyService = false;
  bool _labService = false;
  bool _clinicService = true;

  void _showAddCustomerDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'إضافة عميل جديد :',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('اسم العميل :',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF8B1E24))),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
                  child: TextField(
                    controller: nameCtrl,
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'أدخل الاسم الثلاثي',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('رقم الهاتف :',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF8B1E24))),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
                  child: TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: '+20 1xxxxxxxxx',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isNotEmpty) {
                        final newCust = {
                          'id': 'c${DateTime.now().millisecondsSinceEpoch}',
                          'name': nameCtrl.text.trim(),
                          'phone': phoneCtrl.text.trim(),
                          'avatar': 'assets/images/user1.png',
                          'animals': [],
                        };
                        setState(() {
                          widget.customers.add(newCust);
                          _selectedCustomer = newCust;
                        });
                        Navigator.pop(ctx);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B1E24),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('حفظ واختيار العميل',
                        style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isAddingNewAnimal = false;
  DateTime? _selectedBirthDate;

  @override
  Widget build(BuildContext context) {
    final bool hasAnimals = (_selectedCustomer?['animals'] as List?)?.isNotEmpty ?? false;
    final double maxDialogHeight = MediaQuery.of(context).size.height * 0.85;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        width: 540,
        constraints: BoxConstraints(maxHeight: maxDialogHeight),
        padding: const EdgeInsets.all(24),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Wizard Progress Breadcrumbs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        _step == 1
                            ? 'إجراء حجز > حدد العميل :'
                            : _step == 2
                                ? (_isAddingNewAnimal || !hasAnimals
                                    ? 'إجراء حجز > تحديد العميل > إضافة حيوان جديد :'
                                    : 'إجراء حجز > تحديد العميل > تحديد الحيوان المعني :')
                                : 'إجراء حجز > تحديد العميل > تحديد الحيوان المعني > تحديد الخدمة :',
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Scrollable Step Content
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_step == 1) _buildStep1CustomerSelection(),
                      if (_step == 2) _buildStep2AnimalSelection(),
                      if (_step == 3) _buildStep3ServiceSelection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Step 1: Select Customer
  Widget _buildStep1CustomerSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Green Add Customer (+) Icon Button
            InkWell(
              onTap: _showAddCustomerDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF1B7A32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
            const SizedBox(width: 10),
            // Search Input
            Expanded(
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: const TextField(
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: 'بحث برقم الهاتف',
                    hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
                    prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Customers Grid Cards
        SizedBox(
          height: 260,
          child: GridView.builder(
            itemCount: widget.customers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (context, idx) {
              final cust = widget.customers[idx];
              final bool isSelected = _selectedCustomer?['id'] == cust['id'];

              return InkWell(
                onTap: () => setState(() {
                  _selectedCustomer = cust;
                  _isAddingNewAnimal = false;
                }),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF8B1E24).withValues(alpha: 0.05) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFE5E7EB),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFF3F4F6),
                        ),
                        child: const Icon(Icons.person, color: AppColors.textGray, size: 26),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cust['name'],
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? const Color(0xFF8B1E24) : AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cust['phone'],
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 9.5,
                          color: AppColors.textGray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Next Button
        Center(
          child: SizedBox(
            width: 140,
            height: 40,
            child: ElevatedButton(
              onPressed: _selectedCustomer == null
                  ? null
                  : () {
                      setState(() => _step = 2);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7A0C0C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('التالي',
                  style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13.5)),
            ),
          ),
        ),
      ],
    );
  }

  // Step 2: Select or Add Animal Form
  Widget _buildStep2AnimalSelection() {
    final List animals = (_selectedCustomer?['animals'] as List?) ?? [];

    if (animals.isNotEmpty && !_isAddingNewAnimal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تحديد الحيوان المعني :',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B1E24),
            ),
          ),
          const SizedBox(height: 14),

          // Registered Animals Grid Cards
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: animals.length + 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.8,
            ),
            itemBuilder: (context, idx) {
              if (idx < animals.length) {
                final anim = animals[idx];
                final bool isSelected = _selectedAnimal?['name'] == anim['name'];

                return InkWell(
                  onTap: () => setState(() => _selectedAnimal = anim),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF8B1E24).withValues(alpha: 0.05)
                          : const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF8B1E24)
                            : const Color(0xFFE5E7EB),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.pets, color: Color(0xFF8B1E24), size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                anim['name'] ?? 'حيوان',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? const Color(0xFF8B1E24)
                                      : AppColors.textDark,
                                ),
                              ),
                              Text(
                                '${anim['type'] ?? ''} - ${anim['breed'] ?? ''}',
                                style: const TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 10,
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return InkWell(
                  onTap: () => setState(() => _isAddingNewAnimal = true),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF1B7A32),
                        width: 1.2,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Color(0xFF1B7A32), size: 20),
                        SizedBox(width: 6),
                        Text(
                          'إضافة حيوان جديد',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B7A32),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 24),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _step = 1),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.textGray),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                ),
                child: const Text('السابق',
                    style: TextStyle(
                        fontFamily: 'TajawalM', color: AppColors.textGray)),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 140,
                height: 40,
                child: ElevatedButton(
                  onPressed: _selectedAnimal == null
                      ? null
                      : () => setState(() => _step = 3),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C0C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('التالي',
                      style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5)),
                ),
              ),
            ],
          ),
        ],
      );
    }

    // Add New Animal Form (Matching Screenshot 3 Layout Exactly)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        // 1. اسم الحيوان
        _buildFormFieldLabel('اسم الحيوان :'),
        _buildFormTextField(_animalNameCtrl, hint: 'الاسم'),
        const SizedBox(height: 10),

        // 2. السلالة
        _buildFormFieldLabel('السلالة :'),
        _buildFormTextField(_animalBreedCtrl, hint: 'السلالة'),
        const SizedBox(height: 10),

        // 3. النوع
        _buildFormFieldLabel('النوع :'),
        _buildTypeDropdown(),
        const SizedBox(height: 10),

        // 4. تاريخ الولادة
        _buildFormFieldLabel('تاريخ الولادة :'),
        _buildDateField(context),
        const SizedBox(height: 10),

        // 5. العمر
        _buildFormFieldLabel('العمر :'),
        _buildUnitTextField(_animalAgeCtrl, hint: 'العمر', unit: 'شهر'),
        const SizedBox(height: 10),

        // 6. الوزن
        _buildFormFieldLabel('الوزن :'),
        _buildUnitTextField(_animalWeightCtrl, hint: 'الوزن', unit: 'كيلو'),
        const SizedBox(height: 10),

        // 7. اللون
        _buildFormFieldLabel('اللون :'),
        _buildFormTextField(_animalColorCtrl, hint: 'حدد اللون'),
        const SizedBox(height: 24),

        // Centered Next Button
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (animals.isNotEmpty) ...[
                OutlinedButton(
                  onPressed: () => setState(() => _isAddingNewAnimal = false),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.textGray),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: const Text('اختيار من القائمة',
                      style: TextStyle(
                          fontFamily: 'TajawalM', color: AppColors.textGray)),
                ),
                const SizedBox(width: 14),
              ],
              SizedBox(
                width: 140,
                height: 42,
                child: ElevatedButton(
                  onPressed: () {
                    final newAnim = {
                      'name': _animalNameCtrl.text.isNotEmpty
                          ? _animalNameCtrl.text
                          : 'حيوان جديد',
                      'type': _animalType,
                      'breed': _animalBreedCtrl.text,
                    };
                    setState(() {
                      _selectedAnimal = newAnim;
                      if (_selectedCustomer != null) {
                        (_selectedCustomer!['animals'] as List).add(newAnim);
                      }
                      _step = 3;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C0C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'التالي',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selectBirthDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  Widget _buildDateField(BuildContext context) {
    final String formatted = _selectedBirthDate != null
        ? "${_selectedBirthDate!.year}-${_selectedBirthDate!.month.toString().padLeft(2, '0')}-${_selectedBirthDate!.day.toString().padLeft(2, '0')}"
        : 'حدد التاريخ';

    return InkWell(
      onTap: () => _selectBirthDate(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF8B1E24),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.calendar_today, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 10),
            Text(
              formatted,
              style: TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12.5,
                color: _selectedBirthDate != null ? AppColors.textDark : AppColors.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitTextField(TextEditingController ctrl, {required String hint, required String unit}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Text(
            unit,
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _animalType.isEmpty ? 'قط' : _animalType,
          isExpanded: true,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
          onChanged: (val) {
            if (val != null) setState(() => _animalType = val);
          },
          items: const [
            DropdownMenuItem(value: 'قط', child: Text('قط')),
            DropdownMenuItem(value: 'كلب', child: Text('كلب')),
            DropdownMenuItem(value: 'طير', child: Text('طير')),
            DropdownMenuItem(value: 'أخرى', child: Text('أخرى')),
          ],
        ),
      ),
    );
  }

  // Step 3: Select Services
  Widget _buildStep3ServiceSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حدد الخدمة :',
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF8B1E24),
          ),
        ),
        const SizedBox(height: 16),

        _buildServiceCheckboxItem(
          title: 'خدمة الصيدلية',
          value: _pharmacyService,
          onChanged: (v) => setState(() => _pharmacyService = v ?? false),
        ),
        const SizedBox(height: 10),
        _buildServiceCheckboxItem(
          title: 'خدمة المختبر',
          value: _labService,
          onChanged: (v) => setState(() => _labService = v ?? false),
        ),
        const SizedBox(height: 10),
        _buildServiceCheckboxItem(
          title: 'خدمة العيادة',
          value: _clinicService,
          onChanged: (v) => setState(() => _clinicService = v ?? false),
        ),
        const SizedBox(height: 30),

        // Action Buttons (Back / Create Reservation)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _step = 2),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.textGray),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
              child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 140,
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  final selectedServices = <String>[];
                  if (_pharmacyService) selectedServices.add('خدمة الصيدلية');
                  if (_labService) selectedServices.add('خدمة المختبر');
                  if (_clinicService) selectedServices.add('خدمة العيادة');

                  final newReservation = {
                    'id': DateTime.now().millisecondsSinceEpoch % 1000,
                    'customerName': _selectedCustomer?['name'] ?? 'عميل جديد',
                    'phone': _selectedCustomer?['phone'] ?? '+20 182763542',
                    'status': 'معلق',
                    'services': selectedServices,
                    'animal': _animalNameCtrl.text.isNotEmpty ? _animalNameCtrl.text : 'لوسي',
                  };

                  widget.onReservationCreated(newReservation);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A0C0C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('إنشاء الحجز',
                    style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13.5)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12,
          color: Color(0xFF8B1E24),
        ),
      ),
    );
  }

  Widget _buildFormTextField(TextEditingController ctrl, {required String hint}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildServiceCheckboxItem({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 13,
            color: AppColors.textDark,
          ),
        ),
        activeColor: const Color(0xFF8B1E24),
        controlAffinity: ListTileControlAffinity.trailing,
        dense: true,
      ),
    );
  }
}
