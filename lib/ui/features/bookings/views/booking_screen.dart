import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../registration/view_models/service_catalog.dart';
import '../../requests/view_models/request_providers.dart';
import '../../requests/views/request_details_card.dart';
import '../../requests/views/request_texts.dart';
import '../../requests/views/request_view.dart';
import '../view_models/booking_providers.dart';
import 'booking_step.dart';
import 'booking_texts.dart';
import 'cancel_booking_sheet.dart';

/// Carries out a booking, one step after the other.
class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = bookingProvider(bookingId);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.bookingTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (booking) => _BookingBody(booking: booking),
        ),
      ),
    );
  }
}

class _BookingBody extends ConsumerWidget {
  const _BookingBody({required this.booking});

  final Booking booking;

  bool get _canCancel => switch (booking.status) {
    BookingStatus.confirmed ||
    BookingStatus.onTheWay ||
    BookingStatus.arrived => true,
    _ => false,
  };

  Future<void> _refresh(WidgetRef ref) {
    ref
      ..invalidate(serviceCatalogProvider)
      ..invalidate(bookingRulesProvider)
      ..invalidate(requestDetailsProvider(booking.requestId));
    return ref.refresh(bookingProvider(booking.id).future);
  }

  Future<void> _cancel(BuildContext context) async {
    final isCancelled = await showCancelBookingSheet(context, booking);
    if (!isCancelled || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.bookingCancelledMessage)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RefreshableList(
      onRefresh: () => _refresh(ref),
      children: [
        _Header(booking: booking),
        const SizedBox(height: AppSpacing.lg),
        if (booking.status == BookingStatus.cancelled)
          AppCard(child: Text(_cancellationText(context)))
        else ...[
          BookingStep(booking: booking),
          StatusTimeline(steps: _timelineSteps(context)),
        ],
        const SizedBox(height: AppSpacing.lg),
        // The address and the chat are only for the time of the work.
        if (!booking.isEnded) _RequestInfo(requestId: booking.requestId),
        _TermsCard(booking: booking),
        if (!booking.isEnded) ...[
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.bookingChat,
            icon: Icons.chat_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.push(AppRoutes.bookingChat(booking.id)),
          ),
        ],
        if (_canCancel) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.bookingCancel,
            icon: Icons.close,
            variant: AppButtonVariant.secondary,
            onPressed: () => _cancel(context),
          ),
        ],
      ],
    );
  }

  String _cancellationText(BuildContext context) {
    final l10n = context.l10n;
    if (booking.cancelledBy != BookingSide.provider) {
      return l10n.bookingCancelledByCustomer;
    }
    return booking.cancelReason == ProviderCancelReason.customerAbsent.code
        ? l10n.bookingCancelledAbsent
        : l10n.bookingCancelledByMe;
  }

  List<TimelineStep> _timelineSteps(BuildContext context) => [
    for (final step in BookingStatus.values)
      if (step != BookingStatus.cancelled)
        TimelineStep(
          title: bookingStatusText(context.l10n, step),
          state: switch (step.index.compareTo(booking.status.index)) {
            < 0 => TimelineStepState.done,
            // Nothing follows the last step.
            0 when booking.isEnded => TimelineStepState.done,
            0 => TimelineStepState.current,
            _ => TimelineStepState.upcoming,
          },
        ),
  ];
}

class _Header extends ConsumerWidget {
  const _Header({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    // The name is a detail here, so the page does not wait for it.
    final categories = ref.watch(serviceCatalogProvider).value?.categories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              catalogName(categories, booking.categoryId, locale) ??
                  l10n.requestUnknownCategory,
              style: textTheme.headlineSmall,
            ),
            BookingStatusBadge(status: booking.status),
          ],
        ),
        Text(
          l10n.bookingWith(booking.customerName),
          style: textTheme.titleMedium,
        ),
        Text(
          l10n.bookingAppointment(
            formatCairoDateTime(booking.terms.arrivalAt, locale),
          ),
          style: textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _RequestInfo extends ConsumerWidget {
  const _RequestInfo({required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = requestDetailsProvider(requestId);
    final details = ref.watch(provider);
    // The booking ended a moment ago, and is about to show it.
    if (isRequestGone(details)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      child: AsyncView(
        value: details,
        onRetry: () => ref.invalidate(provider),
        builder: (details) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RequestDetailsCard(details: details),
            if (details.mediaPaths.isNotEmpty)
              RequestPhotos(requestId: requestId),
          ],
        ),
      ),
    );
  }
}

class _TermsCard extends StatelessWidget {
  const _TermsCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Text(
            l10n.bookingTerms,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          TermsSummary(
            terms: booking.terms,
            cancellationFeePiasters: booking.cancellationFeePiasters,
          ),
          Text(
            l10n.bookingPayment(paymentMethodText(l10n, booking.paymentMethod)),
          ),
        ],
      ),
    );
  }
}
