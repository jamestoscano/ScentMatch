import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/fragrance_api_service.dart';
import 'ui/discover_screen.dart';
import 'viewmodels/collection_vm.dart';
import 'viewmodels/fragrance_vm.dart';
import 'app.dart';
import 'services/recommendation_service.dart';
import 'viewmodels/recommendation_vm.dart';
import 'viewmodels/wishlist_vm.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<FragranceApiService>(
          create: (_) => ScentoFragranceApiService(),
        ),
        Provider<RecommendationService>(
          create: (_) => RecommendationService(),
        ),
        ChangeNotifierProvider<WishlistViewModel>(
          create: (_) => WishlistViewModel(),
        ),
        ChangeNotifierProvider<RecommendationViewModel>(
          create: (context) => RecommendationViewModel(
            context.read<FragranceApiService>(),
            context.read<RecommendationService>(),
          ),
        ),
        ChangeNotifierProvider<FragranceViewModel>(
          create: (context) => FragranceViewModel(
            context.read<FragranceApiService>(),
          ),
        ),
        ChangeNotifierProvider<CollectionViewModel>(
          create: (_) => CollectionViewModel(),
        ),
      ],
      child: const ScentMatchApp(),
    ),
  );
}
