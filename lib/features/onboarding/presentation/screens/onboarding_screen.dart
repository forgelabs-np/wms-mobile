import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Onboarding carousel — built from the provided design screens
/// (design/onboarding/screen1..6.png).
///
/// The designs came from a template mockup, so the copy was adapted to the
/// WMS product while keeping the exact visual layout, colors and
/// illustrations. Swap any string below to change wording.
///
/// Responsive: illustration height scales with the screen, every content
/// area fills the viewport when there's room but scrolls when space is
/// tight, and text/padding adapt to small and wide screens.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _illustrations = [
    'assets/images/onboarding/illustration_1.png',
    'assets/images/onboarding/illustration_2.png',
    'assets/images/onboarding/illustration_3.png',
    'assets/images/onboarding/illustration_5.png',
  ];

  final PageController _controller = PageController();
  int _currentPage = 0;
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode every illustration up front so swiping never waits on images.
    if (!_precached) {
      _precached = true;
      for (final asset in _illustrations) {
        precacheImage(AssetImage(asset), context);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Skip is shown over the illustration: white on the green slides
    // (0 and 2), brand green on the light slide (1).
    final skipColor = _currentPage == 1 ? _kPrimary : Colors.white;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _controller,
              // Build the next page before it's swiped into view.
              allowImplicitScrolling: true,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [
                _WelcomeSlide(activeDot: _currentPage, onNext: () => _goToPage(1)),
                _PromiseSlide(activeDot: _currentPage, onNext: () => _goToPage(2)),
                _ServicesSlide(activeDot: _currentPage, onNext: () => _goToPage(3)),
                _AppearanceSlide(activeDot: _currentPage, onNext: () => _goToPage(4)),
                _HeroSlide(activeDot: _currentPage),
                const _RegistrationStepsSlide(),
              ],
            ),
            // Skip (the designs show it on the first three slides).
            if (_currentPage < 3)
              Positioned(
                top: 8,
                right: 16,
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  style: TextButton.styleFrom(foregroundColor: skipColor),
                  child: const Text('Skip'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Layout metrics derived from the screen size ------------------------------
class _Metrics {
  const _Metrics({
    required this.height,
    required this.isShort,
    required this.isWide,
    required this.hPad,
    required this.headlineSize,
  });

  final double height;

  /// Short screen (small phones / landscape) — use compact spacing + fonts.
  final bool isShort;

  /// Wide screen (tablet) — cap content width for readability.
  final bool isWide;

  final double hPad;
  final double headlineSize;

  static _Metrics of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isShort = size.height < 620;
    final isWide = size.width > 520;
    return _Metrics(
      height: size.height,
      isShort: isShort,
      isWide: isWide,
      hPad: isWide ? 48 : 28,
      headlineSize: isShort ? 24 : 28,
    );
  }

  /// Illustration height as a fraction of the screen, clamped to safe bounds.
  double illustrationHeight(double fraction, {double min = 140, double max = 400}) {
    return (height * fraction).clamp(min, max);
  }
}

/// Shared bits ---------------------------------------------------------------

class _SlideDots extends StatelessWidget {
  const _SlideDots({required this.active, this.color = _kActiveDot});

  final int active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active ? color : _kInactiveDot,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

/// Compact pill button matching the designs' small "Next" button.
class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(120, 46),
        padding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      child: Text(label),
    );
  }
}

/// Fills the viewport with its child when there's room (so [Spacer]s push
/// content apart) but scrolls when the content doesn't fit. Never overflows.
class _ScrollableContent extends StatelessWidget {
  const _ScrollableContent({
    required this.child,
    this.hPad = 28,
    this.isWide = false,
  });

  final Widget child;
  final double hPad;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    const bottomPad = 24.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, bottomPad),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - bottomPad,
                maxWidth: isWide ? 560 : double.infinity,
              ),
              child: IntrinsicHeight(child: child),
            ),
          ),
        );
      },
    );
  }
}

/// Green top section with the design's illustration, white bottom section
/// with title/body/dots/button (slides 1 & 3 share this layout).
class _IllustrationSlide extends StatelessWidget {
  const _IllustrationSlide({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.activeDot,
    required this.onNext,
    this.lightBackground = false,
  });

  final String asset;
  final String title;
  final String subtitle;
  final String body;
  final int activeDot;
  final VoidCallback onNext;
  final bool lightBackground;

