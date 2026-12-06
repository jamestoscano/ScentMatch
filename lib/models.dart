class Fragrance {
  final String name;
  final String slug;
  final String? brand;
  final List<String> notes;
  final String? family;
  final List<String> accords;

  const Fragrance({
    required this.name,
    required this.slug,
    this.brand,
    this.notes = const [],
    this.family,
    this.accords = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'slug': slug,
      'brand': brand,
      'notes': notes,
      'family': family,
      'accords': accords,
    };
  }

  factory Fragrance.fromJson(
    Map<String, dynamic> j, {
    required String slug,
  }) {
    // Fragrance notes can be nested inside a pyramid
    final pyramid = j['pyramid'] as Map<String, dynamic>?;

    List<String> notes = [];

    if (pyramid != null) {
      notes = [
        ...List<String>.from(pyramid['top'] ?? []),
        ...List<String>.from(pyramid['heart'] ?? []),
        ...List<String>.from(pyramid['base'] ?? []),
      ];
    } else if (j['notes'] != null) {
      notes = List<String>.from(j['notes']);
    }

    return Fragrance(
      name: j['name'],
      slug: slug,
      brand: j['house'],
      notes: notes,
      family: j['family'],
      accords: const [],
    );
  }
}

class Recommendation {
  final Fragrance recommendation;
  final double similarityScore;
  final List<String> matchingCharacteristics;

  Recommendation(
    this.recommendation,
    this.similarityScore,
    this.matchingCharacteristics,
  );
}
