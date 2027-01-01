import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A list that can be pulled down to refresh, even when it fits the screen or
/// has nothing but [empty].
class RefreshableList extends StatelessWidget {
  const RefreshableList({
    super.key,
    required this.onRefresh,
    required this.children,
    this.empty,
  });

  /// A `DataFailure` is shown to the user, and the list stays.
  final Future<void> Function() onRefresh;
  final List<Widget> children;

  /// Shown when there are no [children].
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    const physics = AlwaysScrollableScrollPhysics();
    return RefreshIndicator(
      onRefresh: () => runOrShowFailure(context, onRefresh),
      child: children.isEmpty
          ? CustomScrollView(
              physics: physics,
              slivers: [SliverFillRemaining(child: empty)],
            )
          : ListView(
              physics: physics,
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              children: children,
            ),
    );
  }
}
