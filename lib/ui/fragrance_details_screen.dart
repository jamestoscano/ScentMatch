import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/fragrance_vm.dart';
import '../viewmodels/collection_vm.dart';

class FragranceDetailsScreen extends StatefulWidget {
  final String slug;

  const FragranceDetailsScreen({
    super.key,
    required this.slug,
  });

  @override
  State<FragranceDetailsScreen> createState() => _FragranceDetailsScreenState();
}

class _FragranceDetailsScreenState extends State<FragranceDetailsScreen> {
  @override
  void initState() {
    super.initState();

    // Fetch the full fragrance details after the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<FragranceViewModel>().loadFragrance(widget.slug);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FragranceViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fragrance Details'),
      ),
      body: _buildContent(viewModel),
    );
  }

  Widget _buildContent(FragranceViewModel viewModel) {
    // Loading state
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Error state
    if (viewModel.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'Unable to load fragrance: ${viewModel.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  context.read<FragranceViewModel>().loadFragrance(widget.slug);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final fragrance = viewModel.selectedFragrance;

    // No fragrance selected
    if (fragrance == null || fragrance.slug != widget.slug) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Fragrance name
        Text(
          fragrance.name,
          style: Theme.of(context).textTheme.headlineMedium,
        ),

        const SizedBox(height: 8),

        // Brand
        Text(
          fragrance.brand ?? 'Unknown brand',
          style: Theme.of(context).textTheme.titleMedium,
        ),

        const SizedBox(height: 24),

        // Fragrance family
        Text(
          'Fragrance Family',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 8),

        Text(
          fragrance.family ?? 'Not available',
        ),

        const SizedBox(height: 24),

        // Fragrance notes
        Text(
          'Fragrance Notes',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 12),

        if (fragrance.notes.isEmpty)
          const Text('No fragrance notes available.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: fragrance.notes.map((note) {
              return Chip(
                label: Text(note),
              );
            }).toList(),
          ),

        const SizedBox(height: 32),

        // Add fragrance to collection
        Consumer<CollectionViewModel>(
          builder: (context, collectionVM, _) {
            final isSaved = collectionVM.containsFragrance(
              fragrance.slug,
            );

            return SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: Icon(
                  isSaved ? Icons.check : Icons.add,
                ),
                label: Text(
                  isSaved ? 'Added to Collection' : 'Add to Collection',
                ),
                onPressed: isSaved
                    ? null
                    : () {
                        collectionVM.addFragrance(fragrance);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fragrance added to collection!',
                            ),
                          ),
                        );
                      },
              ),
            );
          },
        ),
      ],
    );
  }
}
