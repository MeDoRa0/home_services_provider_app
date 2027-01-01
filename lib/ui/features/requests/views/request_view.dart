import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../view_models/request_providers.dart';

/// Whether the provider can no longer read a request, which is not an error.
bool isRequestGone(AsyncValue<RequestDetails> details) =>
    switch (details.error) {
      DataFailure(code: 'NOT_FOUND') => true,
      _ => false,
    };

/// Loads a request for [builder]. One that was booked with someone else,
/// cancelled, or expired is explained, because that is not an error.
class RequestView extends ConsumerWidget {
  const RequestView({
    super.key,
    required this.requestId,
    required this.builder,
  });

  final String requestId;
  final Widget Function(RequestDetails details) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = requestDetailsProvider(requestId);
    ref.listen(provider, (_, details) {
      // The list may still have it, as nobody is notified about this.
      if (isRequestGone(details)) ref.invalidate(availableRequestsProvider);
    });
    final details = ref.watch(provider);
    if (isRequestGone(details)) {
      final l10n = context.l10n;
      return EmptyView(
        icon: Icons.event_busy_outlined,
        title: l10n.requestGone,
        message: l10n.requestGoneHint,
        actionLabel: l10n.requestGoneBack,
        onAction: () => context.go(AppRoutes.requests),
      );
    }
    return AsyncView(
      value: details,
      onRetry: () => ref.invalidate(provider),
      builder: builder,
    );
  }
}
