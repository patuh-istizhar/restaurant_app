import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/database_helper.dart';
import '../data/models/restaurant.dart';
import '../data/storage/favorites_storage.dart';
import '../data/storage/prefs_favorites_storage.dart';

class FavoritesProvider with ChangeNotifier {
  final FavoritesStorage storage;

  FavoritesProvider(this.storage);

  var _favorites = <Restaurant>[];
  List<Restaurant> get favorites => _favorites;

  var _isLoading = false;
  bool get isLoading => _isLoading;

  var _message = '';
  String get message => _message;

  static Future<FavoritesProvider> createDefault() async {
    // On web, prefer SharedPreferences (simple JSON). On other platforms, use DatabaseHelper.
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return FavoritesProvider(PrefsFavoritesStorage(prefs));
    }

    // Keep existing DatabaseHelper behaviour for native platforms.
    return FavoritesProvider(_DatabaseHelperAdapter(DatabaseHelper.instance));
  }

  /// Synchronous default instance (uses DatabaseHelper adapter). Use when
  /// you cannot await asynchronous initialization.
  static FavoritesProvider defaultSync() {
    return FavoritesProvider(_DatabaseHelperAdapter(DatabaseHelper.instance));
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await storage.getFavorites();
      _message = _favorites.isEmpty ? 'Belum ada restoran favorit' : '';
    } catch (e) {
      _message = 'Gagal memuat data favorit';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToFavorites(Restaurant restaurant) async {
    try {
      await storage.insertFavorite(restaurant);
      _favorites.add(restaurant);
      _message = '${restaurant.name} ditambahkan ke favorit';
      notifyListeners();
      return true;
    } catch (e) {
      _message = 'Gagal menambahkan ke favorit';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFromFavorites(String restaurantId) async {
    try {
      final deleted = await storage.deleteFavorite(restaurantId);
      if (!deleted) {
        _message = 'Gagal menghapus dari favorit';
        notifyListeners();
        return false;
      }
      final restaurant = _favorites.firstWhere((r) => r.id == restaurantId);
      _favorites.removeWhere((r) => r.id == restaurantId);
      _message = '${restaurant.name} dihapus dari favorit';
      notifyListeners();
      return true;
    } catch (e) {
      _message = 'Gagal menghapus dari favorit';
      notifyListeners();
      return false;
    }
  }

  Future<bool> isFavorite(String restaurantId) async {
    return await storage.isFavorite(restaurantId);
  }

  bool isFavoriteSync(String restaurantId) {
    return _favorites.any((restaurant) => restaurant.id == restaurantId);
  }

  void clearMessage() {
    _message = '';
    notifyListeners();
  }
}

// Adapter to keep using DatabaseHelper without changing its API
class _DatabaseHelperAdapter implements FavoritesStorage {
  final DatabaseHelper helper;

  _DatabaseHelperAdapter(this.helper);

  @override
  Future<void> clearFavorites() async => helper.clearFavorites();

  @override
  Future<bool> deleteFavorite(String id) async {
    final count = await helper.deleteFavorite(id);
    return count > 0;
  }

  @override
  Future<List<Restaurant>> getFavorites() async => helper.getFavorites();

  @override
  Future<void> insertFavorite(Restaurant restaurant) async =>
      helper.insertFavorite(restaurant);

  @override
  Future<bool> isFavorite(String id) async => helper.isFavorite(id);
}
