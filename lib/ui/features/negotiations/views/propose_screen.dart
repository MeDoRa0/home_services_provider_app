import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../offers/views/terms_form.dart';
import '../../requests/views/request_view.dart';
import '../view_models/negotiation_provider.dart';

/// Proposes other terms, starting from the latest ones.
class ProposeScreen extends ConsumerWidget {
  const ProposeScreen({super.key, required this.negotiationId});

  final String negotiationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = negotiationProvider(negotiationId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.proposeOther)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (negotiation) => RequestView(
            requestId: negotiation.requestId,
            builder: (details) => TermsForm(
              request: details.request,
              sendLabel: l10n.proposeSend,
              sentMessage: l10n.proposeSent,
              negotiationId: negotiation.id,
            ),
          ),
        ),
      ),
    );
  }
}
