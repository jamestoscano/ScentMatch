import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/fragrance_vm.dart';
import 'collection_screen.dart';
import 'fragrance_details_screen.dart';
import 'recommendation_screen.dart';
import 'wishlist_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      _hasSearched = true;
    });

    await context.read<FragranceViewModel>().searchFragrances(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ScentMatch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'My Collection',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CollectionScreen(),
                ),
              );
            },
          ),
          // Open wishlist
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'My Wishlist',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WishlistScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Recommendations',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RecommendationsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: const InputDecoration(
                labelText: 'Search fragrances',
                hintText: 'Try a name or brand',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.search),
                label: const Text('Search'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<FragranceViewModel>(
                builder: (context, viewModel, _) {
                  // Loading state
                  if (viewModel.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  // Error state
                  if (viewModel.error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Search failed: ${viewModel.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: _search,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  }

                  // Initial state
                  if (!_hasSearched) {
                    return const Center(
                      child: Text(
                        'Search to discover fragrances.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  // Empty results
                  if (viewModel.fragrances.isEmpty) {
                    return const Center(
                      child: Text(
                        'No fragrances found. Try another search.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  // Search results
                  return ListView.separated(
                    itemCount: viewModel.fragrances.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final fragrance = viewModel.fragrances[index];

                      return _FragranceTile(
                        fragrance: fragrance,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FragranceTile extends StatelessWidget {
  const _FragranceTile({
    required this.fragrance,
  });

  final Fragrance fragrance;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (fragrance.brand != null) fragrance.brand!,
      if (fragrance.family != null) fragrance.family!,
    ].join(' · ');

    return Card(
      child: ListTile(
        leading: const Icon(Icons.spa_outlined),
        title: Text(fragrance.name),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: const Icon(Icons.chevron_right),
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
      ),
    );
  }
}
