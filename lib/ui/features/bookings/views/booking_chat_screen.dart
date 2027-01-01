import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/pick_photo.dart';
import '../view_models/booking_providers.dart';

/// The chat with the customer of a booking, until it ends.
class BookingChatScreen extends ConsumerWidget {
  const BookingChatScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = bookingProvider(bookingId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (booking) => booking.isEnded
              ? EmptyView(
                  icon: Icons.chat_outlined,
                  title: l10n.chatClosed,
                  actionLabel: l10n.keep,
                  onAction: () => context.pop(),
                )
              : ChatView(
                  negotiationId: booking.negotiationId,
                  pickImage: () => pickPhoto(context, ref),
                ),
        ),
      ),
    );
  }
}
