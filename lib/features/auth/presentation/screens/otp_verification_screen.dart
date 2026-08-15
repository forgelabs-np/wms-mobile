import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failures.dart';
import '../providers/auth_provider.dart';

/// OTP entry screen with 6 separate digit boxes.
///
/// The actual input is a hidden [TextField] with
/// `AutofillHints.oneTimeCode`, so iOS/Android OTP autofill fills the code
/// directly (also handles paste). Auto-submits when 6 digits are entered.
///
/// Verifies via POST /api/v1/auth/otp/verify. There is no dedicated resend
/// endpoint in the API spec, so "Resend OTP" re-submits the pending
/// registration to trigger a fresh code.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends ConsumerState<OtpVerificationScreen> {
  static const _resendCooldown = 30;
  static const _otpLength = 6;

  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();
  Timer? _resendTimer;
  int _secondsLeft = _resendCooldown;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsLeft -= 1;
        if (_secondsLeft <= 0) timer.cancel();
      });
    });
  }

  void _onOtpChanged(String value) {
    setState(() {});
    if (value.length == _otpLength && !_submitting) {
      _verifyOtp(value);
    }
  }

  Future<void> _verifyOtp(String code) async {
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authStateProvider.notifier).verifyOtp(
            phoneNumber: widget.phone,
            otp: code,
          );
      if (!mounted) return;
      // Token stored — land on the permission opening screen first, then home.
      context.go('/permissions');
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureMessage(error))),
      );
      // Clear the digits so the user can retype the code.
      _otpController.clear();
      if (mounted) {
        setState(() {});
        _otpFocusNode.requestFocus();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendOtp() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authStateProvider.notifier).resendOtp();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('OTP resent to your phone.')),
      );
      _startResendCountdown();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entered = _otpController.text;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sms_outlined,
                    color: theme.colorScheme.onSecondary,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Verify OTP',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the 6-digit code sent to\n+977 ${widget.phone}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 40),
              // Invisible input captures typing, OTP autofill and paste;
              // the boxes below just render the current value.
              GestureDetector(
                onTap: () => _otpFocusNode.requestFocus(),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(_otpLength),
                        ],
                        onChanged: _onOtpChanged,
                        style: const TextStyle(fontSize: 24),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < _otpLength; i++)
                          _OtpBox(
                            digit: i < entered.length ? entered[i] : null,
                            active: _otpFocusNode.hasFocus &&
                                i == entered.length,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code? ",
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (_secondsLeft > 0)
                    Text(
                      'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _submitting ? null : _resendOtp,
                      child: const Text('Resend OTP'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.digit, required this.active});

  final String? digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active
            ? Theme.of(context).colorScheme.surface
            : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active
              ? const Color(0xFF00664F)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Text(
        digit ?? '',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: const Color(0xFF1B2B26),
            ),
      ),
    );
  }
}
