import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';

/// The longest bio the database accepts.
const _maxLength = 1000;

class BioField extends StatelessWidget {
  const BioField({
    super.key,
    required this.controller,
    required this.showError,
    required this.onChanged,
    this.enabled = true,
  });

  final TextEditingController controller;

  /// Whether to say that the bio is required.
  final bool showError;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTextField(
      label: l10n.bioLabel,
      hint: l10n.bioHint,
      controller: controller,
      maxLines: 5,
      enabled: enabled,
      inputFormatters: [LengthLimitingTextInputFormatter(_maxLength)],
      onChanged: onChanged,
      errorText: showError ? l10n.bioRequired : null,
    );
  }
}
