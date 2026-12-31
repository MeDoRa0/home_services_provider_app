import 'package:flutter/widgets.dart';

import 'provider_localizations.dart';

extension ProviderL10n on BuildContext {
  /// The texts of this app in the current language. The shared `BytkTamamApp`
  /// registers only its own delegates, so these are looked up by locale.
  ProviderLocalizations get l10n =>
      lookupProviderLocalizations(Localizations.localeOf(this));
}
