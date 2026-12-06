import 'package:flutter/foundation.dart';

import '../models.dart';
import '../services/fragrance_api_service.dart';
import '../services/recommendation_service.dart';

class RecommendationViewModel extends ChangeNotifier {
  final FragranceApiService _apiService;
  final RecommendationService _recommendationService;

  RecommendationViewModel(
    this._apiService,
    this._recommendationService,
  );

  // variables and getters
  List<Recommendation> _recommendations = [];
  bool _isLoading = false;
  String? _error;

  List<Recommendation> get recommendations =>
      List.unmodifiable(_recommendations);

  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isEmpty => !_isLoading && _error == null && _recommendations.isEmpty;

  // Generate recommendations from the user's collection
  Future<void> generateRecommendations(
    List<Fragrance> collection,
  ) async {
    _isLoading = true;
    _error = null;
    _recommendations = [];
    notifyListeners();

    try {
      if (collection.isEmpty) {
        return;
      }

      final List<Fragrance> candidates = [];
      final Set<String> seenSlugs = {};

      // Retrieve candidates for each owned fragrance
      for (final fragrance in collection) {
        final similar = await _apiService.getSimilarFragrances(
          fragrance.slug,
        );

        // Avoid duplicate candidates
        for (final candidate in similar) {
          if (seenSlugs.add(candidate.slug)) {
            candidates.add(candidate);
          }
        }
      }

      // Calculate and rank recommendations
      _recommendations = _recommendationService.getRecommendations(
        collection,
        candidates,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
