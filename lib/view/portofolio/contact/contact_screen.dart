import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/section_header.dart';
import '../../../compnanet/animated_section.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../prov/website_settings_provider.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  String? _preselectedService;
  String _selectedBranch = ClinicIdentity.mainBranchName;
  String _selectedSpecies = 'إبل';
  String _selectedTime = '10:00 ص';
  DateTime _selectedDate = DateTime.now();
  String? _lastBookingId;

  // Character counts
  int _nameCount = 0;
  int _emailCount = 0;
  int _phoneCount = 0;
  int _messageCount = 0;
  bool _argsApplied = false;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerController, curve: Curves.easeOut));

    _headerController.forward();

    _nameController.addListener(() {
      setState(() => _nameCount = _nameController.text.length);
    });
    _emailController.addListener(() {
      setState(() => _emailCount = _emailController.text.length);
    });
    _phoneController.addListener(() {
      setState(() => _phoneCount = _phoneController.text.length);
    });
    _messageController.addListener(() {
      setState(() => _messageCount = _messageController.text.length);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsApplied) {
      _argsApplied = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['service'] != null) {
        _preselectedService = args['service'].toString();
        if (_messageController.text.trim().isEmpty) {
          _messageController.text = 'طلب حجز: $_preselectedService';
        }
      }
      try {
        final auth = context.read<AuthProvider>();
        if (auth.isAuthenticated) {
          if (_nameController.text.trim().isEmpty && auth.currentUserName.isNotEmpty) {
            _nameController.text = auth.currentUserName;
          }
          if (_emailController.text.trim().isEmpty && auth.currentUserEmail.isNotEmpty) {
            _emailController.text = auth.currentUserEmail;
          }
          if (_phoneController.text.trim().isEmpty && auth.currentUserPhone.isNotEmpty) {
            _phoneController.text = auth.currentUserPhone;
          }
        }
      } on ProviderNotFoundException {
        // Standalone test rendering without AuthProvider
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _headerController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AppNavbar(currentIndex: 4),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  // 1. Page Header
                  _buildPageHeader(),
                  // 2. Booking Form Section
                  _buildBookingFormSection(),
                  // 3. Branches Section
                  _buildBranchesSection(),
                  // 4. CTA Contact Banner
                  _buildCtaBanner(),
                  // 5. Footer
                  const AppFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SECTION 1 · Page Header
  // ─────────────────────────────────────────────
  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkBackground, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: FadeTransition(
        opacity: _headerFade,
        child: SlideTransition(
          position: _headerSlide,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Small decorative line
              Container(
                width: 48,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'طلب حجز موعد',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                constraints: const BoxConstraints(maxWidth: 640),
                child: const Text(
                  'نحن هنا لتقديم الرعاية. اتصل بنا للحجز الطوارئ، أو لأي أسئلة حول خدماتنا البيطرية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 16,
                    color: Colors.white70,
                    height: 1.7,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Breadcrumb-style row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'الرئيسية',
                    style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.chevron_left,
                      color: Colors.white.withValues(alpha: 0.4),
                      size: 16,
                    ),
                  ),
                  const Text(
                    'اتصل بنا',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SECTION 2 · Booking Form Section
  // ─────────────────────────────────────────────
  Widget _buildBookingFormSection() {
    return Container(
      color: const Color(0xFFFAFAFA),
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 860;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Form
                Expanded(
                  flex: 6,
                  child: AnimatedSection(
                    delay: const Duration(milliseconds: 100),
                    child: _buildFormColumn(),
                  ),
                ),
                const SizedBox(width: 40),
                // Right: Image
                Expanded(
                  flex: 5,
                  child: AnimatedSection(
                    delay: const Duration(milliseconds: 250),
                    child: _buildFormImage(),
                  ),
                ),
              ],
            );
          } else {
            return Column(
              children: [
                AnimatedSection(
                  delay: const Duration(milliseconds: 100),
                  child: _buildFormColumn(),
                ),
                const SizedBox(height: 32),
                AnimatedSection(
                  delay: const Duration(milliseconds: 250),
                  child: _buildFormImage(),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildFormColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          'طلب حجز موعد',
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 50,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'أدخل بياناتك وسيقوم فريقنا بالتواصل معك في أقرب وقت',
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 14,
            color: AppColors.textGray,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اسم الحالة
              _buildFieldLabel('اسم الحالة'),
              const SizedBox(height: 8),
              _ContactTextField(
                controller: _nameController,
                hint: 'الاسم بالكامل',
                maxLength: 50,
                currentLength: _nameCount,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'يرجى إدخال الاسم' : null,
              ),
              const SizedBox(height: 20),

              // البريد الإلكتروني
              _buildFieldLabel('البريد الإلكتروني'),
              const SizedBox(height: 8),
              _ContactTextField(
                controller: _emailController,
                hint: 'بريد الإلكتروني',
                maxLength: 50,
                currentLength: _emailCount,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'يرجى إدخال البريد';
                  if (!v.contains('@')) return 'بريد إلكتروني غير صحيح';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // رقم الجوال
              _buildFieldLabel('رقم الجوال'),
              const SizedBox(height: 8),
              _ContactTextField(
                controller: _phoneController,
                hint: 'الجوال',
                maxLength: 15,
                currentLength: _phoneCount,
                keyboardType: TextInputType.phone,
                showCounter: false,
                rangeLabel: '0-15',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'يرجى إدخال رقم الجوال' : null,
              ),
              const SizedBox(height: 20),

              // معلومات إضافية
              _buildFieldLabel('معلومات إضافية'),
              const SizedBox(height: 8),
              _ContactTextField(
                controller: _messageController,
                hint: 'مرفقاتك لنا',
                maxLength: 500,
                currentLength: _messageCount,
                maxLines: 5,
                validator: null,
              ),
              const SizedBox(height: 20),

              // خيارات الحجز السريع (الخدمة، الفرع، الفصيلة، التاريخ والوقت)
              _buildBookingOptionsSection(),
              const SizedBox(height: 24),

              if (_lastBookingId != null) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, color: Color(0xFF15803D), size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'تم تأكيد حجزك برقم #$_lastBookingId',
                            style: const TextStyle(
                              fontFamily: 'TajawalB',
                              fontSize: 13.5,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed('/profile'),
                        icon: const Icon(Icons.person_outline, size: 16, color: Color(0xFF15803D)),
                        label: const Text(
                          'متابعة حجوزاتي',
                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Color(0xFF15803D)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Submit button
              _SubmitButton(
                onTap: _handleBookingSubmit,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingOptionsSection() {
    List<String> branchNames = [];
    try {
      branchNames = context
          .watch<LabProvider>()
          .branches
          .where((b) => b.isActive)
          .map((b) => b.nameAr)
          .toList();
    } on ProviderNotFoundException {
      branchNames = [];
    }
    if (branchNames.isEmpty) {
      branchNames = [ClinicIdentity.mainBranchName];
    }
    if (!branchNames.contains(_selectedBranch)) {
      _selectedBranch = branchNames.first;
    }

    final serviceOptions = <String>[
      'حجز كشف استشاري',
      'خدمة العيادة البيطرية',
      'خدمة المختبر والتحاليل',
      'خدمة الفحص الشامل',
      'خدمة الصيدلية البيطرية',
      if (_preselectedService != null &&
          _preselectedService!.trim().isNotEmpty)
        _preselectedService!.trim(),
    ].toSet().toList();
    final currentService = _preselectedService ?? serviceOptions.first;
    const speciesOptions = ['إبل', 'خيل', 'أغنام وماعز', 'قطط', 'كلاب', 'طيور', 'أخرى'];
    const timeOptions = ['09:00 ص', '10:00 ص', '11:30 ص', '01:00 م', '04:00 م', '06:00 م', '08:00 م'];
    final dateLabel =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

    Widget buildPickerBox({required String label, required Widget child}) {
      return SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel(label),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: child,
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        buildPickerBox(
          label: 'نوع الخدمة',
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: currentService,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
              items: serviceOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (v) => setState(() => _preselectedService = v),
            ),
          ),
        ),
        buildPickerBox(
          label: 'الفرع المفضل',
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedBranch,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
              items: branchNames
                  .map((b) => DropdownMenuItem(value: b, child: Text(b, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedBranch = v);
              },
            ),
          ),
        ),
        buildPickerBox(
          label: 'فصيلة الحيوان',
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedSpecies,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
              items: speciesOptions
                  .map((sp) => DropdownMenuItem(value: sp, child: Text(sp)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedSpecies = v);
              },
            ),
          ),
        ),
        buildPickerBox(
          label: 'التاريخ والوقت المفضل',
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Text(dateLabel, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                  ),
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTime,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.primary),
                  items: timeOptions
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedTime = v);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleBookingSubmit() {
    if (!_formKey.currentState!.validate()) return;
    final clientName = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final notes = _messageController.text.trim();
    final serviceLabel = _preselectedService ?? 'حجز كشف استشاري';

    final deptTag = (serviceLabel.contains('مختبر') || serviceLabel.contains('تحليل') || serviceLabel.contains('مالطية'))
        ? 'خدمة المختبر'
        : (serviceLabel.contains('صيدل') || serviceLabel.contains('دواء')
            ? 'خدمة الصيدلية'
            : 'خدمة العيادة');
    final servicesList = <String>{deptTag, serviceLabel}.toList();

    final bookingId = UniqueIdGenerator.next('WEB');
    try {
      final vetProv = context.read<VeterinaryProvider>();
      final dateStr =
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

      // التأكد من وجود العميل في سجل العملاء تلقائياً لربط حجزه وفواتيره
      final clientExists = vetProv.clientsList.any(
        (c) =>
            (c['phone']?.toString().trim() ?? '') == phone ||
            (c['name']?.toString().trim() ?? '') == clientName,
      );
      if (!clientExists) {
        vetProv.addClient(
          name: clientName,
          phone: phone,
          email: email,
          branch: _selectedBranch,
        );
      }

      vetProv.addReservationVisit({
        'id': bookingId,
        'source': 'web',
        'customerName': clientName,
        'client': clientName,
        'phone': phone,
        'email': email,
        'animal': 'حجز موقع إلكتروني ($_selectedSpecies)',
        'animalName': 'حجز موقع إلكتروني ($_selectedSpecies)',
        'species': _selectedSpecies,
        'selectionMode': 'single',
        'animalCount': 1,
        'service': serviceLabel,
        'services': servicesList,
        'date': dateStr,
        'time': _selectedTime,
        'status': 'معلق',
        'notes': notes,
        'branch': _selectedBranch,
        'clinicCompleted': false,
      });
    } on ProviderNotFoundException {
      // Allow standalone widget test rendering without VeterinaryProvider
    }

    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _messageController.clear();
    setState(() {
      _preselectedService = null;
      _lastBookingId = bookingId;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تسجيل طلب الحجز ($bookingId) بنجاح وسيتواصل معك فريق الاستقبال',
          style: const TextStyle(fontFamily: 'TajawalM'),
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'TajawalM',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _buildFormImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/images/Article6.png',
        fit: BoxFit.cover,
        width: double.infinity,
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SECTION 3 · Branches Section
  // ─────────────────────────────────────────────
  Widget _buildBranchesSection() {
    List<_BranchData> branches = [];
    try {
      final labProv = context.watch<LabProvider>();
      final activeBranches = labProv.branches.where((b) => b.isActive).toList();
      if (activeBranches.isNotEmpty) {
        branches = activeBranches
            .map(
              (b) => _BranchData(
                name: b.nameAr,
                address: b.address,
                phone: b.phone.isNotEmpty ? b.phone : ClinicIdentity.phone,
                hours: const [
                  _WorkHour('السبت - الخميس', '8:00 ص - 10:00 م'),
                  _WorkHour('الجمعة', '2:00 م - 10:00 م'),
                ],
              ),
            )
            .toList();
      }
    } on ProviderNotFoundException {
      // Fallback to static directory in standalone tests
    }
    if (branches.isEmpty) {
      branches = ClinicIdentity.branchDirectory
          .map(
            (b) => _BranchData(
              name: b['name'] ?? ClinicIdentity.nameAr,
              address: b['address'] ?? ClinicIdentity.mainAddressAr,
              phone: b['phone'] ?? ClinicIdentity.phone,
              hours: const [
                _WorkHour('السبت - الخميس', '8:00 ص - 10:00 م'),
                _WorkHour('الجمعة', '2:00 م - 10:00 م'),
              ],
            ),
          )
          .toList();
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          SectionHeader(
            title: 'فروعنا في المملكة العربية السعودية',
            animationDelay: const Duration(milliseconds: 100),
          ),
          const SizedBox(height: 40),
          AnimatedSection(
            delay: const Duration(milliseconds: 200),
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: branches.asMap().entries.map((entry) {
                return _BranchCard(
                  data: entry.value,
                  delay: Duration(milliseconds: 150 * entry.key),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SECTION 4 · CTA Contact Banner
  // ─────────────────────────────────────────────
  Widget _buildCtaBanner() {
    List<Map<String, String>>? liveContacts;
    try {
      liveContacts = context.watch<WebsiteSettingsProvider>().contacts;
    } on ProviderNotFoundException {
      liveContacts = null;
    }
    return CtaBanner(
      title: 'نسعد بتواصلكم معنا',
      subtitle: 'فريقنا متاح على مدار الساعة للإجابة على استفساراتكم',
      backgroundImage: 'assets/images/Article7.png',
      contacts: buildCtaContacts(liveContacts: liveContacts),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// REUSABLE WIDGET: Contact Text Field with focus animation
// ─────────────────────────────────────────────────────────────────
class _ContactTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int currentLength;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final bool showCounter;
  final String? rangeLabel;

  const _ContactTextField({
    required this.controller,
    required this.hint,
    required this.maxLength,
    required this.currentLength,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.showCounter = true,
    this.rangeLabel,
  });

  @override
  State<_ContactTextField> createState() => _ContactTextFieldState();
}

class _ContactTextFieldState extends State<_ContactTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 14,
              color: AppColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: AppColors.textMediumGray,
              ),
              filled: true,
              fillColor: _isFocused
                  ? Colors.white
                  : AppColors.inputBackground,
              counterText: '',
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: widget.maxLines > 1 ? 14 : 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE5E5E5),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.8,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.8,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.showCounter)
                Text(
                  '${widget.currentLength}/${widget.maxLength}',
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 11,
                    color: AppColors.textMediumGray,
                  ),
                )
              else if (widget.rangeLabel != null)
                Text(
                  widget.rangeLabel!,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 11,
                    color: AppColors.textMediumGray,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// REUSABLE WIDGET: Submit Button with hover
// ─────────────────────────────────────────────────────────────────
class _SubmitButton extends StatefulWidget {
  final VoidCallback onTap;
  const _SubmitButton({required this.onTap});

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [AppColors.secondary, AppColors.darkBackground]
                  : [AppColors.primary, AppColors.secondary],
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: _hovered ? 0.35 : 0.2),
                blurRadius: _hovered ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.send_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'إرسال طلب الحجز',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────
class _BranchData {
  final String name;
  final String address;
  final String phone;
  final List<_WorkHour> hours;

  const _BranchData({
    required this.name,
    required this.address,
    required this.phone,
    required this.hours,
  });
}

class _WorkHour {
  final String day;
  final String time;
  const _WorkHour(this.day, this.time);
}

// ─────────────────────────────────────────────────────────────────
// REUSABLE WIDGET: Branch Card
// ─────────────────────────────────────────────────────────────────
class _BranchCard extends StatefulWidget {
  final _BranchData data;
  final Duration delay;

  const _BranchCard({required this.data, required this.delay});

  @override
  State<_BranchCard> createState() => _BranchCardState();
}

class _BranchCardState extends State<_BranchCard> {
  bool _hoursExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: widget.delay,
      child: HoverCard(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 320,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Map image with button overlay
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Image.asset(
                      'assets/images/Google Maps.png',
                      width: double.infinity,
                      height: 160,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 160,
                        color: AppColors.inputBackground,
                        child: const Center(
                          child: Icon(Icons.map_outlined, size: 48, color: AppColors.textGray),
                        ),
                      ),
                    ),
                  ),
                  // Map button overlaid at bottom of image
                  Positioned(
                    bottom: 12,
                    right: 0,
                    left: 0,
                    child: Center(
                      child: _MapButton(address: widget.data.address),
                    ),
                  ),
                ],
              ),
              // Card content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Branch name
                    Text(
                      widget.data.name,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('📍', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.data.address,
                            style: const TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 13,
                              color: AppColors.textGray,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Phone
                    Row(
                      children: [
                        const Text('📞', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(
                          widget.data.phone,
                          style: const TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 13,
                            color: AppColors.textGray,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Divider
                    Container(
                      height: 1,
                      color: const Color(0xFFF0F0F0),
                    ),
                    const SizedBox(height: 10),
                    // Expandable working hours toggle
                    GestureDetector(
                      onTap: () => setState(() => _hoursExpanded = !_hoursExpanded),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'مواعيد العمل',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          AnimatedRotation(
                            turns: _hoursExpanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 250),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Expandable content
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 300),
                      crossFadeState: _hoursExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: widget.data.hours.map((h) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    h.day,
                                    style: const TextStyle(
                                      fontFamily: 'TajawalR',
                                      fontSize: 12,
                                      color: AppColors.textGray,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      h.time,
                                      style: const TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 11,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// REUSABLE WIDGET: Map Button
// ─────────────────────────────────────────────────────────────────
class _MapButton extends StatefulWidget {
  final String address;
  const _MapButton({this.address = ClinicIdentity.mainAddressAr});

  @override
  State<_MapButton> createState() => _MapButtonState();
}

class _MapButtonState extends State<_MapButton> {
  bool _hovered = false;

  Future<void> _openMap() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(widget.address)}',
    );
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.address, style: const TextStyle(fontFamily: 'TajawalM'))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.address, style: const TextStyle(fontFamily: 'TajawalM'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _openMap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFF2E7D32) : const Color(0xFF388E3C),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_rounded, color: Colors.white, size: 16),
              SizedBox(width: 4),
              Text(
                'الموقع على الخريطة',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
