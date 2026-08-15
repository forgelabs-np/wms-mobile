import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/permission_service.dart';
import '../../../../app/config/theme.dart';

/// Permission opening screen — shown right after login/registration.
///
/// Asks for camera (waste report photos) and location (nearby pickups /
/// report address). The user can also skip and grant permissions later.
class PermissionRequestScreen extends StatefulWidget {
  const PermissionRequestScreen({super.key, this.service});

  /// Injectable for tests; defaults to the real [PermissionService].
  final PermissionService? service;

  @override
  State<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen> {
  late final PermissionService _service = widget.service ?? const PermissionService();

  bool _cameraGranted = false;
  bool _locationGranted = false;
  bool _cameraBusy = false;
  bool _locationBusy = false;

  bool get _allGranted => _cameraGranted && _locationGranted;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final camera = await _service.isCameraGranted();
    final location = await _service.isLocationGranted();
    if (!mounted) return;
    setState(() {
      _cameraGranted = camera;
      _locationGranted = location;
    });
  }

  Future<void> _requestCamera() async {
    setState(() => _cameraBusy = true);
    final granted = await _service.requestCamera();
    if (!mounted) return;
    setState(() {
      _cameraGranted = granted;
      _cameraBusy = false;
    });
  }

  Future<void> _requestLocation() async {
    setState(() => _locationBusy = true);
    final granted = await _service.requestLocation();
    if (!mounted) return;
    setState(() {
      _locationGranted = granted;
      _locationBusy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Green header.
            Container(
              height: 190,
              decoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shield_outlined,
                      color: Colors.white, size: 44),
                  const SizedBox(height: 12),
                  Text(
                    'Enable Permissions',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'We need a few permissions to help you report waste.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    _PermissionCard(
                      icon: Icons.photo_camera_outlined,
                      title: 'Camera',
                      description:
                          'Take photos of waste to attach to your reports.',
                      granted: _cameraGranted,
                      busy: _cameraBusy,
                      onAllow: _requestCamera,
                    ),
                    const SizedBox(height: 16),
                    _PermissionCard(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                      description:
                          'Show nearby pickups and attach your address to reports.',
                      granted: _locationGranted,
                      busy: _locationBusy,
                      onAllow: _requestLocation,
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _allGranted
                          ? () => context.go('/home')
                          : null,
                      child: const Text('Continue'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('Skip for now'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.granted,
    required this.busy,
    required this.onAllow,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool granted;
  final bool busy;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: granted ? const Color(0xFFEAF6F0) : const Color(0xFFF6F9F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: granted ? AppTheme.secondaryColor : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: granted
                  ? AppTheme.secondaryColor
                  : const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: granted ? Colors.white : AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: const Color(0xFF5E6263), height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (granted)
            const Icon(Icons.check_circle, color: AppTheme.primaryColor)
          else if (busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(onPressed: onAllow, child: const Text('Allow')),
        ],
      ),
    );
  }
}
