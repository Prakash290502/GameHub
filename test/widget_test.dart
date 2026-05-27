import 'package:flutter_test/flutter_test.dart';
import 'package:hub_game/models/game_model.dart';

void main() {
  test('GameModel parses mock JSON', () {
    final game = GameModel.fromJson({
      'id': 'g1',
      'title': 'Neon Drift',
      'category': 'Racing',
      'rating': 4.6,
      'reviews': 100,
      'accessType': 'Free to Play',
      'players': '1-4 Online',
      'playtime': '~15 hrs',
      'downloadSize': '4.8 GB',
      'isFeatured': true,
      'isTrending': false,
      'imageUrl': 'https://example.com/img.png',
      'bannerUrl': 'https://example.com/banner.png',
      'description': 'Short tagline',
      'fullDescription': 'Paragraph one.\n\nParagraph two.',
      'screenshots': [
        'https://example.com/ss1.png',
        'https://example.com/ss2.png',
      ],
      'developer': 'Test Dev',
      'releaseDate': '2024-01-01',
      'platforms': ['PC'],
    });

    expect(game.title, 'Neon Drift');
    expect(game.isFreeToPlay, isTrue);
    expect(game.players, '1-4 Online');
    expect(game.screenshots.length, 2);
  });
}
