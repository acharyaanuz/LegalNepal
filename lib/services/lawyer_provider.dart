import 'package:flutter/foundation.dart' hide Category;

import '../models.dart';
import 'api_service.dart';

class LawyerProvider extends ChangeNotifier {
  final ApiService _api;

  LawyerProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Lawyer> allLawyers = [];
  List<Lawyer> savedLawyers = [];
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
      final data = await _api.getJson('lawyers/');
      final items = data['results'] as List<dynamic>? ?? data['lawyers'] as List<dynamic>? ?? [];
      allLawyers = items
          .whereType<Map>()
          .map((item) => Lawyer.fromJson(Map<String, dynamic>.from(item)))
          .toList();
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
      final items = data['results'] as List<dynamic>? ?? data['categories'] as List<dynamic>? ?? [];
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
      final loaded = items
          .whereType<Map>()
          .map((item) {
            if (item['lawyer_details'] is Map) {
              return Lawyer.fromJson(Map<String, dynamic>.from(item['lawyer_details']));
            }
            final lawyerId = item['lawyer']?.toString() ?? '';
            return allLawyers.firstWhere(
              (l) => l.id == lawyerId,
              orElse: () => Lawyer(id: lawyerId, userId: lawyerId, name: 'Saved Lawyer', specialization: '', experienceYears: 0, location: '', languages: [], avatarUrl: ''),
            );
          })
          .toList();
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
    if (alreadySaved) {
      savedLawyers.removeWhere((item) => item.id == lawyer.id);
    } else {
      savedLawyers.add(lawyer);
    }
    notifyListeners();

    try {
      if (alreadySaved) {
        await _api.postJson('favourites/lawyers/toggle/', {'lawyer': lawyer.id});
      } else {
        await _api.postJson('favourites/lawyers/', {'lawyer': lawyer.id});
      }
    } catch (_) {
      // Ignore API save errors gracefully
    }
  }

  bool isLawyerSaved(String lawyerId) =>
      savedLawyers.any((lawyer) => lawyer.id == lawyerId);
}
