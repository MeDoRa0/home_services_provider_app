import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../registration/views/registration_form.dart';
import '../view_models/own_account.dart';

/// Shown until the admin reviews the registration.
class PendingAccount extends ConsumerStatefulWidget {
  const PendingAccount({super.key});

  @override
  ConsumerState<PendingAccount> createState() => _PendingAccountState();
}

class _PendingAccountState extends ConsumerState<PendingAccount> {
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    final isRefreshed = await runOrShowFailure(
      context,
      () => ref.refresh(ownAccountProvider.future),
    );
    if (!mounted) return;
    setState(() => _isRefreshing = false);
    // After a decision, another screen is about to replace this one.
    final status = ref.read(ownAccountProvider).value?.provider?.status;
    if (isRefreshed && status == ProviderStatus.pending) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.pendingStill)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StatusLayout(
      icon: Icons.hourglass_top,
      title: l10n.pendingTitle,
      children: [
        Text(l10n.pendingMessage, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.pendingRefresh,
          icon: Icons.refresh,
          isLoading: _isRefreshing,
          onPressed: _refresh,
        ),
      ],
    );
  }
}

/// Says why the registration was rejected, and lets the user correct it.
class RejectedAccount extends StatefulWidget {
  const RejectedAccount({super.key, required this.account});

  final OwnAccount account;

  @override
  State<RejectedAccount> createState() => _RejectedAccountState();
}

class _RejectedAccountState extends State<RejectedAccount> {
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    if (_isEditing) {
      return RegistrationForm(
        onCancel: () => setState(() => _isEditing = false),
      );
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reason = widget.account.provider?.rejectionReason ?? '';
    return _StatusLayout(
      icon: Icons.assignment_late_outlined,
      title: l10n.rejectedTitle,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.rejectedReason, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(reason, textDirection: directionOf(reason)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.rejectedMessage, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.rejectedEdit,
          icon: Icons.edit_outlined,
          onPressed: () => setState(() => _isEditing = true),
        ),
      ],
    );
  }
}

class _StatusLayout extends StatelessWidget {
  const _StatusLayout({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}
