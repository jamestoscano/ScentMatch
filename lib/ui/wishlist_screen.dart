import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/wishlist_vm.dart';
import 'fragrance_details_screen.dart';

// Displays fragrances the user has saved for future discovery.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // subscribe to changes to the wishlist
    final wishlistVM = context.watch<WishlistViewModel>();
    final fragrances = wishlistVM.wishlist;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: fragrances.isEmpty
            ? _buildEmptyState(context)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: fragrances.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final fragrance = fragrances[index];

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.favorite_outline),
                      ),
                      title: Text(fragrance.name),
                      subtitle: Text(
                        [
                          if (fragrance.brand != null) fragrance.brand!,
                          if (fragrance.family != null) fragrance.family!,
                        ].join(' · '),
                      ),

                      // Open full fragrance information
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FragranceDetailsScreen(
                              slug: fragrance.slug,
                            ),
                          ),
                        );
                      },

                      // Remove an unwanted fragrance
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove ${fragrance.name} from wishlist',
                        onPressed: () {
                          wishlistVM.removeFromWishlist(
                            fragrance.slug,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${fragrance.name} removed from wishlist',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  /// Shown when the user has not saved any fragrances
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your wishlist is empty',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Swipe right on a recommendation to save it here.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
