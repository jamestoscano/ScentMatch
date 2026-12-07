import 'package:flutter_test/flutter_test.dart';
import 'package:ScentMatch/services/fragrance_api_service.dart';

void main() {
  final fragranceApi = ScentoFragranceApiService();

  test('Fetch a fragrance from Scento API', () async {
    final fragrance = await fragranceApi.getFragranceBySlug(
      'layton-parfums-de-marly',
    );

    print('Name: ${fragrance.name}');
    print('Brand: ${fragrance.brand}');
    print('Family: ${fragrance.family}');
    print('Notes: ${fragrance.notes}');
    print('Slug: ${fragrance.slug}');

    expect(fragrance.name, 'Layton');
    expect(fragrance.notes, isNotEmpty);
  });

  test('Search for fragrances using Scento API', () async {
    // Search for Dior Sauvage
    final fragrances = await fragranceApi.searchFragrances('Dior Sauvage');

    // Print the results
    for (final fragrance in fragrances) {
      print('Name: ${fragrance.name}');
      print('Brand: ${fragrance.brand}');
      print('Family: ${fragrance.family}');
      print('Slug: ${fragrance.slug}');
    }

    // Verify that the API returned results
    expect(fragrances, isNotEmpty);

    // Verify that each fragrance has a name and slug
    for (final fragrance in fragrances) {
      expect(fragrance.name, isNotEmpty);
      expect(fragrance.slug, isNotEmpty);
    }

    // Verify that at least one result matches our search
    expect(
      fragrances.any(
        (fragrance) => fragrance.name.toLowerCase().contains('sauvage'),
      ),
      isTrue,
    );
  });
}
