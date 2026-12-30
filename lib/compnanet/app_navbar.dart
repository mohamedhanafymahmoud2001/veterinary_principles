import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/clinic_identity.dart';
import '../prov/auth_provider.dart';
import '../prov/language_provider.dart';
import 'app_colors.dart';
import 'app_localizations.dart';

class AppNavbar extends StatefulWidget {
  final int currentIndex;

  const AppNavbar({super.key, this.currentIndex = 0});

  @override
  State<AppNavbar> createState() => _AppNavbarState();
}

class _AppNavbarState extends State<AppNavbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateTo(BuildContext context, int index) {
    if (index == widget.currentIndex) return;
    const routes = {
      0: '/home',
      1: '/about',
      2: '/services',
      3: '/blog',
      4: '/contact',
    };
    final route = routes[index] ?? '/home';
    Navigator.of(context).pushReplacementNamed(route);
  }

  T? _maybeWatch<T>(BuildContext context) {
    try {
      return context.watch<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 850;
    final langProv = _maybeWatch<LanguageProvider>(context);
    final authProv = _maybeWatch<AuthProvider>(context);
    final bool isLoggedIn = authProv?.isAuthenticated ?? false;

    final List<_NavItem> items = [
      _NavItem(label: context.translate('nav_home'), index: 0),
      _NavItem(label: context.translate('nav_about'), index: 1),
      _NavItem(label: context.translate('nav_services'), index: 2),
      _NavItem(label: context.translate('nav_blog'), index: 3),
      _NavItem(label: context.translate('nav_contact'), index: 4),
    ];

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 64,
            padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 12),
            child: Row(
              children: [
                // Logo + Name (clickable to go Home)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _navigateTo(context, 0),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.pets_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: isWide ? 10 : 6),
                        if (isWide)
                          const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ClinicIdentity.nameAr,
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 13,
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                ClinicIdentity.nameEn,
                                style: TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 9,
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Nav Items + Actions (scaled down cleanly on narrow phones)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isWide)
                          Row(
                            children: items.map((item) {
                              final bool isActive = item.index == widget.currentIndex;
                              return _NavButton(
                                label: item.label,
                                isActive: isActive,
                                onTap: () => _navigateTo(context, item.index),
                              );
                            }).toList(),
                          )
                        else
                          _MobileMenuButton(
                            items: items,
                            currentIndex: widget.currentIndex,
                            onNavigate: (index) => _navigateTo(context, index),
                          ),
                        if (langProv != null) ...[
                          const SizedBox(width: 4),
                          Tooltip(
                            message: langProv.isArabic ? 'English' : 'العربية',
                            child: InkWell(
                              onTap: langProv.toggleLanguage,
                              borderRadius: BorderRadius.circular(18),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                child: Text(
                                  langProv.isArabic ? 'EN' : 'AR',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(width: isWide ? 8 : 4),
                        _BookButton(
                          isLoggedIn: isLoggedIn,
                          onTap: () {
                            if (isLoggedIn) {
                              _navigateTo(context, 4);
                            } else {
                              Navigator.of(context).pushNamed('/login');
                            }
                          },
                        ),
                        if (isLoggedIn) ...[
                          if (authProv?.currentUserRole != 'عميل') ...[
                            const SizedBox(width: 6),
                            _ErpButton(
                              onTap: () => Navigator.of(context).pushNamed('/erp'),
                            ),
                          ],
                          const SizedBox(width: 6),
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).pushNamed('/profile'),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_outline,
                                  color: AppColors.primary,
                                  size: 19,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: widget.isActive ? 'TajawalM' : 'TajawalR',
              fontSize: 13.5,
              color: (widget.isActive || _hovered) ? AppColors.primary : AppColors.textDark,
              fontWeight: widget.isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookButton extends StatefulWidget {
  final bool isLoggedIn;
  final VoidCallback onTap;
  const _BookButton({required this.isLoggedIn, required this.onTap});

  @override
  State<_BookButton> createState() => _BookButtonState();
}

class _BookButtonState extends State<_BookButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final String label =
        context.translate(widget.isLoggedIn ? 'nav_book_now' : 'nav_login');
    final Color buttonColor = widget.isLoggedIn
        ? (_hovered ? const Color(0xFF219653) : const Color(0xFF27AE60))
        : (_hovered ? const Color(0xFF5D0909) : AppColors.primary);
    final Color shadowColor = widget.isLoggedIn ? const Color(0xFF27AE60) : AppColors.primary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErpButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ErpButton({required this.onTap});

  @override
  State<_ErpButton> createState() => _ErpButtonState();
}

class _ErpButtonState extends State<_ErpButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [const Color(0xFF4A0505), const Color(0xFF7A0C0C)]
                  : [const Color(0xFF7A0C0C), const Color(0xFF9B1212)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7A0C0C).withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.grid_view_rounded, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text(
                context.translate('nav_erp_panel'),
                style: const TextStyle(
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

class _MobileMenuButton extends StatelessWidget {
  final List<_NavItem> items;
  final int currentIndex;
  final void Function(int) onNavigate;

  const _MobileMenuButton({
    required this.items,
    required this.currentIndex,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.menu, color: AppColors.textDark),
      color: Colors.white,
      onSelected: onNavigate,
      itemBuilder: (context) => items.map((item) {
        final bool isActive = item.index == currentIndex;
        return PopupMenuItem<int>(
          value: item.index,
          child: Text(
            item.label,
            style: TextStyle(
              fontFamily: 'TajawalM',
              color: isActive ? AppColors.primary : AppColors.textDark,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NavItem {
  final String label;
  final int index;
  _NavItem({required this.label, required this.index});
}
