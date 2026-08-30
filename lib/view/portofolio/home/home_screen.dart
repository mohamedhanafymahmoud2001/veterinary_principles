import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/section_header.dart';
import '../../../compnanet/animated_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _heroController;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _heroFade = CurvedAnimation(parent: _heroController, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroController, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _heroController.forward();
    });
  }

  @override
  void dispose() {
    _heroController.dispose();
    _scrollController.dispose();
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
            const AppNavbar(currentIndex: 0),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    _buildHeroSection(),
                    _buildAboutSection(),
                    _buildFeaturesSection(),
                    _buildServicesSection(),
                    _buildArticlesSection(),
                    _buildTestimonialsSection(),
                    _buildCtaBanner(),
                    _buildAppDownloadSection(),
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
  // 1. HERO SECTION
  // ─────────────────────────────────────────────
  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: 520,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/Cover.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.95),
              AppColors.primary.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: FadeTransition(
                opacity: _heroFade,
                child: SlideTransition(
                  position: _heroSlide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'مرحباً بكم في مركزنا البيطري',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'رعاية متكاملة لحيوانك من خلال خدماتنا المتخصصة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 17,
                            color: Colors.white70,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _HeroCTAButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSocialIcon(Icons.facebook),
                    const SizedBox(height: 16),
                    _buildSocialIcon(Icons.camera_alt_outlined),
                    const SizedBox(height: 16),
                    _buildSocialIcon(Icons.alternate_email),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 30,
              bottom: 30,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/images/Google Maps.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "نتشرف بزيارتك لنا في فروعنا",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'TajawalM',
                            fontSize: 13,
                            // fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // const Text(
                        //   "المملكه العربية السعودية",
                        //   style: TextStyle(
                        //     color: Colors.white70,
                        //     fontFamily: 'TajawalR',
                        //     fontSize: 10,
                        //   ),
                        // ),
                        // const SizedBox(height: 6),
                        // Row(
                        //   children: const [
                        //     Icon(Icons.apple, color: Colors.white, size: 14),
                        //     SizedBox(width: 8),
                        //     Icon(Icons.play_arrow_rounded, color: Colors.white, size: 14),
                        //   ],
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white54),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  // ─────────────────────────────────────────────
  // 2. ABOUT SECTION
  // ─────────────────────────────────────────────
  Widget _buildAboutSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 40),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 800;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _buildAboutImage()),
                const SizedBox(width: 48),
                Expanded(flex: 6, child: _buildAboutText()),
              ],
            );
          } else {
            return Column(
              children: [
                _buildAboutImage(),
                const SizedBox(height: 32),
                _buildAboutText(),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildAboutImage() {
    return AnimatedSection(
      delay: const Duration(milliseconds: 100),
      child: SizedBox(
        height: 340,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Yellow border box
            Positioned(
              right: 10,
              top: 10,
              bottom: 30,
              left: 60,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF5A623), width: 3),
                ),
              ),
            ),
            // Main Image
            Positioned(
              top: 20,
              right: 30,
              left: 40,
              bottom: 40,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(
                  'assets/images/center.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Smaller Image overlapping
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/center2.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutText() {
    return AnimatedSection(
      delay: const Duration(milliseconds: 250),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'نبذة عن الشركة',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 48,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'للرعاية البيطرية المتكاملة',
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 15,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'شركة المحتوى المشترك للخدمات الطبية البيطرية هي شركة متخصصة في تقديم أحدث الخدمات والتحاليل الطبية البيطرية من الفحوصات الطبية المتقدمة والتحاليل المخبرية الدقيقة ورعاية الثروة الحيوانية من خلال مختبر المبادئ البيطرية الحديثة والتكنولوجيا الطبية.',
            style: TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 14,
              color: AppColors.textGray,
              height: 1.9,
            ),
          ),
          const SizedBox(height: 32),
          // Stats Row (RTL displays from right to left: +200 on right, +8 center, 7/24 left)
          Row(
            children: [
              _buildStatBox(label: 'عميل سعيد', target: 200, suffix: '+'),
              const SizedBox(width: 16),
              _buildStatBox(label: 'سنوات من الخبرة', target: 8, prefix: '+'),
              const SizedBox(width: 16),
              _buildStatBox(
                label: 'فريق العناية',
                value: '7 / 24',
                isText: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    int? target,
    String prefix = '',
    String suffix = '',
    String? value,
    bool isText = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            isText
                ? Text(
                    value ?? '',
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  )
                : AnimatedCounter(
                    target: target ?? 0,
                    prefix: prefix,
                    suffix: suffix,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12,
                color: AppColors.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 3. FEATURES SECTION
  // ─────────────────────────────────────────────
  Widget _buildFeaturesSection() {
    final features = [
      _FeatureItem(
        number: '01',
        title: 'المختبر',
        desc: 'تحاليل وفحوصات مخبرية دقيقة وأجهزة حديثة',
      ),
      _FeatureItem(
        number: '02',
        title: 'العيادة',
        desc: 'رعاية متكاملة وعناية طبية متخصصة لحيوانك',
      ),
      _FeatureItem(
        number: '03',
        title: 'الصيدلية',
        desc: 'توفير الأدوية واللقاحات البيطرية ذات الجودة العالية',
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage('assets/images/System Services.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.25),
            BlendMode.darken,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'يوفر لك مختبر المبادئ البيطري :',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          // const SizedBox(height: 60),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: features.map((f) => _buildFeatureBox(f)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBox(_FeatureItem item) {
    return _HoverFeatureBox(item: item);
  }

  // ─────────────────────────────────────────────
  // 4. SERVICES SECTION
  // ─────────────────────────────────────────────
  Widget _buildServicesSection() {
    final services = [
      _ServicePlan(
        title: 'الفحص الشامل',
        price: '3000',
        features: [
          'فحص دم شامل للحيوان',
          'تحليل البول والبراز',
          'فحص بالأشعة والسونار',
          'استشارة بيطرية متخصصة',
          'تقرير طبي مفصل',
        ],
      ),
      _ServicePlan(
        title: 'تحليل المالطية',
        price: '2300',
        features: [
          'فحص الأجسام المضادة السريع',
          'تقرير معتمد خلال 24 ساعة',
          'استشارة بيطرية متخصصة',
          'متابعة دورية مجانية',
          'خصم 5% على الزيارة القادمة',
        ],
      ),
      _ServicePlan(
        title: 'خدمة الفحص الشامل',
        price: '3000',
        features: [
          'فحص دم شامل للحيوان',
          'تحليل البول والبراز',
          'فحص بالأشعة والسونار',
          'استشارة بيطرية متخصصة',
          'تقرير طبي مفصل',
        ],
      ),
      _ServicePlan(
        title: 'تحليل التزريع البكتيري وحساسية المضادات الحيوية',
        price: '3000',
        features: [
          'تزريع بكتيري للعينات',
          'تحديد نوع البكتيريا بدقة',
          'اختبار حساسية المضادات',
          'تقرير بالنتائج خلال 48 ساعة',
          'توصيات بالعلاج المناسب',
        ],
      ),
    ];

    return Container(
      color: AppColors.inputBackground,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 40),
      child: Column(
        children: [
          const SectionHeader(title: 'خدماتنا المميزة'),
          const SizedBox(height: 48),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: services.asMap().entries.map((entry) {
              return AnimatedSection(
                delay: Duration(milliseconds: 120 * entry.key),
                child: HoverCard(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildServiceCard(entry.value),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF27AE60),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 2,
            ),
            child: const Text(
              'مشاهدة جميع الخدمات',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(_ServicePlan plan) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                Text(
                  plan.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: plan.price,
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const TextSpan(
                        text: ' رس',
                        style: TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Features
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...plan.features.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF27AE60,
                            ).withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Color(0xFF27AE60),
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            f,
                            style: const TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 13,
                              color: AppColors.textGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'اطلب الخدمة الآن',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 5. ARTICLES SECTION
  // ─────────────────────────────────────────────
  Widget _buildArticlesSection() {
    final articles = [
      _ArticleItem(
        image: 'assets/images/Article.png',
        title: 'كيف تؤثر التغذية السليمة على الماشية؟',
        excerpt:
            'تلعب التغذية السليمة دوراً حاسماً في تعزيز الإنتاج الحيواني ومقاومة الأمراض...',
        date: '10 يناير 2025',
      ),
      _ArticleItem(
        image: 'assets/images/Article2.png',
        title: 'أبرز التحاليل التي يحتاجها مربي الثروة الحيوانية',
        excerpt:
            'هناك مجموعة من التحاليل الأساسية التي يجب إجراؤها بشكل دوري لضمان سلامة القطيع...',
        date: '10 يناير 2025',
      ),
      _ArticleItem(
        image: 'assets/images/Article3.png',
        title: 'أهمية التطعيمات في رعاية الحيوانات الأليفة',
        excerpt:
            'تعد التطعيمات خط الدفاع الأول لحماية حيوانك الأليف من الأمراض الفيروسية والعدوى...',
        date: '10 يناير 2025',
      ),
      _ArticleItem(
        image: 'assets/images/artecl.png',
        title: 'أهمية الفحوصات الدورية للحيوانات الأليفة',
        excerpt:
            'تساعد الفحوصات الدورية في الكشف المبكر عن المشاكل الصحية وعلاجها قبل تفاقمها...',
        date: '10 يناير 2025',
      ),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 40),
      child: Column(
        children: [
          const SectionHeader(
            title: 'أحدث المقالات',
            subtitle: 'آخر المقالات والأخبار البيطرية من فريقنا المتخصص',
          ),
          const SizedBox(height: 48),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 900;
              final bool isMedium = constraints.maxWidth >= 600;
              return Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: articles.asMap().entries.map((entry) {
                  double cardWidth = isWide
                      ? (constraints.maxWidth - 100) / 4
                      : isMedium
                      ? (constraints.maxWidth - 60) / 2
                      : constraints.maxWidth - 0;
                  cardWidth = cardWidth.clamp(220, 320);
                  return AnimatedSection(
                    delay: Duration(milliseconds: 120 * entry.key),
                    child: HoverCard(
                      borderRadius: BorderRadius.circular(14),
                      child: _buildArticleCard(entry.value, cardWidth),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF27AE60),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'عرض جميع المقالات',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleCard(_ArticleItem article, double width) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
                child: Image.asset(
                  article.image,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 10,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        article.date,
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 10,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  article.excerpt,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12,
                    color: AppColors.textGray,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () {},
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'اقرأ المزيد',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_back_ios,
                        size: 10,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 6. TESTIMONIALS SECTION
  // ─────────────────────────────────────────────
  Widget _buildTestimonialsSection() {
    final reviews = [
      _ReviewItem(
        name: 'محمد الحربي',
        review:
            'مختبر متميز وخدمة ممتازة، تعامل الأطباء راقي جداً والنتائج دقيقة وسريعة.',
        avatar: 'assets/images/Rectangle1.png',
        stars: 5,
      ),
      _ReviewItem(
        name: 'سارة القحطاني',
        review:
            'أنصح بالتعامل معهم، الدقة في المواعيد والاهتمام بالتفاصيل مريح جداً.',
        avatar: 'assets/images/Rectangle2.png',
        stars: 5,
      ),
      _ReviewItem(
        name: 'عبدالله الشمري',
        review:
            'الخدمة ممتازة والأسعار مناسبة جداً مقارنة بالجودة العالية والرعاية المقدمة.',
        avatar: 'assets/images/Rectangle3.png',
        stars: 5,
      ),
      _ReviewItem(
        name: 'نورة السبيعي',
        review:
            'أفضل مركز بيطري تعاملت معه، رعاية فائقة واهتمام حقيقي بالحيوان.',
        avatar: 'assets/images/Rectangle4.png',
        stars: 5,
      ),
    ];

    return Container(
      color: AppColors.inputBackground,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 40),
      child: Column(
        children: [
          const SectionHeader(title: 'آراء العملاء في خدماتنا'),
          const SizedBox(height: 48),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 900;
              if (isWide) {
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: reviews.asMap().entries.map((entry) {
                    return AnimatedSection(
                      delay: Duration(milliseconds: 120 * entry.key),
                      child: HoverCard(
                        borderRadius: BorderRadius.circular(16),
                        child: _buildReviewCard(entry.value),
                      ),
                    );
                  }).toList(),
                );
              } else {
                return SizedBox(
                  height: 240,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 20),
                    itemBuilder: (context, index) {
                      return AnimatedSection(
                        delay: Duration(milliseconds: 120 * index),
                        child: HoverCard(
                          borderRadius: BorderRadius.circular(16),
                          child: _buildReviewCard(reviews[index]),
                        ),
                      );
                    },
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF27AE60),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'المزيد',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(_ReviewItem review) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(
              review.stars,
              (_) => const Icon(Icons.star, color: Color(0xFFF5A623), size: 16),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            review.review,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 13,
              color: AppColors.textGray,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage(review.avatar),
              ),
              const SizedBox(width: 10),
              Text(
                review.name,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 7. CTA BANNER
  // ─────────────────────────────────────────────
  Widget _buildCtaBanner() {
    return CtaBanner(
      title: 'يسرنا استقبالكم في عياداتنا ومختبراتنا',
      subtitle:
          'تواصل مباشر مع الطاقم الطبي للاستشارات والحجز المباشر للحالات الحرجة',
      backgroundImage: 'assets/images/Article7.png',
      contacts: buildCtaContacts(),
    );
  }

  // ─────────────────────────────────────────────
  // 8. APP DOWNLOAD SECTION
  // ─────────────────────────────────────────────

  Widget _buildAppDownloadSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 40),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 800;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: _buildAppDownloadText()),
                const SizedBox(width: 48),
                Expanded(flex: 4, child: _buildAppMockup()),
              ],
            );
          } else {
            return Column(
              children: [
                _buildAppDownloadText(),
                const SizedBox(height: 32),
                _buildAppMockup(),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildAppDownloadText() {
    return AnimatedSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'استمتع بتجربة سريعة وسهلة\nمن خلال تطبيق الجوال',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'حمّل تطبيق مختبر المبادئ البيطري الآن واستمتع بجدولة مواعيدك، ومتابعة نتائج تحاليل حيوانك، '
            'والتواصل مع أطبائنا في أي وقت ومن أي مكان.',
            style: TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 14,
              color: AppColors.textGray,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              _buildStoreButton(
                icon: Icons.apple,
                label: 'App Store',
                sublabel: 'Download on the',
              ),
              _buildStoreButton(
                icon: Icons.play_arrow_rounded,
                label: 'Google Play',
                sublabel: 'Get it on',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoreButton({
    required IconData icon,
    required String label,
    required String sublabel,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sublabel,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppMockup() {
    return AnimatedSection(
      delay: const Duration(milliseconds: 200),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 40,
                spreadRadius: 4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('assets/images/Group.png', fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Hero CTA Button (stateful for hover)
// ─────────────────────────────────────────────
class _HeroCTAButton extends StatefulWidget {
  @override
  State<_HeroCTAButton> createState() => _HeroCTAButtonState();
}

class _HeroCTAButtonState extends State<_HeroCTAButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: _hovered
                ? const Color(0xFF219653)
                : const Color(0xFF27AE60),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: _hovered ? 8 : 4,
          ),
          child: const Text(
            'طلب الخدمة',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Data Models
// ─────────────────────────────────────────────
class _FeatureItem {
  final String number;
  final String title;
  final String desc;
  _FeatureItem({required this.number, required this.title, required this.desc});
}

class _ServicePlan {
  final String title;
  final String price;
  final List<String> features;
  _ServicePlan({
    required this.title,
    required this.price,
    required this.features,
  });
}

class _ArticleItem {
  final String image;
  final String title;
  final String excerpt;
  final String date;
  _ArticleItem({
    required this.image,
    required this.title,
    required this.excerpt,
    required this.date,
  });
}

class _ReviewItem {
  final String name;
  final String review;
  final String avatar;
  final int stars;
  _ReviewItem({
    required this.name,
    required this.review,
    required this.avatar,
    required this.stars,
  });
}

class _HoverFeatureBox extends StatefulWidget {
  final _FeatureItem item;
  const _HoverFeatureBox({required this.item});

  @override
  State<_HoverFeatureBox> createState() => _HoverFeatureBoxState();
}

class _HoverFeatureBoxState extends State<_HoverFeatureBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
    if (isHovered) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: _isHovered ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (context, hoverValue, child) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _FeatureBoxPainter(
                    color: AppColors.primary.withValues(alpha: 0.85),
                    borderColor: Colors.white.withValues(alpha: 0.2),
                    borderWidth: 1.0,
                    shineProgress: _controller.value,
                    hoverProgress: hoverValue,
                  ),
                  child: child,
                );
              },
              child: child,
            );
          },
          child: ClipPath(
            clipper: _FeatureBoxClipper(),
            child: Container(
              width: 250,
              height: 200,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.number,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    widget.item.title,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      widget.item.desc,
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.6,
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
}

class _FeatureBoxClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final double w = size.width;
    final double h = size.height;
    const double notchWidth = 30.0;
    const double notchHeight = 15.0;

    path.moveTo(0, 0);
    path.lineTo(w / 2 - notchWidth / 2, 0);
    path.lineTo(w / 2, notchHeight);
    path.lineTo(w / 2 + notchWidth / 2, 0);
    path.lineTo(w, 0);
    path.lineTo(w, h);
    path.lineTo(w / 2 + notchWidth / 2, h);
    path.lineTo(w / 2, h - notchHeight);
    path.lineTo(w / 2 - notchWidth / 2, h);
    path.lineTo(0, h);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _FeatureBoxPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double shineProgress;
  final double hoverProgress;

  _FeatureBoxPainter({
    required this.color,
    required this.borderColor,
    this.borderWidth = 1.0,
    required this.shineProgress,
    required this.hoverProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    const double notchWidth = 30.0;
    const double notchHeight = 15.0;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(w / 2 - notchWidth / 2, 0);
    path.lineTo(w / 2, notchHeight);
    path.lineTo(w / 2 + notchWidth / 2, 0);
    path.lineTo(w, 0);
    path.lineTo(w, h);
    path.lineTo(w / 2 + notchWidth / 2, h);
    path.lineTo(w / 2, h - notchHeight);
    path.lineTo(w / 2 - notchWidth / 2, h);
    path.lineTo(0, h);
    path.close();

    // Draw custom smooth drop shadow on hover
    if (hoverProgress > 0.0) {
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.18 * hoverProgress)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10.0 * hoverProgress);

      canvas.save();
      canvas.translate(0, 5.0 * hoverProgress);
      canvas.drawPath(path, shadowPaint);
      canvas.restore();
    }

    // Draw background
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);

    // Draw moving shine/shimmer effect on hover
    if (shineProgress > 0.0 && shineProgress < 1.0) {
      final double sweepOffset = -w + (2 * w * shineProgress);
      final shinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.4),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.4, 0.5, 0.6],
        ).createShader(Rect.fromLTWH(sweepOffset, 0, w, h))
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, shinePaint);
    }

    // Draw border
    if (borderWidth > 0 && borderColor != Colors.transparent) {
      final borderPaint = Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FeatureBoxPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.shineProgress != shineProgress ||
        oldDelegate.hoverProgress != hoverProgress;
  }
}
