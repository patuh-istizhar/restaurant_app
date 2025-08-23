import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/data/storage/favorites_storage.dart';
import 'package:restaurant_app/providers/favorites_provider.dart';
import 'package:restaurant_app/widgets/restaurant_card.dart';

// A lightweight provider for testing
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
  testWidgets('RestaurantCard handles long text without overflow', (
    WidgetTester tester,
  ) async {
    final longText = List.filled(200, 'LongText').join(' ');

    final restaurant = Restaurant(
      id: 'long1',
      name: longText,
      description: longText,
      pictureId: 'pic',
      city: longText,
      rating: 4.5,
    );

    final storage = _InMemoryStorage();
    final provider = FavoritesProvider(storage);
    await provider.loadFavorites();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<FavoritesProvider>.value(
          value: provider,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300, // constrained width to reproduce overflow risk
                child: RestaurantCard(restaurant: restaurant),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Ensure there were no layout exceptions (including overflow)
    expect(tester.takeException(), isNull);

    // Basic UI checks
    expect(find.byType(RestaurantCard), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(IconButton), findsOneWidget);
  });
}