  @override
  Widget build(BuildContext context) {
    final m = _Metrics.of(context);
    final illustrationHeight = m.illustrationHeight(m.isShort ? 0.36 : 0.44);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // Illustration area.
        SizedBox(
          height: illustrationHeight,
          width: double.infinity,
          child: Container(
            color: lightBackground ? _kLightMint : _kPrimary,
            child: Image.asset(asset, fit: BoxFit.cover),
          ),
        ),
        // Text area — fills the viewport, scrolls instead of overflowing.
        Expanded(
          child: _ScrollableContent(
            hPad: m.hPad,
            isWide: m.isWide,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge?.copyWith(
                      fontSize: m.headlineSize,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge?.copyWith(
                      color: _kPrimary,
                      fontSize: m.headlineSize - 2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: _kBodyGray,
                      height: 1.5,
                      fontSize: m.isShort ? 14 : 16,
                    ),
                  ),
                  const Spacer(),
                  _SlideDots(
                    active: activeDot,
                    color: lightBackground ? _kPrimary : _kActiveDot,
                  ),
                  const SizedBox(height: 20),
                  _PillButton(label: 'Next', onPressed: onNext),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slide 1 — Welcome (design/onboarding/screen1.png) -------------------------
class _WelcomeSlide extends StatelessWidget {
  const _WelcomeSlide({required this.activeDot, required this.onNext});

  final int activeDot;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _IllustrationSlide(
      asset: 'assets/images/onboarding/illustration_1.png',
      title: 'Welcome to',
      subtitle: 'WMS Software',
      body: 'A modern waste management system that keeps '
          'your city clean and green.',
      activeDot: activeDot,
      onNext: onNext,
    );
  }
}

/// Slide 2 — Promise (design/onboarding/screen2.png) -------------------------
class _PromiseSlide extends StatelessWidget {
  const _PromiseSlide({required this.activeDot, required this.onNext});

  final int activeDot;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _IllustrationSlide(
      asset: 'assets/images/onboarding/illustration_2.png',
      title: 'Our Goal',
      subtitle: 'A Cleaner Environment',
      body: 'Report waste issues, schedule pickups and track '
          'collection — all in real time.',
      activeDot: activeDot,
      onNext: onNext,
      lightBackground: true,
    );
  }
}

/// Slide 3 — Services (design/onboarding/screen3.png) ------------------------
class _ServicesSlide extends StatelessWidget {
  const _ServicesSlide({required this.activeDot, required this.onNext});

  final int activeDot;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _IllustrationSlide(
      asset: 'assets/images/onboarding/illustration_3.png',
      title: 'All Services In',
      subtitle: 'One Place',
      body: 'Report waste, book doorstep pickups and follow your '
          'collection — everything in one app.',
      activeDot: activeDot,
      onNext: onNext,
    );
  }
}

/// Slide 4 — Appearance picker (design/onboarding/screen4.png) ---------------
class _AppearanceSlide extends StatefulWidget {
  const _AppearanceSlide({required this.activeDot, required this.onNext});

  final int activeDot;
  final VoidCallback onNext;

  @override
  State<_AppearanceSlide> createState() => _AppearanceSlideState();
}

class _AppearanceSlideState extends State<_AppearanceSlide> {
  int _selected = 0;

  static const _options = [
    (icon: Icons.light_mode_outlined, title: 'Light', subtitle: 'Bright and clean, ideal for daytime'),
    (icon: Icons.dark_mode_outlined, title: 'Dark', subtitle: 'Easy on the eyes, made for night'),
    (icon: Icons.brightness_auto_outlined, title: 'System', subtitle: 'Matches your device automatically'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = _Metrics.of(context);
    final textTheme = Theme.of(context).textTheme;

    return _ScrollableContent(
      hPad: m.hPad,
      isWide: m.isWide,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(flex: 1),
            Text(
              'Choose Your',
              textAlign: TextAlign.center,
              style: textTheme.headlineLarge?.copyWith(
                fontSize: m.headlineSize,
              ),
            ),
            Text(
              'Appearance',
              textAlign: TextAlign.center,
              style: textTheme.headlineLarge?.copyWith(
                color: _kPrimary,
                fontSize: m.headlineSize,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pick a look for the app — you can always switch it '
              'later in Settings.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: _kBodyGray,
                height: 1.5,
                fontSize: m.isShort ? 14 : 16,
              ),
            ),
            const SizedBox(height: 28),
            for (var i = 0; i < _options.length; i++) ...[
              _AppearanceCard(
                icon: _options[i].icon,
                title: _options[i].title,
                subtitle: _options[i].subtitle,
                selected: _selected == i,
                onTap: () => setState(() => _selected = i),
              ),
              const SizedBox(height: 12),
            ],
            const Spacer(flex: 2),
            _SlideDots(active: widget.activeDot),
            const SizedBox(height: 20),
            _PillButton(label: 'Next', onPressed: widget.onNext),
          ],
        ),
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected ? _kCardSelected : _kCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? _kPrimary : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: selected ? _kPrimary : _kBodyGray),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: _kBodyGray),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: _kPrimary, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 5 — Hero with Login/Register (design/onboarding/screen5.png) --------
class _HeroSlide extends StatelessWidget {
  const _HeroSlide({required this.activeDot});

