import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Onboarding — a single fixed frame (illustration area + text area) where
/// only the slide content cross-fades, so every transition is smooth and
/// every slide is the same size. The dots + primary action live in a fixed
/// bottom bar that never moves, and "Skip" floats over the green header.
///
/// Slides: Welcome → Our Goal → All Services → CTA (Login / Register).
/// The old "appearance picker" and "registration steps" slides were template
/// remnants (the picker wasn't wired to theming and the steps duplicated the
/// actual register screen), so they were dropped to keep the flow coherent.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _SlideData {
  const _SlideData({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String asset;
  final String title;
  final String subtitle;
  final String body;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = <_SlideData>[
    _SlideData(
      asset: 'assets/images/onboarding/illustration_1.png',
      title: 'Welcome to',
      subtitle: 'WMS Software',
      body:
          'A modern waste management system that keeps your city clean and '
          'green.',
    ),
    _SlideData(
      asset: 'assets/images/onboarding/illustration_2.png',
      title: 'Our Goal',
      subtitle: 'A Cleaner Environment',
      body:
          'Report waste issues, schedule pickups and track collection — all '
          'in real time.',
    ),
    _SlideData(
      asset: 'assets/images/onboarding/illustration_3.png',
      title: 'All Services In',
      subtitle: 'One Place',
      body:
          'Report waste, book doorstep pickups and follow your collection — '
          'everything in one app.',
    ),
    _SlideData(
      asset: 'assets/images/onboarding/illustration_5.png',
      title: 'Smart. Simple. Sustainable.',
      subtitle: '',
      body:
          'Report waste, schedule pickups and track collection from one '
          'place. Keep your city clean with just a few taps.',
    ),
  ];

  int _current = 0;

  /// 1 = going forward (content enters from the right), -1 = going back.
  int _direction = 1;
  bool _precached = false;

  bool get _isLast => _current == _slides.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    for (final slide in _slides) {
      precacheImage(AssetImage(slide.asset), context);
    }
  }

  void _goTo(int index) {
    if (index < 0 || index >= _slides.length) return;
    setState(() {
      _direction = index > _current ? 1 : -1;
      _current = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final metrics = _Metrics.from(constraints);
            final slide = _slides[_current];
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity < -250) {
                      _goTo(_current + 1);
                    } else if (velocity > 250) {
                      _goTo(_current - 1);
                    }
                  },
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Content — same frame every slide; only the content
                          // cross-fades (no whole-screen movement).
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: metrics.hPad,
                              ),
                              child: ClipRect(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 360),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  layoutBuilder:
                                      (currentChild, previousChildren) {
                                        return Stack(
                                          alignment: Alignment.topCenter,
                                          fit: StackFit.expand,
                                          children: [
                                            ...previousChildren,
                                            if (currentChild != null)
                                              currentChild,
                                          ],
                                        );
                                      },
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: Offset(0.15 * _direction, 0),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _SlideFrame(
                                    key: ValueKey(_current),
                                    slide: slide,
                                    metrics: metrics,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Fixed bottom bar — dots + primary action.
                          _BottomBar(
                            slideCount: _slides.length,
                            active: _current,
                            isLast: _isLast,
                            canGoBack: _current > 0,
                            onDotTap: _goTo,
                            onNext: () => _goTo(_current + 1),
                            onBack: () => _goTo(_current - 1),
                          ),
                        ],
                      ),
                      // Skip — sits over the green illustration, always visible.
                      Positioned(
                        top: 8,
                        right: 12,
                        child: TextButton(
                          onPressed: () => context.go('/login'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.20,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Skip'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Layout metrics derived from the available space.
class _Metrics {
  const _Metrics({
    required this.hPad,
    required this.illustrationHeight,
    required this.fontScale,
  });

  final double hPad;
  final double illustrationHeight;
  final double fontScale;

  static _Metrics from(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final isWide = width > 520;
    final isShort = height < 640;
    return _Metrics(
      hPad: isWide ? 48 : 24,
      illustrationHeight: (height * 0.42).clamp(150.0, 340.0),
      fontScale: isShort ? 0.9 : 1.0,
    );
  }
}

/// One slide: same-size illustration area on top, text below (scrolls only
/// when the screen is too short).
class _SlideFrame extends StatelessWidget {
  const _SlideFrame({super.key, required this.slide, required this.metrics});

  final _SlideData slide;
  final _Metrics metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: metrics.illustrationHeight,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: _kPrimary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Image.asset(
            slide.asset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        const SizedBox(height: 28),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontSize:
                        (theme.textTheme.headlineLarge?.fontSize ?? 28) *
                        metrics.fontScale,
                  ),
                ),
                if (slide.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    slide.subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: _kPrimary,
                      fontSize:
                          (theme.textTheme.headlineLarge?.fontSize ?? 28) *
                          metrics.fontScale,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _kBodyGray,
                    height: 1.5,
                    fontSize:
                        (theme.textTheme.bodyLarge?.fontSize ?? 16) *
                        metrics.fontScale,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Fixed bottom chrome: dots (consistent count, active highlighted & wider)
/// plus the primary action — "Next" on content slides, Login/Register on the
/// last one. The back control keeps the row layout stable on every slide.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.slideCount,
    required this.active,
    required this.isLast,
    required this.canGoBack,
    required this.onDotTap,
    required this.onNext,
    required this.onBack,
  });

  final int slideCount;
  final int active;
  final bool isLast;
  final bool canGoBack;
  final ValueChanged<int> onDotTap;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < slideCount; i++)
                GestureDetector(
                  onTap: () => onDotTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == active ? _kActiveDot : _kInactiveDot,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Back — hidden on the first slide, but the slot stays so the
              // row layout is identical on every slide.
              SizedBox(
                width: 52,
                height: 50,
                child: canGoBack
                    ? OutlinedButton(
                        onPressed: onBack,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Icon(Icons.arrow_back),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              if (isLast) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/login'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      side: const BorderSide(color: _kPrimary, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text('Login'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go('/register'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text('Register'),
                  ),
                ),
              ] else ...[
                const Spacer(),
                ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Next'),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// Design palette -------------------------------------------------------------

const Color _kPrimary = Color(0xFF00664F);
const Color _kActiveDot = Color(0xFF2EA889);
const Color _kInactiveDot = Color(0xFFD9D9D9);
const Color _kBodyGray = Color(0xFF5E6263);
