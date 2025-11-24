
class Restaurant {
  final String id;
  final String name;
  final double rating;
  final List<String> cuisines;
  final List<String> areas;
  final int etaMin;

  Restaurant({
    required this.id,
    required this.name,
    required this.rating,
    required this.cuisines,
    required this.areas,
    required this.etaMin,
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) => Restaurant(
        id: j['id'],
        name: j['name'],
        rating: (j['rating'] as num).toDouble(),
        cuisines: List<String>.from(j['cuisines'] ?? const []),
        areas: List<String>.from(j['areas'] ?? const []),
        etaMin: j['etaMin'] ?? 30,
      );
}
