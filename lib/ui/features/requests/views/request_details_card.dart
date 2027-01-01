import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../data/services/map_link.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../registration/view_models/service_catalog.dart';
import '../view_models/request_providers.dart';
import 'request_texts.dart';

/// What the customer wrote, when they want the provider, and where.
class RequestDetailsCard extends ConsumerWidget {
  const RequestDetailsCard({super.key, required this.details});

  final RequestDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final RequestDetails(:request, :address) = details;
    final areas = ref.watch(serviceCatalogProvider).value?.areas;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          _Detail(
            label: l10n.requestDescription,
            value: request.description,
            valueDirection: directionOf(request.description),
          ),
          _Detail(
            label: l10n.requestWindow,
            value: windowText(context, request.windowStart, request.windowEnd),
          ),
          _Detail(label: l10n.requestCustomer, value: details.customerName),
          _Detail(
            label: l10n.requestAddress,
            value: addressText(
              l10n,
              address,
              areaName: catalogName(
                areas,
                address.areaId,
                Localizations.localeOf(context),
              ),
            ),
          ),
          if (address.pin case final pin?) _MapButton(pin: pin),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.label,
    required this.value,
    this.valueDirection,
  });

  final String label;
  final String value;

  /// Null follows the app.
  final TextDirection? valueDirection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          textDirection: valueDirection,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _MapButton extends ConsumerWidget {
  const _MapButton({required this.pin});

  final MapPin pin;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final isOpened = await ref.read(linkOpenerProvider)(mapLink(pin));
    if (isOpened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.mapFailed)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppButton(
    label: context.l10n.mapOpen,
    icon: Icons.map_outlined,
    variant: AppButtonVariant.secondary,
    onPressed: () => _open(context, ref),
  );
}

/// The photos of a request that has some.
class RequestPhotos extends ConsumerWidget {
  const RequestPhotos({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = requestPhotosProvider(requestId);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Text(
            context.l10n.requestPhotos,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          AsyncView(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            builder: (urls) => PhotoGrid(urls: urls),
          ),
        ],
      ),
    );
  }
}
