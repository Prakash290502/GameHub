import 'package:flutter/foundation.dart';

import '../models/banner_model.dart';
import '../models/category_model.dart';
import '../models/game_model.dart';
import '../services/game_repository.dart';

class GameProvider extends ChangeNotifier {
  GameProvider(this._repo);

  final GameRepository _repo;

  bool loading = true;
  String? error;
  String selectedCategory = 'All';
  String searchQuery = '';

  List<GameModel> get allGames => _repo.games;
  List<GameModel> get featured => _repo.featured;
  List<GameModel> get trending => _repo.trending;
  List<BannerModel> get banners => _repo.banners;
  List<CategoryModel> get categories => _repo.categories;

  List<GameModel> get filteredGames {
    var list = _repo.byCategory(selectedCategory);
    final q = searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (g) =>
                g.title.toLowerCase().contains(q) ||
                g.category.toLowerCase().contains(q) ||
                g.developer.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  Future<void> loadGames() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await _repo.load();
      loading = false;
    } catch (e) {
      error = 'Could not load games. Pull to retry.';
      loading = false;
    }
    notifyListeners();
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  GameModel? gameById(String id) => _repo.findById(id);

  /// Other games in the same category (for detail screen).
  List<GameModel> relatedGames(String gameId, {int limit = 6}) {
    final game = gameById(gameId);
    if (game == null) return [];
    return allGames
        .where((g) => g.id != gameId && g.category == game.category)
        .take(limit)
        .toList();
  }
}
