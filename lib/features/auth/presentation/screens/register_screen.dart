import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config/theme.dart';
import '../../../../core/errors/failures.dart';
import '../providers/auth_provider.dart';

/// Register screen — restyled to match the signup design
/// (design/onboarding/signup.png) while keeping the WMS fields
/// (fullName, email, phoneNumber, password, municipalityId, wardId).
///
/// Submits to POST /api/v1/auth/register; on success the backend sends an OTP
/// and the screen hands off to the OTP verification screen. Municipality/ward
/// lists are hardcoded samples until a list endpoint is provided.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _Municipality {
  const _Municipality(this.id, this.name, this.wards);

  final int id;
  final String name;
  final List<int> wards;
}

const _municipalities = <_Municipality>[
  _Municipality(1, 'Kathmandu Metropolitan City', [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
  ]),
  _Municipality(2, 'Lalitpur Metropolitan City', [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
  ]),
  _Municipality(3, 'Pokhara Metropolitan City', [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    33,
  ]),
];

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _submitting = false;
  _Municipality? _municipality;
  int? _ward;

  static final _phonePattern = RegExp(r'^[6-9]\d{9}$');
  static final _emailPattern = RegExp(r'^[\w\.\-]+@[\w\-]+(\.[\w\-]+)+$');

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(authStateProvider.notifier)
          .register(
            fullName: _fullNameController.text.trim(),
            email: _emailController.text.trim(),
            phoneNumber: _phoneController.text.trim(),
            password: _passwordController.text,
            municipalityId: _municipality!.id,
            wardId: _ward!,
          );
      if (!mounted) return;
      final phone = _phoneController.text.trim();
      // Registration sent an OTP — verify it next.
      context.push('/otp?phone=${Uri.encodeQueryComponent(phone)}');
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(error))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Green header matching the signup design.
                Container(
                  height: 150,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'WMS',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Sign up',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF5E6263),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/login'),
                            child: const Text('Login'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('Full Name', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _fullNameController,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) => _formKey.currentState?.validate(),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(
                          hintText: 'Rabin Pyakurel',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      Text('Email', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (_) => _formKey.currentState?.validate(),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                        ),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'Enter your email';
                          if (!_emailPattern.hasMatch(value))
                            return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Text('Mobile Number', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        onChanged: (_) => _formKey.currentState?.validate(),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(
                          hintText: '9814312349',
                          prefixText: '+977  ',
                        ),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'Enter your mobile number';
                          if (!_phonePattern.hasMatch(value)) {
                            return 'Enter a valid 10-digit mobile number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Text('Password', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: (_) => _formKey.currentState?.validate(),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: InputDecoration(
                          hintText: 'Create a password',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                        ),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.isEmpty) return 'Enter a password';
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Text('Municipality', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      // MOCK dropdown — replace with fetched municipality list.
                      DropdownButtonFormField<_Municipality>(
                        initialValue: _municipality,
                        isExpanded: true,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(
                          hintText: 'Select municipality',
                        ),
                        items: [
                          for (final m in _municipalities)
                            DropdownMenuItem(value: m, child: Text(m.name)),
                        ],
                        onChanged: (m) {
                          setState(() {
                            _municipality = m;
                            _ward = null;
                          });
                          _formKey.currentState?.validate();
                        },
                        validator: (m) =>
                            m == null ? 'Select your municipality' : null,
                      ),
                      const SizedBox(height: 20),
                      Text('Ward Number', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      // MOCK dropdown — wards depend on the selected municipality.
                      DropdownButtonFormField<int>(
                        initialValue: _ward,
                        isExpanded: true,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(
                          hintText: 'Select ward',
                        ),
                        items: [
                          for (final w
                              in (_municipality?.wards ?? const <int>[]))
                            DropdownMenuItem(value: w, child: Text('Ward $w')),
                        ],
                        onChanged: _municipality == null
                            ? null
                            : (w) {
                                setState(() => _ward = w);
                                _formKey.currentState?.validate();
                              },
                        validator: (w) => w == null ? 'Select your ward' : null,
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        onPressed: _submitting ? null : _register,
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Register'),
                      ),
                    ],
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
