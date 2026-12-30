import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/animated_section.dart';
import 'package:veterinary_principles/compnanet/app_colors.dart';
import 'package:veterinary_principles/compnanet/app_footer.dart';
import 'package:veterinary_principles/compnanet/app_navbar.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'article_detail_screen.dart';

// ─────────────────────────────────────────────
// Data model
// ─────────────────────────────────────────────
class _ArticleData {
  final String image;
  final String title;
  final String excerpt;
  final String date;
  final String body;

  const _ArticleData({
    required this.image,
    required this.title,
    required this.excerpt,
    this.date = '2 April 2026',
    this.body = '',
  });
}

const String _articleBody1 = '''
تُعدّ الفحوصات الدورية للحيوانات الأليفة من الركائز الأساسية للحفاظ على صحتها ورصد أي أمراض أو مشكلات صحية قبل أن تتفاقم. فالكثير من الأمراض لا تُبدي أعراضاً واضحة في مراحلها الأولى، مما يجعل الفحص الدوري أمراً بالغ الأهمية.

أهمية الفحوصات الدورية للحيوانات الأليفة:
تُعدّ الفحوصات الدورية من الركائز الأساسية للحفاظ على صحة الحيوانات الأليفة ورصد الأمراض والمشكلات الصحية قبل أن تتفاقم. فالكثير من الأمراض لا تبدي أعراضاً واضحة في مراحلها الأولى، مما يجعل الكشف المبكر أمراً بالغ الأهمية.

يعتقد بعض أصحاب الحيوانات أليفة أن زيارة الطبيب البيطري تقتصر فقط على حالات المرض أو الإصابات. إلا أن الرعاية الوقائية تعتبر جزءاً لا يقل أهمية عن العلاج. فالفحص الدوري يمنح الطبيب فرصة لتقييم صحة الحيوان بشكل شامل وتتبع تاريخه الصحي ونموه وتطوره، والتأكد من أن جميع المؤشرات الصحية ضمن المعدلات الطبيعية.

خلال الزيارة الدورية، يقوم الطبيب البيطري بإجراء مجموعة من الفحوصات التي تشمل: قياس الوزن، ومعدل ضربات القلب، وحركة الجهاز التنفسي، بالإضافة إلى فحص الأذنين والأسنان والجلد والمعدة والحالة الغذائية للحيوان. وتساعد هذه الفحوصات البسيطة في الكشف المبكر عن الكثير من المشكلات الصحية قبل أن تتفاقم وتؤثر على جودة حياة الحيوان.

ومن المهمة أيضاً متابعة الوزن والحالة الغذائية للحيوان. فزيادة الوزن أو نقصانه قد يكون مؤشراً على وجود مشكلة صحية أو خلل في النظام الغذائي المناسب له، ويساعد الطبيب البيطري في تقديم التوصيات الغذائية المناسبة لضمان حصول الحيوان على التغذية الكاملة التي تتناسب مع عمره وجنسه ونشاطه وحالته الصحية العامة.

تلعب التحاليل المخبرية دوراً محورياً في برامج الفحص الدوري، حيث تُوفر معلومات دقيقة لا يمكن الحصول عليها بالكشف السريري وحده. فمن تحاليل الدم والبول والبراز يمكن الكشف عن الحيوية الداخلية، والكشف عن الالتهابات أو الطفيليات أو الأمراض المزمنة في مراحلها المبكرة. كما تساعد هذه التحاليل في تقييم فاعلية الأدوية المختلفة المطلوب إعطاؤها للحيوان.

وتعتبر الصحة النفسية للحيوان من الجوانب التي يتم تقييمها في برامج الرعاية المتكاملة. فكثيراً ما يتم إغفالها على الرغم من أن تأثيراتها تكون كبيراً على الصحة العامة. قد تؤدي الاضطرابات السلوكية والقلق والإجهاد إلى مشكلات صحية مختلفة وتقليم فترة الحياة بشكل عام.

كما تساهم الفحوصات المنتظمة في متابعة برامج التطعيمات المعتمدة من الأمراض المعدية وتقليل احتمالية الإصابة بالأمراض الخطيرة.

وزيارات زيادة أيضاً أهمية الفحوصات الدورية للحيوانات للوقاية من الأمراض المعدية المختلفة والحيوانات الطيور والسكري والقلب والمفاصل والعظام. كما تُسهم في الكشف المبكر عن الأمراض وعلاجها في الوقت المناسب قبل تحولها إلى حالات حرجة وتكلفة.

في علم الطب البيطري الحديث، أصبحت التحاليل المبكرة والكشف المنتظم أساسين في الحفاظ على صحة الحيوانات الأليفة. لذلك يُنصح بإجراء فحص خاص دوري مرة أو مرتين سنوياً على الأقل للحيوانات المسنة وبعد عمر الثلاثة سنوات للتأكد من سلامتها الصحية الكاملة.

وفي الختام، فإن الفحوصات الدورية ليست مجرد إجراء بيطري بسيط، بل هي استثمار حقيقي في صحة الحيوان الأليف وسعادته. من خلال هذه الفحوصات والمتابعة المستمرة، يمكن توفير برامج رعاية شاملة ومتكاملة تضمن له حياة أطول وأكثر صحة وسعادة.  
''';

