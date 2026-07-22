import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_scaffold.dart';

/// Collects the 6-digit code emailed after signup and verifies the account.
/// On success the user is signed in and the router redirects home.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(authControllerProvider.notifier).verifyOtp(_code.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final pending = ref.watch(pendingVerificationControllerProvider);

    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid or expired code. Try again.')),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: AuthScaffold(
        title: 'Check your email',
        subtitle: pending == null
            ? 'Enter the 6-digit code we emailed you.'
            : 'Enter the 6-digit code we sent to ${pending.email}.',
        footer: Center(
          child: AuthLink(
            label: 'CANCEL',
            muted: true,
            onTap: () => ref.read(pendingVerificationControllerProvider.notifier).clear(),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Verification code',
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
            ),
            const SizedBox(height: 22),
            AppButton(
              label: 'Verify',
              loading: state.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
