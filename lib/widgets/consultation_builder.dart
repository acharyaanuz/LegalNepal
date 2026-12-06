import 'package:flutter/material.dart';
import '../services/consultation_provider.dart';

/// Rebuilds only this subtree when consultation data changes, without
/// registering route widgets as inherited-provider dependents.
class ConsultationBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ConsultationProvider provider)
      builder;

  const ConsultationBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final provider = ConsultationProvider.instance;
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) => builder(context, provider),
    );
  }
}
