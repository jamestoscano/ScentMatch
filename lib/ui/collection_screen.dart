import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/collection_vm.dart';
import 'fragrance_details_screen.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CollectionViewModel>();
    final collection = viewModel.collection;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Collection'),
        centerTitle: true,
      ),
      body: collection.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'Your collection is empty',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text('Discover fragrances to add them.'),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: collection.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final fragrance = collection[index];

                return ListTile(
                  leading: const Icon(Icons.spa_outlined),
                  title: Text(fragrance.name),
                  subtitle: Text(
                    '${fragrance.brand ?? 'Unknown brand'}'
                    ' • ${fragrance.family ?? 'Unknown family'}',
                  ),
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
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Remove from collection',
                    onPressed: () {
                      context
                          .read<CollectionViewModel>()
                          .removeFragrance(fragrance.slug);
                    },
                  ),
                );
              },
            ),
    );
  }
}
