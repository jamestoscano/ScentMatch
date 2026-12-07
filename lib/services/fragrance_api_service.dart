import 'dart:convert';
import '../models.dart';
import 'package:http/http.dart' as http;

abstract interface class FragranceApiService {
  Future<List<Fragrance>> searchFragrances(String query);

  Future<Fragrance> getFragranceBySlug(String slug);

  Future<List<Fragrance>> getSimilarFragrances(String slug);
}

class ScentoFragranceApiService implements FragranceApiService {
  @override
  //Search fragrances by query string
  Future<List<Fragrance>> searchFragrances(String query) async {
    final uri = Uri.https(
      'www.scento.com',
      '/api/perfume/v1/search',
      {
        'q': query,
        'kind': 'perfume',
      },
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to search fragrances: ${response.statusCode}');
    }

    final jsonResponse = jsonDecode(response.body);
    final detail = jsonResponse['detail'];
    final fragrancesJson = detail['matches'] as List<dynamic>;

    return fragrancesJson
        .map((json) {
          final fragranceData = json as Map<String, dynamic>;
          final pageUrl = fragranceData['page'] as String?;

          // Reject entries without a valid product-specific URL.
          if (pageUrl == null) return null;

          final uri = Uri.tryParse(pageUrl);
          if (uri == null) return null;

          final segments =
              uri.pathSegments.where((segment) => segment.isNotEmpty).toList();

          // valid url:
          // /perfumes/layton-parfums-de-marly

          // Reject generic URLs without a slug
          if (segments.length != 2 || segments.first != 'perfumes') {
            return null;
          }

          final slug = segments.last;

          // Convert the valid search result to a Fragrance
          return Fragrance.fromJson(
            fragranceData,
            slug: slug,
          );
        })
        .whereType<Fragrance>()
        .toList();
  }

  // Get fragrance details by slug
  @override
  Future<Fragrance> getFragranceBySlug(String slug) async {
    final uri = Uri.https(
      'www.scento.com',
      '/api/perfume/v1/perfumes/$slug',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to retrieve fragrance: ${response.statusCode}',
      );
    }

    final jsonResponse = jsonDecode(response.body);
    final fragranceJson = jsonResponse['detail'] as Map<String, dynamic>;
    if (fragranceJson['found'] == false) {
      throw Exception('Fragrance not found: $slug');
    }

    return Fragrance.fromJson(fragranceJson, slug: slug);
  }

  @override
  Future<List<Fragrance>> getSimilarFragrances(String slug) async {
    final uri = Uri.https(
      'www.scento.com',
      '/api/perfume/v1/perfumes/$slug/neighbours',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to retrieve similar fragrances: ${response.statusCode}',
      );
    }

    final jsonResponse = jsonDecode(response.body);
    final detail = jsonResponse['detail'] as Map<String, dynamic>;
    final similarJson = detail['neighbours'] as List<dynamic>;

    final List<Fragrance> fragrances = [];
    final Set<String> seenSlugs = {};

    // Limit the number of candidate API requests
    for (final json in similarJson) {
      if (fragrances.length >= 5) break;

      final fragranceData = json as Map<String, dynamic>;
      final pageUrl = fragranceData['page'] as String?;

      if (pageUrl == null) continue;

      final path = Uri.parse(pageUrl).pathSegments;

      // Only accept fragrance-specific URLs
      if (path.length != 2 || path.first != 'perfumes') {
        continue;
      }

      final candidateSlug = path.last;

      if (candidateSlug == slug || !seenSlugs.add(candidateSlug)) {
        continue;
      }

      try {
        // Fetch the complete profile, including notes
        final fragrance = await getFragranceBySlug(candidateSlug);
        fragrances.add(fragrance);
      } catch (e) {
        // Skip candidates whose details cannot be retrieved
        print('Skipping $candidateSlug: $e');
      }
    }

    return fragrances;
  }
}
