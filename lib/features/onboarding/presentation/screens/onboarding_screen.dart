import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Onboarding carousel — built from the provided design screens
/// (design/onboarding/screen1..6.png).
///
/// The designs came from a template mockup, so the copy was adapted to the
/// WMS product while keeping the exact visual layout, colors and
/// illustrations. Swap any string below to change wording.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _controller,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [
                _WelcomeSlide(activeDot: _currentPage, onNext: () => _goToPage(1)),
                _PromiseSlide(activeDot: _currentPage, onNext: () => _goToPage(2)),
                _ServicesSlide(activeDot: _currentPage, onNext: () => _goToPage(3)),
                _AppearanceSlide(activeDot: _currentPage, onNext: () => _goToPage(4)),
                const _HeroSlide(activeDot: 4),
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
                  child: const Text('Skip'),
                ),
              ),
          ],
        ),
      ),
    );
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
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            width: double.infinity,
            color: lightBackground ? _kLightMint : _kPrimary,
            child: Image.asset(asset, fit: BoxFit.cover),
          ),
        ),
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: _kPrimary,
                        fontSize: 26,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: _kBodyGray,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 36),
                _SlideDots(
                  active: activeDot,
                  color: lightBackground ? _kPrimary : _kActiveDot,
                ),
                const SizedBox(height: 24),
                _PillButton(label: 'Next', onPressed: onNext),
              ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(flex: 1),
          Text(
            'Choose Your',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          Text(
            'Appearance',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineLarge
                ?.copyWith(color: _kPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            'Pick a look for the app — you can always switch it '
            'later in Settings.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: _kBodyGray, height: 1.5),
          ),
          const SizedBox(height: 32),
          for (var i = 0; i < _options.length; i++) ...[
            _AppearanceCard(
              icon: _options[i].icon,
              title: _options[i].title,
              subtitle: _options[i].subtitle,
              selected: _selected == i,
              onTap: () => setState(() => _selected = i),
            ),
            const SizedBox(height: 14),
          ],
          const Spacer(flex: 2),
          _SlideDots(active: widget.activeDot),
          const SizedBox(height: 20),
          _PillButton(label: 'Next', onPressed: widget.onNext),
        ],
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? _kCardSelected : _kCardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? _kPrimary : Colors.transparent,
            width: 2,
          ),
        ),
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
    );
  }
}

/// Slide 5 — Hero with Login/Register (design/onboarding/screen5.png) --------
class _HeroSlide extends StatelessWidget {
  const _HeroSlide({required this.activeDot});

  final int activeDot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            'Waste Management System',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: _kPrimary, fontWeight: FontWeight.w700),
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/images/onboarding/illustration_5.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Text(
            'Smart. Simple. Sustainable.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'Report waste, schedule pickups and track collection from '
            'one place. Keep your city clean with just a few taps.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: _kBodyGray, height: 1.5),
          ),
          const SizedBox(height: 28),
          _SlideDots(active: activeDot),
          const SizedBox(height: 24),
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
          const SizedBox(height: 32),
        ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: Container(
            color: _kPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your Registration',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'These are the steps you have to do',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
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
