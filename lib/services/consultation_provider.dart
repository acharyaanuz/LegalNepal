import 'package:flutter/foundation.dart';

import '../models.dart';
import 'api_service.dart';

class ConsultationProvider extends ChangeNotifier {
  final ApiService _api;

  ConsultationProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Consultation> consultations = [];
  bool isLoading = false;
  bool isSubmitting = false;
  String? error;

  Future<void> loadConsultations() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.getJson('consultations/');
      final items = data['results'] as List<dynamic>? ??
          data['consultations'] as List<dynamic>? ??
          [];
      consultations = items
          .whereType<Map>()
          .map((item) =>
              Consultation.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      error = 'Unable to load consultations';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createConsultation({
    required String lawyerId,
    required String category,
    required DateTime preferredDate,
    required String method,
    String? notes,
  }) async {
    isSubmitting = true;
    error = null;
    notifyListeners();
    try {
      await _api.postJson('consultations/', {
        'lawyer': lawyerId,
        'lawyer_id': lawyerId,
        'subject': category,
        'category': category,
        'scheduled_at': preferredDate.toIso8601String(),
        'preferred_date': preferredDate.toIso8601String(),
        'method': method,
        'description': notes ?? category,
        'notes': notes,
      });
      await loadConsultations();
      return true;
    } catch (e) {
      error = e is ApiException ? e.message : 'Unable to submit consultation';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> cancelConsultation(String id) async {
    try {
      final index = consultations.indexWhere((c) => c.id == id);
      if (index != -1) {
        final existing = consultations[index];
        consultations[index] = Consultation(
          id: existing.id,
          clientId: existing.clientId,
          lawyerId: existing.lawyerId,
          category: existing.category,
          preferredDate: existing.preferredDate,
          method: existing.method,
          status: 'cancelled',
          notes: existing.notes,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now(),
          lawyer: existing.lawyer,
          meetingLink: existing.meetingLink,
          address: existing.address,
        );
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
