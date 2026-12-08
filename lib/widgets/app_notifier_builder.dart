import 'package:flutter/widgets.dart';

/// Listens to a notifier without registering it as an inherited dependency.
/// This avoids Provider notification callbacks racing with route teardown.
class AppNotifierBuilder<T extends Listenable> extends StatelessWidget {
  const AppNotifierBuilder({
    super.key,
    required this.notifier,
    required this.builder,
  });

  final T notifier;
  final Widget Function(BuildContext context, T notifier) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) => builder(context, notifier),
    );
  }
}
