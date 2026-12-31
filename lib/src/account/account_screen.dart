import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../l10n/l10n.dart';
import 'own_account.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(ownAccountProvider).value?.profile;
    final phone = profile?.phone;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabAccount)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        children: [
          AppCard(
            padding: EdgeInsetsDirectional.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(profile?.fullName ?? ''),
                  subtitle: phone == null
                      ? null
                      // Aligned with the name, but read left to right.
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '+$phone',
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(l10n.language),
                  trailing: const LanguageToggle(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: SharedLocalizations.of(context).signOut,
            icon: Icons.logout,
            variant: AppButtonVariant.secondary,
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
