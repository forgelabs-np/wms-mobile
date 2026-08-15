import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// OTP entry screen with 6 separate digit boxes.
///
/// The actual input is a hidden [TextField] with
/// `AutofillHints.oneTimeCode`, so iOS/Android OTP autofill fills the code
/// directly (also handles paste). Auto-submits when 6 digits are entered.
///
/// MOCK: any 6-digit code succeeds and lands on the home placeholder. To be
/// wired to the real backend (`repository.verifyOtp`) once the API spec is
/// shared. For SMS User Consent autofill on older Android versions, add the
/// `sms_autofill` package later.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const _resendCooldown = 30;
  static const _otpLength = 6;

  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();
  Timer? _resendTimer;
  int _secondsLeft = _resendCooldown;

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
    if (value.length == _otpLength) {
      _verifyOtp(value);
    }
  }

  void _verifyOtp(String code) {
    // MOCK verification — replace with repository.verifyOtp(phone, code)
    // once the API spec is shared. Lands on the permission opening screen
    // first, then home.
    context.go('/permissions');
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
                      onPressed: _startResendCountdown, // MOCK resend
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
