import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../routing/app_router.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/keep_alive_tab.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../notifications/views/notifications_button.dart';
import '../../offers/views/own_offers_view.dart';
import '../../registration/view_models/service_catalog.dart';
import '../view_models/request_providers.dart';
import 'request_texts.dart';

/// The open requests that suit the provider, and the offers on them.
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.tabRequests),
          actions: const [NotificationsButton()],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.requestsAvailable),
              Tab(text: l10n.offersTitle),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            KeepAliveTab(child: _AvailableRequests()),
            KeepAliveTab(child: OwnOffersView()),
          ],
        ),
      ),
    );
  }
}

class _AvailableRequests extends ConsumerWidget {
  const _AvailableRequests();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // The names are a detail here, so the list does not wait for them.
    final catalog = ref.watch(serviceCatalogProvider).value;
    return AsyncView(
      value: ref.watch(availableRequestsProvider),
      onRetry: () => ref.invalidate(availableRequestsProvider),
      builder: (requests) => RefreshableList(
        onRefresh: () {
          ref.invalidate(serviceCatalogProvider);
          return ref.refresh(availableRequestsProvider.future);
        },
        empty: EmptyView(
          icon: Icons.home_repair_service_outlined,
          title: l10n.requestsEmpty,
          message: l10n.requestsEmptyHint,
        ),
        children: [
          for (final request in requests)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
              child: _RequestCard(request: request, catalog: catalog),
            ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.catalog});

  final AvailableRequest request;

  /// Null while the names load.
  final ServiceCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final areaName = catalogName(catalog?.areas, request.areaId, locale);
    return AppCard(
      onTap: () => context.push(AppRoutes.request(request.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                catalogName(catalog?.categories, request.categoryId, locale) ??
                    l10n.requestUnknownCategory,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (request.hasMyOffer)
                StatusBadge(
                  label: l10n.requestHasMyOffer,
                  tone: StatusTone.success,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            request.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: directionOf(request.description),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (areaName != null)
            IconLine(icon: Icons.location_on_outlined, text: areaName),
          IconLine(
            icon: Icons.schedule,
            text: windowText(context, request.windowStart, request.windowEnd),
          ),
        ],
      ),
    );
  }
}
