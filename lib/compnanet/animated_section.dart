import 'dart:async';
import 'package:flutter/material.dart';

/// A widget that animates its child into view when scrolled into the viewport.
/// Supports fade-in + slide-up with configurable delay.
class AnimatedSection extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slideDistance;

  const AnimatedSection({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.slideDistance = 24.0,
  });

  @override
  State<AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<AnimatedSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _slideAnim;
  bool _isVisible = false;
  ScrollPosition? _scrollPosition;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<double>(
      begin: widget.slideDistance,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subscribeToScroll();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _unsubscribeFromScroll();
    _controller.dispose();
    super.dispose();
  }

  void _subscribeToScroll() {
    _unsubscribeFromScroll();
    try {
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable != null) {
        _scrollPosition = scrollable.position;
        _scrollPosition?.addListener(_checkVisibility);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _checkVisibility();
        });
      } else {
        _animateIn();
      }
    } catch (_) {
      _animateIn();
    }
  }

  void _unsubscribeFromScroll() {
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = null;
  }

  void _checkVisibility() {
    if (!mounted || _isVisible) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;
    if (!renderObject.hasSize) return;

    try {
      final translation = renderObject.getTransformTo(null).getTranslation();
      final double elementTop = translation.y;
      final double screenHeight = MediaQuery.of(context).size.height;

      if (elementTop < screenHeight * 0.92 && elementTop > -renderObject.size.height) {
        _animateIn();
      }
    } catch (_) {
      _animateIn();
    }
  }

  void _animateIn() {
    if (_isVisible) return;
    _isVisible = true;
    _unsubscribeFromScroll();
    _delayTimer?.cancel();
    _delayTimer = Timer(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnim.value,
          child: Transform.translate(
            offset: Offset(0, _slideAnim.value),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Animates a counter from 0 to a target value.
class AnimatedCounter extends StatefulWidget {
  final int target;
  final String suffix;
  final String prefix;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.target,
    this.suffix = '',
    this.prefix = '',
    this.style,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isVisible = false;
  ScrollPosition? _scrollPosition;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = Tween<double>(begin: 0, end: widget.target.toDouble())
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.target.toDouble(),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      if (_isVisible) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subscribeToScroll();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _unsubscribeFromScroll();
    _controller.dispose();
    super.dispose();
  }

  void _subscribeToScroll() {
    _unsubscribeFromScroll();
    try {
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable != null) {
        _scrollPosition = scrollable.position;
        _scrollPosition?.addListener(_checkVisibility);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _checkVisibility();
        });
      } else {
        _animateIn();
      }
    } catch (_) {
      _animateIn();
    }
  }

  void _unsubscribeFromScroll() {
    _scrollPosition?.removeListener(_checkVisibility);
    _scrollPosition = null;
  }

  void _checkVisibility() {
    if (!mounted || _isVisible) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;
    if (!renderObject.hasSize) return;

    try {
      final translation = renderObject.getTransformTo(null).getTranslation();
      final double elementTop = translation.y;
      final double screenHeight = MediaQuery.of(context).size.height;

      if (elementTop < screenHeight * 0.92 && elementTop > -renderObject.size.height) {
        _animateIn();
      }
    } catch (_) {
      _animateIn();
    }
  }

  void _animateIn() {
    if (_isVisible) return;
    _isVisible = true;
    _unsubscribeFromScroll();
    _delayTimer?.cancel();
    _delayTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Text(
          '${widget.prefix}${_animation.value.toInt()}${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}

/// Staggered list animation - animates children one by one.
class StaggeredList extends StatefulWidget {
  final List<Widget> children;
  final Duration itemDelay;
  final Duration itemDuration;

  const StaggeredList({
    super.key,
    required this.children,
    this.itemDelay = const Duration(milliseconds: 120),
    this.itemDuration = const Duration(milliseconds: 500),
  });

  @override
  State<StaggeredList> createState() => _StaggeredListState();
}

class _StaggeredListState extends State<StaggeredList>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _fadeAnims;
  late List<Animation<double>> _slideAnims;
  final List<Timer> _delayTimers = [];

  @override
  void initState() {
    super.initState();
    _initStaggerAnimations();
  }

  void _initStaggerAnimations() {
    _controllers = List.generate(
      widget.children.length,
      (i) => AnimationController(vsync: this, duration: widget.itemDuration),
    );
    _fadeAnims = _controllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();
    _slideAnims = _controllers
        .map(
          (c) => Tween<double>(begin: 24.0, end: 0.0)
              .animate(CurvedAnimation(parent: c, curve: Curves.easeOut)),
        )
        .toList();

    for (int i = 0; i < _controllers.length; i++) {
      final timer = Timer(widget.itemDelay * i, () {
        if (mounted && i < _controllers.length) {
          _controllers[i].forward();
        }
      });
      _delayTimers.add(timer);
    }
  }

  void _disposeStaggerResources() {
    for (final t in _delayTimers) {
      t.cancel();
    }
    _delayTimers.clear();
    for (final c in _controllers) {
      c.dispose();
    }
  }

  @override
  void didUpdateWidget(covariant StaggeredList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _disposeStaggerResources();
      _initStaggerAnimations();
    }
  }

  @override
  void dispose() {
    _disposeStaggerResources();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(widget.children.length, (i) {
        return AnimatedBuilder(
          animation: _controllers[i],
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnims[i].value,
              child: Transform.translate(
                offset: Offset(0, _slideAnims[i].value),
                child: child,
              ),
            );
          },
          child: widget.children[i],
        );
      }),
    );
  }
}

/// A hover-animated card that lifts on hover.
class HoverCard extends StatefulWidget {
  final Widget child;
  final double elevation;
  final BorderRadius borderRadius;
  final MouseCursor cursor;

  const HoverCard({
    super.key,
    required this.child,
    this.elevation = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.cursor = MouseCursor.defer,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _elevationAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.025).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _elevationAnim = Tween<double>(begin: 2, end: widget.elevation).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Material(
              elevation: _elevationAnim.value,
              borderRadius: widget.borderRadius,
              color: Colors.transparent,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Shimmer loading effect placeholder.
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (_animation.value - 0.3).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.3).clamp(0.0, 1.0),
              ],
              colors: const [
                Color(0xFFE8E8E8),
                Color(0xFFF5F5F5),
                Color(0xFFE8E8E8),
              ],
            ),
          ),
        );
      },
    );
  }
}
