import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Shows [value] once it has loaded, and the loading and error states before.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    // A retry keeps the old error while it runs.
    if (value.error case final error? when !value.isLoading) {
      return ErrorView(
        message: failureMessage(SharedLocalizations.of(context), error),
        onRetry: onRetry,
      );
    }
    return const LoadingView();
  }
}
