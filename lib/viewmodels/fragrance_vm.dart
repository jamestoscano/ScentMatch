//Manages fragrance searches, API requests, and loading/error/empty states.
import 'package:flutter/foundation.dart';
import '../models.dart';
import '../services/fragrance_api_service.dart';

class FragranceViewModel extends ChangeNotifier {
  FragranceViewModel(this._fragranceApiService);

  final FragranceApiService _fragranceApiService;

  //private variables and getters
  List<Fragrance> _fragrances = [];
  List<Fragrance> get fragrances => List.unmodifiable(_fragrances);

  Fragrance? _selectedFragrance;
  Fragrance? get selectedFragrance => _selectedFragrance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool get isEmpty => !_isLoading && _error == null && _fragrances.isEmpty;

  String? _error;
  String? get error => _error;

  // Search for fragrances
  Future<void> searchFragrances(String query) async {
    _isLoading = true;
    _error = null;
    _fragrances = [];

    notifyListeners();
    try {
      // Call searchFragrances()
      final List<Fragrance> fragrances =
          await _fragranceApiService.searchFragrances(query);

      // Store the returned fragrances
      _fragrances = fragrances;
    } catch (e) {
      // error
      _error = e.toString();
    } finally {
      // end loading
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load a specific fragrance's details
  Future<void> loadFragrance(String slug) async {
    _isLoading = true;
    _error = null;
    _selectedFragrance = null;
    notifyListeners();

    try {
      // Call getFragranceBySlug()
      final Fragrance fragrance =
          await _fragranceApiService.getFragranceBySlug(slug);
      _selectedFragrance = fragrance;
    } catch (e) {
      // Store the error message
      _error = e.toString();
    } finally {
      // end loading
      _isLoading = false;
      notifyListeners();
    }
  }
}
