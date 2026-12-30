import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/section_header.dart';
import '../../../compnanet/animated_section.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/website_settings_provider.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  Timer? _headerTimer;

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
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _headerTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) _headerController.forward();
    });
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
    _scrollController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AppNavbar(currentIndex: 1),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _buildPageHeader(),
                  _buildOurStorySection(),
                  _buildTeamSection(),
                  _buildTimelineSection(),
                  _buildBranchesSection(),
                  _buildCtaBanner(),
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
  // 1. PAGE HEADER
  // ─────────────────────────────────────────────
  Widget _buildPageHeader() {
    return FadeTransition(
      opacity: _headerFade,
      child: SlideTransition(
        position: _headerSlide,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                AppColors.primary,
                AppColors.secondary,
              ],
            ),
          ),
          child: Column(
            children: const [
              Text(
                'تعرف على مختبر المبادئ البيطري',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'يقدم الرعاية الأفضل من خلال فريق من خبراء في مجال الطب البيطري والتحاليل التشخيصية المتكاملة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 2. OUR STORY SECTION
  // ─────────────────────────────────────────────
  Widget _buildOurStorySection() {
    WebsiteSettingsProvider? webProv;
    try {
      webProv = context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      webProv = null;
    }
    final storyTitle = webProv?.storyTitle ?? 'قصة بدايتنا ورسالتنا';
    final storyDesc = webProv?.storyDescription ??
        'تأسس مختبر المبادئ البيطري في عام 2017 ليكون الرائد في تقديم خدمات التحاليل والتشخيصات البيطرية المتقدمة في المنطقة الشرقية. نعمل بشغف لتقديم أفضل الحلول العلاجية والوقائية التي تضمن سلامة وصحة حيواناتكم.';
    final storyImage = webProv?.storyImage ?? 'assets/images/center.png';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 800;
          final List<Widget> contents = [
            // Left: Image
            Expanded(
              flex: isWide ? 1 : 0,
              child: AnimatedSection(
                slideDistance: -24, // حركة من اليسار
                child: Container(
                  height: 350,
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    image: DecorationImage(
                      image: AssetImage(storyImage),
                      fit: BoxFit.cover,
                      onError: (_, __) {},
                    ),
                  ),
                ),
              ),
            ),

            if (isWide)
              const SizedBox(width: 48)
            else
              const SizedBox(height: 32),

            // Right: Content
            Expanded(
              flex: isWide ? 1 : 0,
              child: AnimatedSection(
                slideDistance: 24, // حركة من اليمين
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نبذة عن المركز',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      storyTitle,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      storyDesc,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: AppColors.textGray,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'منذ البداية، حرصنا على استقطاب أفضل الكفاءات الطبية وتجهيز مختبراتنا بأحدث التقنيات الطبية العالمية لضمان سرعة ودقة النتائج التي يعتمد عليها أصحاب المزارع والمربون والعيادات الصديقة.',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: AppColors.textGray,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];

          return isWide
              ? Row(children: contents)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: contents.map((w) => w is Expanded ? w.child : w).toList(),
                );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 3. TEAM SECTION
  // ─────────────────────────────────────────────
  Widget _buildTeamSection() {
    WebsiteSettingsProvider? webProv;
    try {
      webProv = context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      webProv = null;
    }
    final teamImage = webProv?.teamImage ?? 'assets/images/employees.png';

    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          const SectionHeader(
            title: 'تعرف على فريقنا المميز',
            subtitle: 'نخبة من الكفاءات الطبية والبيطرية المتخصصة في خدمتكم دائماً',
          ),
          const SizedBox(height: 40),
          AnimatedSection(
            child: Container(
              width: double.infinity,
              height: 400,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
                image: DecorationImage(
                  image: AssetImage(teamImage),
                  fit: BoxFit.cover,
                  onError: (_, __) {},
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 4. TIMELINE SECTION
  // ─────────────────────────────────────────────
  Widget _buildTimelineSection() {
    WebsiteSettingsProvider? webProv;
    try {
      webProv = context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      webProv = null;
    }

    const fallbackItems = [
      _TimelineItem(
        year: '2017',
        title: 'العيادة الأولى',
        desc: 'افتتحنا أول عيادة بيطرية في حفر الباطن، مما شكل بداية رحلتنا في خدمة المجتمع من خلال توفير رعاية بيطرية موثوقة.',
      ),
      _TimelineItem(
        year: '2019',
        title: 'عيادة الحيوانات الكبيرة',
        desc: 'استمر التوسع بافتتاح عيادة مخصصة للحيوانات الكبيرة بما في ذلك الإبل والخيول لتلبية احتياجات المنطقة.',
      ),
      _TimelineItem(
        year: '2020',
        title: 'عيادة الحيوانات الصغيرة',
        desc: 'تم إنشاء عيادة جديدة للحيوانات الصغيرة تقدم رعاية متخصصة وتعزز دورنا كشريك موثوق به.',
      ),
      _TimelineItem(
        year: '2022',
        title: 'مختبر بيطري',
        desc: 'أطلقنا بفخر أول مختبر بيطري في حفر الباطن، حيث أدخلنا تقنيات تشخيصية متطورة لرفع مستوى الرعاية البيطرية.',
      ),
      _TimelineItem(
        year: '2024',
        title: 'مركز إيواء الإبل',
        desc: 'في خطوة كبيرة إلى الأمام، افتتحنا أول مركز لإيواء الإبل مخصص لرعاية الإبل في المقاطعة الشرقية.',
      ),
    ];

    final List<_TimelineItem> items = List<_TimelineItem>.from((webProv != null && webProv.milestones.isNotEmpty)
        ? List.generate(webProv.milestones.length.clamp(1, 5), (i) {
            final m = webProv!.milestones[i];
            final fb = i < fallbackItems.length ? fallbackItems[i] : fallbackItems.last;
            final customDesc = (m['description'] ?? '').toString().trim();
            return _TimelineItem(
              year: (m['year'] ?? '').toString().trim().isNotEmpty ? m['year']! : fb.year,
              title: (m['title'] ?? '').toString().trim().isNotEmpty ? m['title']! : fb.title,
              desc: customDesc.isNotEmpty ? customDesc : fb.desc,
            );
          })
        : fallbackItems);
    // تخطيط خط الزمن مصمم على 5 محطات ثابتة؛ نكمل بالقيم الافتراضية إذا كانت المحطات أقل
    while (items.length < 5) {
      items.add(fallbackItems[items.length]);
    }

    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          const SectionHeader(
            title: 'رحلة كفاحنا لتقديم خدمة أفضل لعملائنا',
            subtitle: 'خطوة بخطوة... كيف بنينا مختبر المبادئ البيطري ليكون رائد القطاع',
          ),
          const SizedBox(height: 64),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 850;
              if (isWide) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Background painter for the wavy timeline arrows
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _WavyTimelinePainter(
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                    // Timeline rows using flex for perfect responsiveness
                    Padding(
                      padding: const EdgeInsets.only(bottom: 32), // Padding to allow year badge overlap
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2020 (Left)
                              Expanded(
                                flex: 10,
                                child: AnimatedSection(
                                  delay: const Duration(milliseconds: 200),
                                  child: _buildTimelineCard(items[2]),
                                ),
                              ),
                              const Spacer(flex: 4),
                              // 2019 (Center)
                              Expanded(
                                flex: 10,
                                child: AnimatedSection(
                                  delay: const Duration(milliseconds: 100),
                                  child: _buildTimelineCard(items[1]),
                                ),
                              ),
                              const Spacer(flex: 4),
                              // 2017 (Right)
                              Expanded(
                                flex: 10,
                                child: AnimatedSection(
                                  delay: Duration.zero,
                                  child: _buildTimelineCard(items[0]),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 80), // Vertical gap between rows
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(flex: 7),
                              // 2024 (Left-center)
                              Expanded(
                                flex: 10,
                                child: AnimatedSection(
                                  delay: const Duration(milliseconds: 400),
                                  child: _buildTimelineCard(items[4]),
                                ),
                              ),
                              const Spacer(flex: 4),
                              // 2022 (Right-center)
                              Expanded(
                                flex: 10,
                                child: AnimatedSection(
                                  delay: const Duration(milliseconds: 300),
                                  child: _buildTimelineCard(items[3]),
                                ),
                              ),
                              const Spacer(flex: 7),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                // Mobile stacked layout with a vertical dotted line connecting circles
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _MobileTimelinePainter(
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    Column(
                      children: items.asMap().entries.map((entry) {
                        final int idx = entry.key;
                        final _TimelineItem item = entry.value;
                        return AnimatedSection(
                          delay: Duration(milliseconds: idx * 100),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 32),
                            child: _buildTimelineCardMobile(item),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(_TimelineItem item) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.desc,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 13,
                  color: AppColors.textGray,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -32,
          right: 24,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF420606),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                item.year,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineCardMobile(_TimelineItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF420606),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              item.year,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.desc,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 13,
                    color: AppColors.textGray,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  // ─────────────────────────────────────────────
  // 5. BRANCHES SECTION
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
                city: b.address.split('-').first.trim().isNotEmpty
                    ? b.address.split('-').first.trim()
                    : ClinicIdentity.mainCity,
                phone: b.phone.isNotEmpty ? b.phone : ClinicIdentity.phone,
                address: b.address,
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
              city: b['city'] ?? ClinicIdentity.mainCity,
              phone: b['phone'] ?? ClinicIdentity.phone,
              address: b['address'] ?? ClinicIdentity.mainAddressAr,
            ),
          )
          .toList();
    }

    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          const SectionHeader(
            title: 'فروعنا في المملكة العربية السعودية',
            subtitle: 'تفضل بزيارتنا في أحد فروعنا أو تواصل معنا لحجز موعد لحيوانك الأليف أو الماشية',
          ),
          const SizedBox(height: 48),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 900;
              final List<Widget> cards = branches.asMap().entries.map((entry) {
                final int idx = entry.key;
                final _BranchData branch = entry.value;

                return AnimatedSection(
                  delay: Duration(milliseconds: idx * 100),
                  child: HoverCard(
                    child: Container(
                      width: isWide ? (constraints.maxWidth - 48) / 3 : double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Map Thumbnail
                          Container(
                            height: 160,
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                              image: DecorationImage(
                                image: const AssetImage('assets/images/Google Maps.png'),
                                fit: BoxFit.cover,
                                onError: (_, __) {},
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  branch.name,
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  branch.city,
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 12,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Divider(color: Colors.grey.shade100),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textGray),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        branch.address,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'TajawalR',
                                          fontSize: 12,
                                          color: AppColors.textGray,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined, size: 16, color: AppColors.textGray),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        branch.phone,
                                        style: const TextStyle(
                                          fontFamily: 'TajawalR',
                                          fontSize: 12,
                                          color: AppColors.textGray,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Direction / Location Button
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: () => _showBranchInfoDialog(branch),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      'الاتجاهات ومواعيد العمل',
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 12,
                                        color: AppColors.primary,
                                      ),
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
              }).toList();

              return isWide
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: cards,
                    )
                  : Column(
                      children: cards.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: c,
                      )).toList(),
                    );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showBranchInfoDialog(_BranchData branch) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          branch.name,
          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('العنوان: ${branch.address}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
            const SizedBox(height: 6),
            Text('الهاتف: ${branch.phone}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
            const SizedBox(height: 10),
            const Text('مواعيد العمل:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('السبت - الخميس: 8:00 ص - 10:00 م', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5)),
            const Text('الجمعة: 2:00 م - 10:00 م', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final telUri = Uri(scheme: 'tel', path: branch.phone.replaceAll(RegExp(r'[^0-9+]'), ''));
              try {
                await launchUrl(telUri, mode: LaunchMode.externalApplication);
              } catch (_) {}
            },
            child: const Text('اتصال بالفرع', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
          ),
          TextButton(
            onPressed: () async {
              final mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(branch.address)}');
              try {
                await launchUrl(mapUri, mode: LaunchMode.externalApplication);
              } catch (_) {}
            },
            child: const Text('فتح الخريطة', style: TextStyle(fontFamily: 'TajawalM', color: Color(0xFF0F6224))),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 6. CTA BANNER
  // ─────────────────────────────────────────────
  Widget _buildCtaBanner() {
    return CtaBanner(
      title: 'يسرنا استقبالكم في عياداتنا ومختبراتنا',
      subtitle: 'تواصل مباشر مع الطاقم الطبي للاستشارات والحجز المباشر للحالات الحرجة',
      backgroundImage: 'assets/images/Article7.png',
      contacts: buildCtaContacts(),
    );
  }
}

// ─────────────────────────────────────────────
// Helpers classes for timeline & branches
// ─────────────────────────────────────────────
class _TimelineItem {
  final String year;
  final String title;
  final String desc;
  const _TimelineItem({required this.year, required this.title, required this.desc});
}

class _WavyTimelinePainter extends CustomPainter {
  final Color color;
  _WavyTimelinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double w = size.width;
    final double h = size.height;

    const double gv = 80;
    final double hRow = (h - gv) / 2;
    final double y1 = hRow / 2;
    final double y2 = h - hRow / 2;

    final double x2020Center = (5 / 38) * w;
    final double x2024Center = (12 / 38) * w;
    final double x2019Center = (19 / 38) * w;
    final double x2022Center = (26 / 38) * w;
    final double x2017Center = (33 / 38) * w;

    final double cardW = (10 / 38) * w;
    final double halfCardW = cardW / 2;

    final double x2017Left = x2017Center - halfCardW;
    final double x2019Right = x2019Center + halfCardW;
    final double x2019Left = x2019Center - halfCardW;
    final double x2020Right = x2020Center + halfCardW;

    final double x2022Left = x2022Center - halfCardW;
    final double x2024Right = x2024Center + halfCardW;
    final double x2022Right = x2022Center + halfCardW;

    const double arrowSize = 6;
    final arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 1. Curve: 2017 (right) -> 2019 (center)
    {
      final path = Path();
      final double sx = x2017Left;
      final double sy = y1;
      final double ex = x2019Right;
      final double ey = y1;

      path.moveTo(sx, sy);
      final double cx1 = sx - (sx - ex) * 0.3;
      final double cy1 = sy - 40;
      final double cx2 = ex + (sx - ex) * 0.3;
      final double cy2 = ey - 40;
      path.cubicTo(cx1, cy1, cx2, cy2, ex, ey);

      _drawDashedPath(canvas, path, paint, dashLen: 6, gapLen: 5);
      _drawArrowHead(canvas, ex, ey, angle: pi, size: arrowSize, paint: arrowPaint);
    }

    // 2. Curve: 2019 (center) -> 2020 (left)
    {
      final path = Path();
      final double sx = x2019Left;
      final double sy = y1;
      final double ex = x2020Right;
      final double ey = y1;

      path.moveTo(sx, sy);
      final double cx1 = sx - (sx - ex) * 0.3;
      final double cy1 = sy - 40;
      final double cx2 = ex + (sx - ex) * 0.3;
      final double cy2 = ey - 40;
      path.cubicTo(cx1, cy1, cx2, cy2, ex, ey);

      _drawDashedPath(canvas, path, paint, dashLen: 6, gapLen: 5);
      _drawArrowHead(canvas, ex, ey, angle: pi, size: arrowSize, paint: arrowPaint);
    }

    // 3. Curve: 2022 (right) -> 2024 (left)
    {
      final path = Path();
      final double sx = x2022Left;
      final double sy = y2;
      final double ex = x2024Right;
      final double ey = y2;

      path.moveTo(sx, sy);
      final double cx1 = sx - (sx - ex) * 0.3;
      final double cy1 = sy - 40;
      final double cx2 = ex + (sx - ex) * 0.3;
      final double cy2 = ey - 40;
      path.cubicTo(cx1, cy1, cx2, cy2, ex, ey);

      _drawDashedPath(canvas, path, paint, dashLen: 6, gapLen: 5);
      _drawArrowHead(canvas, ex, ey, angle: pi, size: arrowSize, paint: arrowPaint);
    }

    // 4. Curve: 2017 (top right) -> 2022 (bottom right)
    {
      final path = Path();
      final double sx = x2017Center - halfCardW * 0.2;
      final double sy = hRow;
      final double ex = x2022Right;
      final double ey = y2;

      path.moveTo(sx, sy);
      final double cx1 = sx;
      final double cy1 = sy + gv * 0.5;
      final double cx2 = ex + 30;
      final double cy2 = ey - 40;
      path.cubicTo(cx1, cy1, cx2, cy2, ex, ey);

      _drawDashedPath(canvas, path, paint, dashLen: 6, gapLen: 5);
      _drawArrowHead(canvas, ex, ey, angle: 2.8, size: arrowSize, paint: arrowPaint);
    }
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLen,
    required double gapLen,
  }) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashLen : gapLen;
        if (draw) {
          final extracted = metric.extractPath(distance, distance + len);
          canvas.drawPath(extracted, paint);
        }
        distance += len;
        draw = !draw;
      }
    }
  }

  void _drawArrowHead(Canvas canvas, double x, double y, {required double angle, required double size, required Paint paint}) {
    final path = Path();
    path.moveTo(x, y);
    path.lineTo(
      x + size * cos(angle - 0.5),
      y + size * sin(angle - 0.5),
    );
    path.lineTo(
      x + size * cos(angle + 0.5),
      y + size * sin(angle + 0.5),
    );
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavyTimelinePainter old) => old.color != color;
}

class _MobileTimelinePainter extends CustomPainter {
  final Color color;
  _MobileTimelinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double x = size.width - 30;
    path.moveTo(x, 30);
    path.lineTo(x, size.height - 30);

    _drawDashedPath(canvas, path, paint, dashLen: 6, gapLen: 5);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashLen,
    required double gapLen,
  }) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashLen : gapLen;
        if (draw) {
          final extracted = metric.extractPath(distance, distance + len);
          canvas.drawPath(extracted, paint);
        }
        distance += len;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MobileTimelinePainter old) => old.color != color;
}

class _BranchData {
  final String name;
  final String city;
  final String phone;
  final String address;
  const _BranchData({
    required this.name,
    required this.city,
    required this.phone,
    required this.address,
  });
}
