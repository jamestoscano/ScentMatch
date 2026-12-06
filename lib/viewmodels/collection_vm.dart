import 'package:flutter/foundation.dart';
import '../models.dart';

class CollectionViewModel extends ChangeNotifier {
  // Private list of saved fragrances
  final List<Fragrance> _collection = [];

  // Public read-only access to the collection
  List<Fragrance> get collection => List.unmodifiable(_collection);

  // Check whether a fragrance is already saved
  bool containsFragrance(String slug) {
    return _collection.any(
      (fragrance) => fragrance.slug == slug,
    );
  }

  // Add fragrance to collection
  void addFragrance(Fragrance fragrance) {
    if (containsFragrance(fragrance.slug)) {
      return;
    }

    _collection.add(fragrance);
    notifyListeners();
  }

  // Remove fragrance from collection
  void removeFragrance(String slug) {
    _collection.removeWhere(
      (fragrance) => fragrance.slug == slug,
    );

    notifyListeners();
  }
}
