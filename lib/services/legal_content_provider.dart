import '../models.dart';
import 'api_service.dart';
import 'app_change_notifier.dart';

class LegalContentProvider extends AppChangeNotifier {
  static final LegalContentProvider instance = LegalContentProvider();

  final ApiService _api;

  LegalContentProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Guide> guides = [];
  bool isLoading = false;
  String? error;

  Future<void> loadGuides() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.getJson('legal/articles/');
      final items = data['results'] as List<dynamic>? ?? [];
      guides = items
          .whereType<Map>()
          .map((item) => Guide.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      error = 'Unable to load legal guides';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
