class GameModel {
  const GameModel({
    required this.id,
    required this.title,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.isFeatured,
    required this.isTrending,
    required this.imageUrl,
    required this.bannerUrl,
    required this.description,
    required this.fullDescription,
    required this.screenshots,
    required this.developer,
    required this.releaseDate,
    required this.platforms,
    required this.downloadSize,
    required this.accessType,
    required this.players,
    required this.playtime,
  });

  final String id;
  final String title;
  final String category;
  final double rating;
  final int reviews;
  final bool isFeatured;
  final bool isTrending;
  final String imageUrl;
  final String bannerUrl;
  final String description;
  final String fullDescription;
  final List<String> screenshots;
  final String developer;
  final String releaseDate;
  final List<String> platforms;
  final String downloadSize;

  /// How you get the game: Free to Play, Premium, Hub Included, etc.
  final String accessType;

  /// Multiplayer / co-op info.
  final String players;

  /// Typical playtime hint.
  final String playtime;

  bool get isFreeToPlay =>
      accessType.toLowerCase().contains('free');

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      isFeatured: json['isFeatured'] as bool,
      isTrending: json['isTrending'] as bool,
      imageUrl: json['imageUrl'] as String,
      bannerUrl: json['bannerUrl'] as String,
      description: json['description'] as String,
      fullDescription: json['fullDescription'] as String? ?? json['description'] as String,
      screenshots: (json['screenshots'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      developer: json['developer'] as String,
      releaseDate: json['releaseDate'] as String,
      platforms: (json['platforms'] as List<dynamic>).cast<String>(),
      downloadSize: json['downloadSize'] as String? ?? '—',
      accessType: json['accessType'] as String? ?? 'Standard',
      players: json['players'] as String? ?? 'Single Player',
      playtime: json['playtime'] as String? ?? '—',
    );
  }
}
