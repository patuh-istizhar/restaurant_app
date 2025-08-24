import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/data/services/api_service.dart';
import 'package:restaurant_app/data/storage/favorites_storage.dart';
import 'package:restaurant_app/providers/favorites_provider.dart';
import 'package:restaurant_app/providers/restaurant_provider.dart';
import 'package:restaurant_app/screens/main_navigation_screen.dart';

class FakeApiService extends ApiService {
  @override
  Future<List<Restaurant>> getRestaurants() async {
    return [
      Restaurant(
        id: 'i1',
        name: 'Integration Resto',
        description: 'Desc',
        pictureId: 'p1',
        city: 'City',
        rating: 4.2,
      ),
    ];
  }
}

class InMemoryFavoritesStorage implements FavoritesStorage {
  final List<Restaurant> _items = [];

  @override
  Future<void> clearFavorites() async => _items.clear();

  @override
  Future<bool> deleteFavorite(String id) async {
    final before = _items.length;
    _items.removeWhere((r) => r.id == id);
    return before != _items.length;
  }

  @override
  Future<List<Restaurant>> getFavorites() async => List.from(_items);

  @override
  Future<void> insertFavorite(Restaurant restaurant) async {
    _items.removeWhere((r) => r.id == restaurant.id);
    _items.add(restaurant);
  }

  @override
  Future<bool> isFavorite(String id) async => _items.any((r) => r.id == id);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add favorite then find it in Favorites tab', (tester) async {
    final fakeApi = FakeApiService();
    final favStorage = InMemoryFavoritesStorage();
    final restaurantProvider = RestaurantProvider(apiService: fakeApi);
    final favoritesProvider = FavoritesProvider(favStorage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<RestaurantProvider>.value(
            value: restaurantProvider,
          ),
          ChangeNotifierProvider<FavoritesProvider>.value(
            value: favoritesProvider,
          ),
        ],
        child: const MaterialApp(home: MainNavigationScreen()),
      ),
    );

    // Let the providers do initial work
    await tester.pumpAndSettle();

    // Expect the restaurant list item to be visible
    expect(find.text('Integration Resto'), findsOneWidget);

    // Find the favorite icon in the card and tap it.
    // FavoriteButton shows Icons.favorite_border when not favorite, so find by icon.
    final favIcon = find.byIcon(Icons.favorite_border).first;
    await tester.tap(favIcon);
    await tester.pumpAndSettle();

    // Switch to Favorites tab by tapping its destination (label 'Favorit')
    // The NavigationBar displays labels, so we can find by text.
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();

    // Now the favorite entry should be visible in favorites screen
    expect(find.text('Integration Resto'), findsOneWidget);
  });
}
