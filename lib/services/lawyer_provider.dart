import '../models.dart';
import 'api_service.dart';
import 'app_change_notifier.dart';

class LawyerProvider extends AppChangeNotifier {
  static final LawyerProvider instance = LawyerProvider();

  final ApiService _api;

  LawyerProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Lawyer> allLawyers = [];
  List<Lawyer> savedLawyers = [];
  final Map<String, String> _savedFavouriteIds = {};
  List<Category> categories = [];
  String? selectedCategory;
  String searchQuery = '';
  bool isLoading = false;
  String? error;

  List<Lawyer> get filteredLawyers {
    var result = allLawyers;
    if (selectedCategory != null && selectedCategory != 'All') {
      result = result
          .where((lawyer) =>
              lawyer.specialization.toLowerCase() ==
                  selectedCategory!.toLowerCase() ||
              (lawyer.practiceAreas?.any((area) =>
                      area.toLowerCase() == selectedCategory!.toLowerCase()) ??
                  false))
          .toList();
    }
    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result
          .where((lawyer) =>
              lawyer.name.toLowerCase().contains(query) ||
              lawyer.specialization.toLowerCase().contains(query) ||
              lawyer.location.toLowerCase().contains(query))
          .toList();
    }
    return result;
  }

  Future<void> loadLawyers() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final loaded = <Lawyer>[];
      var page = 1;
      while (page <= 25) {
        final path = page == 1 ? 'lawyers/' : 'lawyers/?page=$page';
        final data = await _api.getJson(path);
        final items = data['results'] as List<dynamic>? ??
            data['lawyers'] as List<dynamic>? ??
            [];
        loaded.addAll(items
            .whereType<Map>()
            .map((item) => Lawyer.fromJson(Map<String, dynamic>.from(item))));
        if (data['next'] == null || items.isEmpty) break;
        page++;
      }
      allLawyers = loaded;
    } catch (_) {
      error = 'Unable to load lawyers';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    isLoading = true;
    notifyListeners();
    try {
      final data = await _api.getJson('legal/categories/');
      final items = data['results'] as List<dynamic>? ??
          data['categories'] as List<dynamic>? ??
          [];
      categories = items
          .whereType<Map>()
          .map((item) => Category.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      error = 'Unable to load categories';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSavedLawyers() async {
    try {
      final data = await _api.getJson('favourites/lawyers/');
      final items = data['results'] as List<dynamic>? ?? [];
      final loaded = <Lawyer>[];
      _savedFavouriteIds.clear();
      for (final rawItem in items.whereType<Map>()) {
        final item = Map<String, dynamic>.from(rawItem);
        final lawyer = (() {
          if (item['lawyer_details'] is Map) {
            return Lawyer.fromJson(
                Map<String, dynamic>.from(item['lawyer_details']));
          }
          final lawyerId = item['lawyer']?.toString() ?? '';
          return allLawyers.firstWhere(
            (l) => l.id == lawyerId,
            orElse: () => Lawyer(
                id: lawyerId,
                userId: lawyerId,
                name: 'Saved Lawyer',
                specialization: '',
                experienceYears: 0,
                location: '',
                languages: [],
                avatarUrl: ''),
          );
        })();
        loaded.add(lawyer);
        _savedFavouriteIds[lawyer.id] = item['id']?.toString() ?? '';
      }
      savedLawyers = loaded;
    } catch (_) {
      // Retain current in-memory saved lawyers on error or if unauthenticated
    } finally {
      notifyListeners();
    }
  }

  void setCategoryFilter(String? category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  Future<void> toggleSaveLawyer(Lawyer lawyer) async {
    final alreadySaved = isLawyerSaved(lawyer.id);
    try {
      if (alreadySaved) {
        final favouriteId = _savedFavouriteIds[lawyer.id];
        if (favouriteId == null || favouriteId.isEmpty) {
          await loadSavedLawyers();
          return;
        }
        await _api.deleteJson('favourites/lawyers/$favouriteId/');
        _savedFavouriteIds.remove(lawyer.id);
        savedLawyers.removeWhere((item) => item.id == lawyer.id);
      } else {
        final result =
            await _api.postJson('favourites/lawyers/', {'lawyer': lawyer.id});
        _savedFavouriteIds[lawyer.id] = result['id']?.toString() ?? '';
        savedLawyers.add(lawyer);
      }
    } catch (e) {
      error = e is ApiException ? e.message : 'Unable to update saved lawyers';
    } finally {
      notifyListeners();
    }
  }

  bool isLawyerSaved(String lawyerId) =>
      savedLawyers.any((lawyer) => lawyer.id == lawyerId);
}
