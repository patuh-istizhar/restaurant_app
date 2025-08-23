import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/data/storage/favorites_storage.dart';
import 'package:restaurant_app/providers/favorites_provider.dart';
import 'package:restaurant_app/widgets/favorite_button.dart';

class _InMemoryStorage implements FavoritesStorage {
  final Set<String> _ids = {};

  @override
  Future<void> clearFavorites() async => _ids.clear();

  @override
  Future<bool> deleteFavorite(String id) async => _ids.remove(id);

  @override
  Future<List<Restaurant>> getFavorites() async => _ids
      .map(
        (id) => Restaurant(
          id: id,
          name: id,
          description: '',
          pictureId: '',
          city: '',
          rating: 0,
        ),
      )
      .toList();

  @override
  Future<void> insertFavorite(Restaurant restaurant) async =>
      _ids.add(restaurant.id);

  @override
  Future<bool> isFavorite(String id) async => _ids.contains(id);
}

void main() {
  testWidgets('FavoriteButton toggles favorite and shows SnackBar', (
    WidgetTester tester,
  ) async {
    final restaurant = Restaurant(
      id: 'r1',
      name: 'Test Resto',
      description: 'Desc',
      pictureId: 'pic',
      city: 'City',
      rating: 4.0,
    );

    final storage = _InMemoryStorage();
    final fake = FavoritesProvider(storage);
    await fake.loadFavorites();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<FavoritesProvider>.value(
          value: fake,
          child: Scaffold(
            body: Center(child: FavoriteButton(restaurant: restaurant)),
          ),
        ),
      ),
    );

    // Initially not favorite
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    // Tap to add to favorites
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();

    // SnackBar with message should appear
    expect(find.byType(SnackBar), findsOneWidget);

    // Icon should change to favorite
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    // Tap to remove
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();

    // A SnackBar should appear for removal
    expect(find.byType(SnackBar), findsOneWidget);

    // Icon back to border
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
