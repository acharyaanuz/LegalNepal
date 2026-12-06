import 'package:flutter/foundation.dart';

/// A ChangeNotifier that safely ignores async completions after its owner has
/// removed it from the widget tree.
abstract class AppChangeNotifier extends ChangeNotifier {
  bool _isDisposed = false;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
