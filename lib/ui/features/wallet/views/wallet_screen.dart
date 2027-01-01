import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../notifications/views/notifications_button.dart';
import '../view_models/own_wallet.dart';

/// The commission that the provider owes.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabWallet),
        actions: const [NotificationsButton()],
      ),
      body: AsyncView(
        value: ref.watch(ownWalletProvider),
        onRetry: () => ref.invalidate(ownWalletProvider),
        builder: (wallet) => RefreshableList(
          onRefresh: () {
            ref.invalidate(walletEntriesProvider);
            return ref.refresh(ownWalletProvider.future);
          },
          children: [
            _DebtCard(wallet: wallet),
            const SizedBox(height: AppSpacing.lg),
            _SettleCard(hasDebt: wallet.debtPiasters > 0),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.walletEntries,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            const _Entries(),
          ],
        ),
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final Wallet(:debtPiasters, :limitPiasters, :isBlocked) = wallet;
    final color = isBlocked ? theme.colorScheme.error : null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.walletDebt),
          Text(
            formatPiasters(debtPiasters, locale),
            style: theme.textTheme.headlineMedium?.copyWith(color: color),
          ),
          // The two texts around it already say it to a screen reader.
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: (debtPiasters / limitPiasters).clamp(0, 1),
              minHeight: AppSpacing.sm,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              color: color,
            ),
          ),
          Text(l10n.walletLimit(formatPiasters(limitPiasters, locale))),
          if (isBlocked)
            StatusBadge(label: l10n.walletBlocked, tone: StatusTone.danger),
          Text(
            isBlocked ? l10n.walletBlockedHint : l10n.walletHint,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SettleCard extends ConsumerStatefulWidget {
  const _SettleCard({required this.hasDebt});

  final bool hasDebt;

  @override
  ConsumerState<_SettleCard> createState() => _SettleCardState();
}

class _SettleCardState extends ConsumerState<_SettleCard> {
  bool _isSettling = false;

  Future<void> _settle() async {
    setState(() => _isSettling = true);
    final isSettled = await runOrShowFailure(
      context,
      ref.read(ownWalletProvider.notifier).settleDemo,
    );
    if (!mounted) return;
    setState(() => _isSettling = false);
    if (!isSettled) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.walletSettled)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppButton(
          label: l10n.walletSettle,
          icon: Icons.payments_outlined,
          isLoading: _isSettling,
          onPressed: widget.hasDebt ? _settle : null,
        ),
        Text(
          l10n.walletSettleHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Entries extends ConsumerWidget {
  const _Entries();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(walletEntriesProvider),
      onRetry: () => ref.invalidate(walletEntriesProvider),
      builder: (entries) => entries.isEmpty
          ? Text(context.l10n.walletEntriesEmpty)
          : AppCard(
              padding: EdgeInsetsDirectional.zero,
              child: Column(
                children: [
                  for (final (index, entry) in entries.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    _EntryTile(entry: entry),
                  ],
                ],
              ),
            ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final (title, icon) = switch (entry.kind) {
      WalletEntryKind.commission => (l10n.walletCommission, Icons.percent),
      WalletEntryKind.settlement => (l10n.walletSettlement, Icons.done_all),
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(formatCairoDateTime(entry.createdAt, locale)),
      trailing: Text(
        formatPiasters(entry.amountPiasters, locale),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}
