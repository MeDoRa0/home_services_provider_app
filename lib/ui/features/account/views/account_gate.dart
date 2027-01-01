import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/widgets/async_view.dart';
import '../../registration/views/registration_form.dart';
import '../view_models/own_account.dart';
import 'review_status.dart';

/// Shows [child] to a verified provider. Others register first, or follow the
/// review of their registration.
class AccountGate extends ConsumerWidget {
  const AccountGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(ownAccountProvider);
    if (account.value?.provider?.status == ProviderStatus.verified) {
      return child;
    }
    return Scaffold(
      appBar: AppBar(actions: const [LanguageToggle(), SignOutButton()]),
      body: SafeArea(
        child: AsyncView(
          value: account,
          onRetry: () => ref.invalidate(ownAccountProvider),
          builder: (account) => switch (account.provider) {
            null => const RegistrationForm(),
            ProviderProfile(status: ProviderStatus.rejected) => RejectedAccount(
              account: account,
            ),
            _ => const PendingAccount(),
          },
        ),
      ),
    );
  }
}
