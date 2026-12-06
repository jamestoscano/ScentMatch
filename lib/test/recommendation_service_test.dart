import 'package:flutter_test/flutter_test.dart';
import 'package:your_app_name/models.dart';
import 'package:your_app_name/services/recommendation_service.dart';

void main() {
  final service = RecommendationService();

  // Sample fragrances for testing
  const fragranceA = Fragrance(
    name: 'Fragrance A',
    slug: 'fragrance-a',
    notes: ['Bergamot', 'Lavender', 'Vanilla'],
    family: 'Aromatic',
  );

  const fragranceB = Fragrance(
    name: 'Fragrance B',
    slug: 'fragrance-b',
    notes: ['Bergamot', 'Lavender', 'Cedar'],
    family: 'Aromatic',
  );

  const fragranceC = Fragrance(
    name: 'Fragrance C',
    slug: 'fragrance-c',
    notes: ['Rose', 'Jasmine', 'Musk'],
    family: 'Floral',
  );

  test('Calculates correct similarity score', () {
    final score = service.calculateSimilarity(
      fragranceA,
      fragranceB,
    );

    // Shared notes: Bergamot, Lavender (2)
    // Unique notes: Bergamot, Lavender, Vanilla, Cedar (4)
    // Jaccard similarity = 2/4 = 0.5
    // Same family = 1
    // Score = (0.5 * 0.7 + 1 * 0.3) * 100 = 65
    expect(score, 65.0);
  });

  test('Ranks similar fragrances above dissimilar ones', () {
    final recommendations = service.getRecommendations(
      [fragranceA],
      [fragranceC, fragranceB],
    );

    expect(recommendations.length, 2);
    expect(recommendations.first.reccomendation.slug, 'fragrance-b');
    expect(
      recommendations.first.similarityScore,
      greaterThan(recommendations.last.similarityScore),
    );
  });

  test('Excludes fragrances already owned', () {
    final recommendations = service.getRecommendations(
      [fragranceA],
      [fragranceA, fragranceB],
    );

    expect(recommendations.length, 1);
    expect(recommendations.first.reccomendation.slug, 'fragrance-b');
  });

  test('Returns empty list for empty collection', () {
    final recommendations = service.getRecommendations(
      [],
      [fragranceA, fragranceB],
    );

    expect(recommendations, isEmpty);
  });

  test('Returns score between 0 and 100', () {
    final score = service.calculateSimilarity(
      fragranceA,
      fragranceC,
    );

    expect(score, inInclusiveRange(0, 100));
  });
}
