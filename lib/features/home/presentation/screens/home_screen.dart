import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';

/// Home dashboard — responsive version of design/homepage/image.png:
/// a green header (greeting + logout) over a full-bleed illustration, then a
/// search bar and quick-action cards centered in a max-width column so the
/// layout never overflows or stretches awkwardly on large screens.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _quickActions = [
    (icon: Icons.report_problem_outlined, title: 'Report Waste', subtitle: 'Report a waste issue in your area'),
    (icon: Icons.local_shipping_outlined, title: 'Schedule Pickup', subtitle: 'Book a doorstep collection'),
    (icon: Icons.route_outlined, title: 'Track Collection', subtitle: 'Follow your pickup status'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final userName = authState is AuthAuthenticated
        ? (authState.session.user.fullName?.isNotEmpty ?? false)
            ? authState.session.user.fullName!
            : 'Citizen'
        : 'Citizen';

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final headerHeight =
              (constraints.maxHeight * 0.30).clamp(200.0, 300.0);
          final hPad = constraints.maxWidth > 600 ? 32.0 : 20.0;
          return Column(
            children: [
              _buildHeader(context, ref, userName, headerHeight, hPad),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _SearchBar(),
                            const SizedBox(height: 24),
                            Text(
                              'Quick Actions',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: const Color(0xFF7A8380)),
                            ),
                            const SizedBox(height: 14),
                            for (final action in _quickActions) ...[
                              _ActionCard(
                                icon: action.icon,
                                title: action.title,
                                subtitle: action.subtitle,
                                onTap: () =>
                                    ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('${action.title} — coming soon'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Green header with the design illustration (design/homepage/image.png).
  /// Height and padding scale with the screen; the greeting row never
  /// overflows (name truncates instead).
  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    String userName,
    double height,
    double hPad,
  ) {
    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Color(0xFF00664F),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home/header_illustration.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
          // Greeting + actions overlay.
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad - 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person_outline, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning 👋',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  tooltip: 'Logout',
                  onPressed: () async {
                    await ref.read(authStateProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Search field — fully inset in the content area (nothing floats off
/// screen). Search isn't wired yet, so submitting shows a placeholder toast.
class _SearchBar extends StatefulWidget {
  const _SearchBar();

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _comingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Search coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _comingSoon(),
      decoration: InputDecoration(
        hintText: 'Search services, reports, pickups…',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          icon: const Icon(Icons.tune),
          tooltip: 'Filters',
          onPressed: _comingSoon,
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEAF6F0),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF00664F),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: const Color(0xFF5E6263)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF5E6263)),
            ],
          ),
        ),
      ),
    );
  }
}
