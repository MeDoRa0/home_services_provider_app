import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/provider_localizations.dart';

/// When the customer wants the provider to arrive, for example
/// `1 Mar 2026, 2:00 PM to 5:00 PM`.
String windowText(BuildContext context, DateTime start, DateTime end) {
  final locale = Localizations.localeOf(context);
  return context.l10n.requestWindowValue(
    formatCairoDate(start, locale),
    formatCairoTime(start, locale),
    formatCairoTime(end, locale),
  );
}

/// The name of the category or the area with this [id]. Null while [items]
/// load, or when it is no longer offered.
String? catalogName(List<CatalogItem>? items, String id, Locale locale) =>
    items?.where((item) => item.id == id).firstOrNull?.nameIn(locale);

/// The address in one line, without the parts that are empty.
String addressText(
  ProviderLocalizations l10n,
  Address address, {
  required String? areaName,
}) => [
  ?areaName,
  address.street,
  l10n.addressBuilding(address.building),
  if (address.floor case final floor?) l10n.addressFloor(floor),
  if (address.apartment case final apartment?) l10n.addressApartment(apartment),
  ?address.landmark,
].join(l10n.listSeparator);
