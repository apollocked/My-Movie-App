import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/animated_button.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/rate_limiter.dart';

import '../auth_input_field.dart';
import 'forgot_password_header.dart';
import 'success_message_card.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({super.key});

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSent = false;
  final _resetLimiter = RateLimiter(maxAttempts: 2, window: Duration(minutes: 2));

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_resetLimiter.isBlocked) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t.auth.errors.too_many_requests(_resetLimiter.window.inMinutes)),
      ));
      return;
    }
    _resetLimiter.recordAttempt();
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: _emailController.text.trim());
      if (mounted) setState(() => _isSent = true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message ?? t.common.error_title),
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
      key: _formKey,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        const ForgotPasswordHeader(),
        const SizedBox(height: 32),
        AuthInputField(
          controller: _emailController,
          label: t.auth.email,
          hint: t.auth.email_hint,
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onFieldSubmitted: (_) {
            if (!_isLoading) _sendResetEmail();
          },
          validator: (value) {
            if (value?.isEmpty ?? true) return t.auth.errors.email_required;
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!)) {
              return t.auth.errors.invalid_email;
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        AnimatedButton(
          text: t.auth.send_reset_link,
          onPressed: _isLoading ? null : _sendResetEmail,
          isLoading: _isLoading,
        ),
        if (_isSent) ...[
          const SizedBox(height: 24),
          const SuccessMessageCard(),
        ],
        const SizedBox(height: 32),
        Center(
          child: TextButton(
            onPressed: () => context.pop(),
            child: Text(t.auth.back_to_login),
          ),
        ),
      ],
    ),
    ),
    );
  }
}
