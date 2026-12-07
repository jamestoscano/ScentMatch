import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ScentMatch/models.dart';
import 'package:ScentMatch/services/fragrance_api_service.dart';
import 'package:ScentMatch/viewmodels/fragrance_vm.dart';
import 'package:ScentMatch/viewmodels/collection_vm.dart';
import 'package:ScentMatch/viewmodels/wishlist_vm.dart';
import 'package:ScentMatch/ui/discover_screen.dart';
import 'package:ScentMatch/ui/collection_screen.dart';
import 'package:ScentMatch/ui/wishlist_screen.dart';

// Fake implementation of the Scento API.
class FakeFragranceApiService implements FragranceApiService {
  @override
  Future<List<Fragrance>> searchFragrances(String query) async {
    return [];
  }

  @override
  Future<Fragrance> getFragranceBySlug(String slug) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Fragrance>> getSimilarFragrances(String slug) async {
    return [];
  }
}

void main() {
  // Sample fragrance used in Collection and Wishlist tests.
  const testFragrance = Fragrance(
    name: 'Layton',
    slug: 'layton-parfums-de-marly',
    brand: 'Parfums de Marly',
    family: 'Wood & Root',
    notes: ['Apple', 'Lavender', 'Vanilla'],
  );

  // WIDGET TEST 1: Discover screen
  testWidgets(
    'DiscoverScreen displays search UI and initial state',
    (WidgetTester tester) async {
      // Provide the same dependencies used by the real app
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<FragranceApiService>(
              create: (_) => FakeFragranceApiService(),
            ),
            ChangeNotifierProvider<FragranceViewModel>(
              create: (context) => FragranceViewModel(
                context.read<FragranceApiService>(),
              ),
            ),
          ],
          child: const MaterialApp(
            home: DiscoverScreen(),
          ),
        ),
      );

      // Verify the screen title appears
      expect(find.text('ScentMatch'), findsOneWidget);

      // Verify the search field exists
      expect(find.byType(TextField), findsOneWidget);

      // Verify the search button exists
      expect(find.text('Search'), findsOneWidget);

      // Verify the initial empty state appears
      expect(
        find.text('Search to discover fragrances.'),
        findsOneWidget,
      );
    },
  );

  // WIDGET TEST 2: Collection screen

  testWidgets(
    'CollectionScreen displays and removes fragrances',
    (WidgetTester tester) async {
      // Create a collection ViewModel with one saved fragrance
      final collectionVM = CollectionViewModel();
      collectionVM.addFragrance(testFragrance);

      await tester.pumpWidget(
        ChangeNotifierProvider<CollectionViewModel>.value(
          value: collectionVM,
          child: const MaterialApp(
            home: CollectionScreen(),
          ),
        ),
      );

      // Verify the saved fragrance is displayed
      expect(find.text('Layton'), findsOneWidget);
      expect(find.text('My Collection'), findsOneWidget);

      // Tap the delete button
      await tester.tap(
        find.byIcon(Icons.delete_outline),
      );

      // Rebuild after the ViewModel notifies listeners
      await tester.pumpAndSettle();

      // The removed fragrance should no longer appear
      expect(find.text('Layton'), findsNothing);

      // Verify the empty collection message
      expect(
        find.text('Your collection is empty'),
        findsOneWidget,
      );

      // Verify that the ViewModel was updated
      expect(collectionVM.collection, isEmpty);
    },
  );

  // WIDGET TEST 3: Wishlist screen

  testWidgets(
    'WishlistScreen displays and removes saved fragrances',
    (WidgetTester tester) async {
      // Create a wishlist ViewModel with one fragrance
      final wishlistVM = WishlistViewModel();
      wishlistVM.addToWishlist(testFragrance);

      await tester.pumpWidget(
        ChangeNotifierProvider<WishlistViewModel>.value(
          value: wishlistVM,
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );

      // Verify the saved fragrance appears
      expect(find.text('Layton'), findsOneWidget);
      expect(find.text('My Wishlist'), findsOneWidget);

      // Remove the fragrance using the delete button
      await tester.tap(
        find.byIcon(Icons.delete_outline),
      );

      await tester.pumpAndSettle();

      // Verify that Layton was removed
      expect(find.text('Layton'), findsNothing);

      // Verify the wishlist empty state
      expect(
        find.text('Your wishlist is empty'),
        findsOneWidget,
      );

      // Verify the ViewModel contains no saved fragrances
      expect(wishlistVM.wishlist, isEmpty);
    },
  );
}
