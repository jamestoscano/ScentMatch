import '../models.dart';

class RecommendationService {
  // Calculate how similar two fragrances are
  double calculateSimilarity(
    Fragrance a,
    Fragrance b,
  ) {
    // Compare fragrance notes, Jaccard Similarity = |A ∩ B| / |A ∪ B|
    final notesA = a.notes.map((n) => n.toLowerCase()).toSet();
    final notesB = b.notes.map((n) => n.toLowerCase()).toSet();

    final intersection = notesA.intersection(notesB);
    final union = notesA.union(notesB);

    final noteSimilarity =
        union.isEmpty ? 0.0 : intersection.length / union.length;

    // Compare fragrance families
    double familySimilarity = 0.0;
    if (a.family != null &&
        b.family != null &&
        a.family!.toLowerCase() == b.family!.toLowerCase()) {
      familySimilarity = 1.0;
    }

    // Calculate weighted score
    // noteSimilarity = 70%, familySimilarity = 30%
    final double score = (noteSimilarity * 0.7) + (familySimilarity * 0.3);

    return score * 100;
  }

  // Rank potential recommendations

  List<Recommendation> getRecommendations(
    List<Fragrance> collection,
    List<Fragrance> candidates,
  ) {
    // Cannot generate recommendations without a collection
    if (collection.isEmpty) {
      return [];
    }

    // Exclude fragrances already owned
    final ownedSlugs = collection.map((f) => f.slug).toSet();

    final availableCandidates =
        candidates.where((f) => !ownedSlugs.contains(f.slug)).toList();

    final List<Recommendation> recommendations = [];

    for (final fragrance in availableCandidates) {
      double totalScore = 0.0;
      final Set<String> matching = {};

      // Compare candidate to every owned fragrance
      for (final owned in collection) {
        totalScore += calculateSimilarity(fragrance, owned);

        matching.addAll(
          getMatchingCharacteristics(fragrance, owned),
        );
      }

      // Average similarity across the entire collection
      final averageScore = totalScore / collection.length;

      recommendations.add(
        Recommendation(
          fragrance,
          averageScore,
          matching.toList(),
        ),
      );
    }

    // Sort from highest similarity to lowest
    recommendations.sort(
      (a, b) => b.similarityScore.compareTo(a.similarityScore),
    );

    return recommendations;
  }

  List<String> getMatchingCharacteristics(
    Fragrance a,
    Fragrance b,
  ) {
    final notesA = a.notes.map((n) => n.toLowerCase()).toSet();
    final notesB = b.notes.map((n) => n.toLowerCase()).toSet();

    final matching = notesA.intersection(notesB);

    if (a.family != null &&
        b.family != null &&
        a.family!.toLowerCase() == b.family!.toLowerCase()) {
      matching.add(a.family!);
    }

    return matching.toList();
  }
}
