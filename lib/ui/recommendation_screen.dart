import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/collection_vm.dart';
import '../viewmodels/recommendation_vm.dart';
import '../viewmodels/wishlist_vm.dart';
import 'fragrance_details_screen.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  bool _hasGenerated = false;
  // Stores fragrances dismissed
  final Set<String> _dismissedSlugs = {};

  // retrieve and rank matches for owned fragrances.
  Future<void> _generateRecommendations() async {
    final collection = context.read<CollectionViewModel>().collection;

    if (collection.isEmpty) return;

    setState(() {
      _hasGenerated = true;
      _dismissedSlugs.clear();
    });

    await context
        .read<RecommendationViewModel>()
        .generateRecommendations(collection);
  }

  // Handles the swipe gesture
  void _handleRecommendationAction(
    Recommendation recommendation, {
    required bool save,
  }) {
    final fragrance = recommendation.recommendation;

    if (save) {
      context.read<WishlistViewModel>().addToWishlist(fragrance);
    }

    setState(() {
      _dismissedSlugs.add(fragrance.slug);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          save
              ? '${fragrance.name} added to wishlist!'
              : 'Skipped ${fragrance.name}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommendationVM = context.watch<RecommendationViewModel>();

    final collectionVM = context.watch<CollectionViewModel>();

    // Hide dismissed cards from the list of recommendations
    final recommendations = recommendationVM.recommendations
        .where(
          (r) => !_dismissedSlugs.contains(
            r.recommendation.slug,
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Discover Your Next Fragrance',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Find fragrances based on the scents you own.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: recommendationVM.isLoading ||
                          collectionVM.collection.isEmpty
                      ? null
                      : _generateRecommendations,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text(
                    'Generate Recommendations',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _buildContent(
                  recommendationVM,
                  collectionVM,
                  recommendations,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Renders appropriate loading, error, empty, or success UI states
  Widget _buildContent(
    RecommendationViewModel recommendationVM,
    CollectionViewModel collectionVM,
    List<Recommendation> recommendations,
  ) {
    if (collectionVM.collection.isEmpty) {
      return const _MessageState(
        icon: Icons.inventory_2_outlined,
        title: 'Your collection is empty',
        message: 'Add a fragrance to My Collection to get recommendations.',
      );
    }

    if (recommendationVM.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (recommendationVM.error != null) {
      return _MessageState(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        message: recommendationVM.error!,
        onRetry: _generateRecommendations,
      );
    }

    if (!_hasGenerated && recommendationVM.recommendations.isEmpty) {
      return const _MessageState(
        icon: Icons.spa_outlined,
        title: 'Ready to discover?',
        message: 'Generate recommendations based on your collection.',
      );
    }

    if (recommendations.isEmpty) {
      return _MessageState(
        icon: Icons.check_circle_outline,
        title: 'No more recommendations',
        message: 'You have viewed all available matches, or none were found.',
        onRetry: _generateRecommendations,
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${recommendations.length} Matches',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'Swipe or use the buttons',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              final recommendation = recommendations[index];
              final fragrance = recommendation.recommendation;

              // makes a horizontal swipe a  user action
              return Dismissible(
                key: ValueKey(fragrance.slug),
                direction: DismissDirection.horizontal,

                // Swipe right = wishlist
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade700,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 32,
                  ),
                ),

                // Swipe left = skip
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 32,
                  ),
                ),

                onDismissed: (direction) {
                  _handleRecommendationAction(
                    recommendation,
                    save: direction == DismissDirection.startToEnd,
                  );
                },

                child: _RecommendationCard(
                  recommendation: recommendation,
                  onSave: () => _handleRecommendationAction(
                    recommendation,
                    save: true,
                  ),
                  onSkip: () => _handleRecommendationAction(
                    recommendation,
                    save: false,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Reusable card for one ranked fragrance recommendation
class _RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;
  final VoidCallback onSave;
  final VoidCallback onSkip;

  const _RecommendationCard({
    required this.recommendation,
    required this.onSave,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final fragrance = recommendation.recommendation;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    child: Icon(Icons.spa_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fragrance.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          fragrance.brand ?? 'Unknown brand',
                        ),
                      ],
                    ),
                  ),
                  // Shows the final score
                  Chip(
                    label: Text(
                        // normalize decimal
                        '${recommendation.similarityScore.toStringAsFixed(2)}% Match'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // The score counts up and the progress indicator fills when the recommendation card first appears on screen
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: recommendation.similarityScore.clamp(0, 100).toDouble(),
                ),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (context, animatedScore, child) {
                  return Semantics(
                    label: 'Fragrance similarity score: '
                        '${recommendation.similarityScore.toStringAsFixed(2)} percent',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Similarity score'),
                            Text(
                              '${animatedScore.toStringAsFixed(2)}%',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: animatedScore / 100,
                          minHeight: 9,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),
              if (fragrance.family != null) Text('Family: ${fragrance.family}'),
              if (recommendation.matchingCharacteristics.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Why this matches:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: recommendation.matchingCharacteristics
                      .map(
                        (characteristic) => Chip(
                          label: Text(characteristic),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 16),

              // Accessibility support for buttons if user cant swipe
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onSkip,
                      icon: const Icon(Icons.close),
                      label: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onSave,
                      icon: const Icon(Icons.favorite_border),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('View Details'),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shared informational state for empty collections, errors, and no results
class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Try Again'),
            ),
          ],
        ],
      ),
    );
  }
}
