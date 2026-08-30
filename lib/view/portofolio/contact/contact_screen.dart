import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/section_header.dart';
import '../../../compnanet/animated_section.dart';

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

  // Character counts
  int _nameCount = 0;
  int _emailCount = 0;
  int _messageCount = 0;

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
    _messageController.addListener(() {
      setState(() => _messageCount = _messageController.text.length);
    });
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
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
                currentLength: _phoneController.text.length,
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
              const SizedBox(height: 28),

              // Submit button
              _SubmitButton(
                onTap: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'تم إرسال طلب الحجز بنجاح',
                          style: TextStyle(fontFamily: 'TajawalM'),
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
                },
              ),
            ],
          ),
        ),
      ],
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
    final List<_BranchData> branches = [
      _BranchData(
        name: 'مختبر المبادئ البيطري',
        address: 'الدمام - المنطقة الصناعية - شارع العمال',
        phone: '056007298 - 0560300721',
        hours: [
          _WorkHour('السبت - الخميس', '8:00 ص - 10:00 م'),
          _WorkHour('الجمعة', '2:00 م - 10:00 م'),
        ],
      ),
      _BranchData(
        name: 'عيادة المبادئ البيطرية',
        address: 'الدمام - المنطقة الصناعية - شارع العمال',
        phone: '056007298 - 0560300721',
        hours: [
          _WorkHour('السبت - الخميس', '9:00 ص - 9:00 م'),
          _WorkHour('الجمعة', '3:00 م - 9:00 م'),
        ],
      ),
      _BranchData(
        name: 'صيدلية المبادئ البيطرية',
        address: 'الدمام - المنطقة الصناعية - شارع العمال',
        phone: '056007298 - 0560300721',
        hours: [
          _WorkHour('السبت - الخميس', '8:00 ص - 11:00 م'),
          _WorkHour('الجمعة', '2:00 م - 11:00 م'),
        ],
      ),
    ];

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
    final List<_PhoneContact> contacts = [
      _PhoneContact(label: 'العيادة البيطرية', phone: '+966 056021750'),
      _PhoneContact(label: 'العيادة البيطرية سامح الجنوب', phone: '+966 094292070'),
      _PhoneContact(label: 'العيادة البيطرية', phone: '+966 0560217508'),
      _PhoneContact(label: 'العيادة البيطرية أبو آريز', phone: '+966 056451847'),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/Article7.png'),
          fit: BoxFit.cover,
        ),
        color: AppColors.darkBackground,
      ),
      child: Container(
        width: double.infinity,
        color: AppColors.primary.withValues(alpha: 0.80),
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
        child: Column(
          children: [
            AnimatedSection(
              delay: const Duration(milliseconds: 100),
              child: const Text(
                'نسعد بتواصلكم معنا',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSection(
              delay: const Duration(milliseconds: 200),
              child: const Text(
                'فريقنا متاح على مدار الساعة للإجابة على استفساراتكم',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ),
            const SizedBox(height: 36),
            Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: contacts.asMap().entries.map((entry) {
                return AnimatedSection(
                  delay: Duration(milliseconds: 100 * (entry.key + 1)),
                  child: _PhoneCard(contact: entry.value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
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

class _PhoneContact {
  final String label;
  final String phone;
  const _PhoneContact({required this.label, required this.phone});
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
                    ),
                  ),
                  // Map button overlaid at bottom of image
                  Positioned(
                    bottom: 12,
                    right: 0,
                    left: 0,
                    child: Center(
                      child: _MapButton(),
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
  @override
  State<_MapButton> createState() => _MapButtonState();
}

class _MapButtonState extends State<_MapButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {},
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

// ─────────────────────────────────────────────────────────────────
// REUSABLE WIDGET: Phone Contact Card (CTA banner)
// ─────────────────────────────────────────────────────────────────
class _PhoneCard extends StatefulWidget {
  final _PhoneContact contact;
  const _PhoneCard({required this.contact});

  @override
  State<_PhoneCard> createState() => _PhoneCardState();
}

class _PhoneCardState extends State<_PhoneCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 220,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: _hovered
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.contact.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.contact.phone,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