const List<_ArticleData> _articleTemplates = [
  _ArticleData(
    image: 'assets/images/Article.png',
    title: 'أبرز العلامات التي تستدعي زيارة الطبيب البيطري',
    excerpt:
        'تعرّف على الأعراض والمؤشرات التي ينبغي أن تدفعك إلى استشارة طبيب بيطري متخصص في أسرع وقت ممكن للحفاظ على صحة حيوانك.',
    body: _articleBody1,
  ),
  _ArticleData(
    image: 'assets/images/Article2.png',
    title: 'أهمية التطعيمات في حماية الحيوانات الأليفة',
    excerpt:
        'تُعدّ التطعيمات درعاً واقية أساسية لحيوانك الأليف ضد الأمراض الخطيرة، وتسهم في بناء مناعة قوية تدوم طويلاً.',
    body: _articleBody1,
  ),
  _ArticleData(
    image: 'assets/images/Article3.png',
    title: 'أهمية الفحوصات الدورية للحيوانات الأليفة',
    excerpt:
        'الكشف المبكر عن الأمراض من خلال الفحوصات المنتظمة يُطيل عمر حيوانك ويقلل من تكاليف العلاج على المدى البعيد.',
    body: _articleBody1,
  ),
  _ArticleData(
    image: 'assets/images/Article6.png',
    title: 'كيف تختار الغذاء المناسب لحيوانك؟',
    excerpt:
        'التغذية السليمة هي ركيزة الصحة الجيدة لحيوانك الأليف. اكتشف كيف تختار الغذاء الأمثل وفق احتياجات كل فصيلة.',
    body: _articleBody1,
  ),
];

// Images pool to rotate through
const List<String> _imagePool = [
  'assets/images/Article.png',
  'assets/images/Article2.png',
  'assets/images/Article3.png',
  'assets/images/Article6.png',
  'assets/images/Article7.png',
  'assets/images/artecl.png',
];