  final int activeDot;

  @override
  Widget build(BuildContext context) {
    final m = _Metrics.of(context);
    final textTheme = Theme.of(context).textTheme;
    final illustrationHeight = m.illustrationHeight(0.40, min: 150, max: 320);

    return _ScrollableContent(
      hPad: m.hPad,
      isWide: m.isWide,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(
              'Waste Management System',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: _kPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(
              height: illustrationHeight,
              child: Center(
                child: Image.asset(
                  'assets/images/onboarding/illustration_5.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Smart. Simple. Sustainable.',
              textAlign: TextAlign.center,
              style: textTheme.headlineLarge?.copyWith(
                fontSize: m.headlineSize,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Report waste, schedule pickups and track collection from '
              'one place. Keep your city clean with just a few taps.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: _kBodyGray,
                height: 1.5,
                fontSize: m.isShort ? 14 : 16,
              ),
            ),
            const SizedBox(height: 24),
            _SlideDots(active: activeDot),
            const SizedBox(height: 20),
            Row(
              children: [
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
                const SizedBox(width: 16),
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
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Slide 6 — Registration steps (design/onboarding/screen6.png) --------------
class _RegistrationStepsSlide extends StatelessWidget {
  const _RegistrationStepsSlide();

  static const _steps = [
    (title: 'Verify Phone Number', subtitle: 'Enter your phone number to verify your account'),
    (title: 'OTP Verification', subtitle: 'Enter the OTP sent to your registered mobile number'),
    (title: 'Enter PIN', subtitle: 'Create a secure 4-digit PIN for your account'),
    (title: 'Confirm PIN', subtitle: 'Confirm your 4-digit PIN'),
    (title: 'Registration Complete', subtitle: 'Your registration will be complete and you can start using your account'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = _Metrics.of(context);
    final textTheme = Theme.of(context).textTheme;
    final headerHeight = m.illustrationHeight(0.26, min: 130, max: 220);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: headerHeight,
          child: Container(
            color: _kPrimary,
            padding: EdgeInsets.symmetric(horizontal: m.hPad),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your Registration',
                  style: textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontSize: m.headlineSize - 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'These are the steps you have to do',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    fontSize: m.isShort ? 13 : 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: m.hPad, vertical: 24),
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                _StepTile(
                  number: i + 1,
                  title: _steps[i].title,
                  subtitle: _steps[i].subtitle,
                  completed: i < 3,
                ),
                if (i < _steps.length - 1) const SizedBox(height: 18),
              ],
              const SizedBox(height: 24),
              _PillButton(
                label: 'Get Started',
                onPressed: () => context.go('/register'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.completed,
  });

  final int number;
  final String title;
  final String subtitle;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: completed ? _kPrimary : const Color(0xFFEDF0EF),
            shape: BoxShape.circle,
          ),
          child: completed
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : Text(
                  '$number',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: _kBodyGray),
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: _kBodyGray, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Design palette -------------------------------------------------------------

const Color _kPrimary = Color(0xFF00664F);
const Color _kLightMint = Color(0xFFF3F8F7);
const Color _kActiveDot = Color(0xFF2EA889);
const Color _kInactiveDot = Color(0xFFD9D9D9);
const Color _kBodyGray = Color(0xFF5E6263);
const Color _kCardBg = Color(0xFFF6F9F8);
const Color _kCardSelected = Color(0xFFE7F1FC);
