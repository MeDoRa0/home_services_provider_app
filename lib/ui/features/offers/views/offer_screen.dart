import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../requests/views/request_view.dart';
import 'terms_form.dart';

/// Sends an offer on a request, from the page of that request.
class OfferScreen extends StatelessWidget {
  const OfferScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.offerSend)),
      body: SafeArea(
        child: RequestView(
          requestId: requestId,
          builder: (details) => TermsForm(
            request: details.request,
            sendLabel: l10n.offerSend,
            sentMessage: l10n.offerSent,
          ),
        ),
      ),
    );
  }
}