// ─────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────
class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _headerAnimController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  Timer? _headerTimer;

  @override
  void initState() {
    super.initState();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    ));
    _headerTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) _headerAnimController.forward();
    });
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
    _scrollController.dispose();
    _headerAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      body: Column(
        children: [
          const AppNavbar(currentIndex: 3),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _buildPageHeader(),
                  _buildArticlesSection(context),
                  const AppFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page Header ──────────────────────────────
  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.darkBackground,
            AppColors.secondary,
            AppColors.primary,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 24),
      child: FadeTransition(
        opacity: _headerFade,
        child: SlideTransition(
          position: _headerSlide,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'المدونة والمقالات البيطرية',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'أحدث المقالات والنصائح من فريقنا البيطري المتخصص',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 17,
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 70,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Articles Grid Section ────────────────────
  Widget _buildArticlesSection(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    WebsiteSettingsProvider? webProv;
    try {
      webProv = context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      webProv = null;
    }

    final List<_ArticleData> allArticles = webProv != null
        ? webProv.articles.asMap().entries.map((entry) {
            final a = entry.value;
            final desc = (a['description'] ?? '').toString();
            final rawBody = (a['body'] ?? '').toString();
            return _ArticleData(
              image: (a['image'] ?? '').toString().isNotEmpty
                  ? a['image']!
                  : _imagePool[entry.key % _imagePool.length],
              title: (a['title'] ?? '').toString(),
              excerpt: desc,
              date: (a['date'] ?? '2 April 2026').toString(),
              body: rawBody.isNotEmpty ? rawBody : (desc.isNotEmpty ? desc : _articleBody1),
            );
          }).toList()
        : _articleTemplates;

    int columns;
    if (screenWidth >= 1100) {
      columns = 4;
    } else if (screenWidth >= 700) {
      columns = 2;
    } else {
      columns = 1;
    }

    final List<Widget> cardWidgets = allArticles.asMap().entries.map((entry) {
      final int index = entry.key;
      final _ArticleData article = entry.value;
      return AnimatedSection(
        delay: Duration(milliseconds: 80 * index),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: _ArticleCard(article: article),
        ),
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
      child: Column(
        children: [
          // Section header
          AnimatedSection(
            child: Column(
              children: [
                Text(
                  'المقالات والأخبار',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'آخر المقالات والأخبار البيطرية المتخصصة',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 15,
                    color: AppColors.textGray,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          _buildResponsiveGrid(cardWidgets, columns),
        ],
      ),
    );
  }

  Widget _buildResponsiveGrid(List<Widget> cards, int columns) {
    final List<Widget> rows = [];
    for (int i = 0; i < cards.length; i += columns) {
      final rowCards = cards.sublist(
        i,
        (i + columns) > cards.length ? cards.length : i + columns,
      );
      // If the last row has fewer cards, fill with Expanded spacers
      final List<Widget> rowChildren =
          rowCards.map<Widget>((c) => Expanded(child: c)).toList();
      if (rowChildren.length < columns) {
        for (int j = rowChildren.length; j < columns; j++) {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }
    return Column(children: rows);
  }
}

// ─────────────────────────────────────────────
// Article Card
// ─────────────────────────────────────────────
class _ArticleCard extends StatefulWidget {
  final _ArticleData article;
  const _ArticleCard({required this.article});

  @override
  State<_ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<_ArticleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnim;
  late Animation<double> _shadowAnim;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.028).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
    );
    _shadowAnim = Tween<double>(begin: 6, end: 22).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary
                        .withValues(alpha: _hoverController.value * 0.18),
                    blurRadius: _shadowAnim.value,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: 0.07 - _hoverController.value * 0.03),
                    blurRadius: _shadowAnim.value * 0.5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image with date badge
              Stack(
                children: [
                  // Article image
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Image.asset(
                      widget.article.image,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) => Container(
                        color: AppColors.inputBackground,
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            color: AppColors.textGray,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Subtle dark overlay on image
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Date badge — top right
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.article.date,
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Text(
                      widget.article.title,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Excerpt
                    Text(
                      widget.article.excerpt,
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 13,
                        color: AppColors.textGray,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFEEEEEE),
                    ),
                    const SizedBox(height: 12),

                    // "Read more" link
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ArticleDetailScreen(
                                article: ArticleDetailData(
                                  image: widget.article.image,
                                  title: widget.article.title,
                                  date: widget.article.date,
                                  body: widget.article.body.isNotEmpty
                                      ? widget.article.body
                                      : widget.article.excerpt,
                                ),
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 13,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'عرض المزيد',
                                style: const TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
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
  }
}
