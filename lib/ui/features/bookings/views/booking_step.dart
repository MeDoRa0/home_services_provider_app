import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/countdown.dart';
import '../view_models/booking_providers.dart';

/// The next step of the provider in a booking. Nothing once it is completed.
class BookingStep extends StatelessWidget {
  const BookingStep({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Booking(:id, :status) = booking;
    final button = switch (status) {
      BookingStatus.confirmed => _StepButton(
        bookingId: id,
        label: l10n.stepStartTrip,
        icon: Icons.directions_car_outlined,
        step: (controller) => controller.startTrip(),
      ),
      BookingStatus.onTheWay => AppButton(
        label: l10n.stepScanCode,
        icon: Icons.qr_code_scanner,
        onPressed: () => context.push(AppRoutes.arrival(id)),
      ),
      BookingStatus.arrived => _StepButton(
        bookingId: id,
        label: l10n.stepStartWork,
        icon: Icons.build_outlined,
        step: (controller) => controller.startWork(),
      ),
      BookingStatus.inProgress => _StepButton(
        bookingId: id,
        label: l10n.stepFinishWork,
        icon: Icons.check,
        step: (controller) => controller.requestCompletion(),
      ),
      BookingStatus.awaitingConfirmation => _StepButton(
        bookingId: id,
        label: l10n.stepResumeWork,
        icon: Icons.replay,
        step: (controller) => controller.resumeWork(),
      ),
      BookingStatus.completed || BookingStatus.cancelled => null,
    };
    if (button == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (status == BookingStatus.awaitingConfirmation)
            _WaitingForCustomer(booking: booking),
          button,
        ],
      ),
    );
  }
}

class _StepButton extends ConsumerStatefulWidget {
  _StepButton({
    required this.bookingId,
    required this.label,
    required this.icon,
    required this.step,
  }) : super(key: ValueKey(label));

  final String bookingId;
  final String label;
  final IconData icon;
  final Future<void> Function(BookingController controller) step;

  @override
  ConsumerState<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends ConsumerState<_StepButton> {
  bool _isRunning = false;

  Future<void> _run() async {
    final provider = bookingProvider(widget.bookingId);
    setState(() => _isRunning = true);
    final isDone = await runOrShowFailure(
      context,
      () => widget.step(ref.read(provider.notifier)),
    );
    if (isDone && mounted) {
      // The next status replaces this button, so it stays disabled until then.
      await runOrShowFailure(context, () => ref.read(provider.future));
    }
    if (mounted) setState(() => _isRunning = false);
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: widget.label,
    icon: widget.icon,
    isLoading: _isRunning,
    onPressed: _run,
  );
}

/// The time until the booking completes by itself, and the customer's answer.
class _WaitingForCustomer extends ConsumerWidget {
  const _WaitingForCustomer({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // The time left is a detail here, so the card does not wait for it.
    final timeout = ref.watch(bookingRulesProvider).value?.completionTimeout;
    final requestedAt = booking.completionRequestedAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          if (booking.customerSaidDone == false) ...[
            StatusBadge(
              label: l10n.completionNotDone,
              tone: StatusTone.warning,
            ),
            Text(l10n.completionNotDoneHint),
          ] else
            Text(l10n.completionWaiting),
          if (timeout != null && requestedAt != null)
            Countdown(
              until: requestedAt.add(timeout),
              longest: timeout,
              builder: (left) => Text(
                left == Duration.zero
                    ? l10n.completionClosing
                    : l10n.completionTimeLeft(formatCountdown(left)),
              ),
            ),
        ],
      ),
    );
  }
}
