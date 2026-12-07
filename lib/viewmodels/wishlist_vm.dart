import 'package:flutter/foundation.dart';
import '../models.dart';

class WishlistViewModel extends ChangeNotifier {
  final List<Fragrance> _wishlist = [];
  List<Fragrance> get wishlist => List.unmodifiable(_wishlist);

  // Check whether a fragrance is already saved
  bool containsFragrance(String slug) {
    return _wishlist.any(
      (fragrance) => fragrance.slug == slug,
    );
  }

  // Add fragrance to wishlist
  void addToWishlist(Fragrance fragrance) {
    if (containsFragrance(fragrance.slug)) {
      return;
    }

    _wishlist.add(fragrance);
    notifyListeners();
  }

  // Remove fragrance from wishlist
  void removeFromWishlist(String slug) {
    _wishlist.removeWhere(
      (fragrance) => fragrance.slug == slug,
    );

    notifyListeners();
  }
}
