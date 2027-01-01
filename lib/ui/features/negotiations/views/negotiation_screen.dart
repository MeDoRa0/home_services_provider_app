import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/keep_alive_tab.dart';
import '../../../core/widgets/pick_photo.dart';
import '../../bookings/view_models/booking_providers.dart';
import '../view_models/negotiation_provider.dart';
import 'negotiation_terms.dart';

/// The proposals and the chat with a customer. The booking replaces it as soon
/// as the customer confirms.
class NegotiationScreen extends ConsumerStatefulWidget {
  const NegotiationScreen({
    super.key,
    required this.negotiationId,
    this.startsAtChat = false,
  });

  final String negotiationId;
  final bool startsAtChat;

  @override
  ConsumerState<NegotiationScreen> createState() => _NegotiationScreenState();
}

class _NegotiationScreenState extends ConsumerState<NegotiationScreen> {
  bool _wasOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = negotiationProvider(widget.negotiationId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.negotiationTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (negotiation) {
            if (negotiation.isOpen) {
              _wasOpen = true;
              return _OpenNegotiation(
                negotiation: negotiation,
                startsAtChat: widget.startsAtChat,
              );
            }
            return negotiation.status == NegotiationStatus.confirmed
                ? _ToBooking(
                    requestId: negotiation.requestId,
                    // A message about a booking still leads to the chat.
                    opensChat: widget.startsAtChat && !_wasOpen,
                  )
                : const _EndedNegotiation();
          },
        ),
      ),
    );
  }
}

class _OpenNegotiation extends StatelessWidget {
  const _OpenNegotiation({
    required this.negotiation,
    required this.startsAtChat,
  });

  final Negotiation negotiation;
  final bool startsAtChat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      initialIndex: startsAtChat ? 1 : 0,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.negotiationTerms),
              Tab(text: l10n.chatTitle),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                NegotiationTerms(negotiation: negotiation),
                // Keeps a message that is being written.
                KeepAliveTab(child: _Chat(negotiationId: negotiation.id)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chat extends ConsumerWidget {
  const _Chat({required this.negotiationId});

  final String negotiationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChatView(
    negotiationId: negotiationId,
    pickImage: () => pickPhoto(context, ref),
  );
}

class _EndedNegotiation extends StatelessWidget {
  const _EndedNegotiation();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyView(
      icon: Icons.handshake_outlined,
      title: l10n.negotiationEnded,
      message: l10n.negotiationEndedHint,
      actionLabel: l10n.keep,
      onAction: () => context.pop(),
    );
  }
}

/// Finds the booking of a confirmed negotiation, and opens it instead.
class _ToBooking extends ConsumerWidget {
  const _ToBooking({required this.requestId, required this.opensChat});

  final String requestId;
  final bool opensChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = requestBookingIdProvider(requestId);
    ref.listen(provider, (_, bookingId) {
      if (bookingId.value case final id?) {
        context.pushReplacement(AppRoutes.booking(id));
        if (opensChat) context.push(AppRoutes.bookingChat(id));
      }
    });
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (id) =>
          id == null ? const _EndedNegotiation() : const LoadingView(),
    );
  }
}
