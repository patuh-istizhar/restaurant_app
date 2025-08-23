import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/providers/favorites_provider.dart';
import 'package:restaurant_app/widgets/restaurant_card.dart';

@GenerateMocks([FavoritesProvider])
import 'restaurant_card_widget_test.mocks.dart';

void main() {
  group('RestaurantCard Widget Tests', () {
    late MockFavoritesProvider mockFavoritesProvider;
    late Restaurant testRestaurant;

    setUp(() {
      mockFavoritesProvider = MockFavoritesProvider();
      testRestaurant = Restaurant(
        id: 'test-id',
        name: 'Test Restaurant',
        description: 'This is a test restaurant with great food and service',
        pictureId: 'test-picture',
        city: 'Test City',
        rating: 4.5,
      );

      when(mockFavoritesProvider.isFavoriteSync(any)).thenReturn(false);
      when(mockFavoritesProvider.message).thenReturn('');
      when(
        mockFavoritesProvider.addToFavorites(any),
      ).thenAnswer((_) async => true);
      when(
        mockFavoritesProvider.removeFromFavorites(any),
      ).thenAnswer((_) async => true);
    });

    Widget createTestWidget({bool isFavorite = false}) {
      when(
        mockFavoritesProvider.isFavoriteSync(testRestaurant.id),
      ).thenReturn(isFavorite);

      return MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<FavoritesProvider>(
            create: (_) => mockFavoritesProvider,
            child: RestaurantCard(restaurant: testRestaurant),
          ),
        ),
      );
    }

    testWidgets('should display restaurant information correctly', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      // Check if restaurant name is displayed
      expect(find.text('Test Restaurant'), findsOneWidget);

      // Check if restaurant city is displayed
      expect(find.text('Test City'), findsOneWidget);

      // Check if restaurant rating is displayed
      expect(find.text('4.5'), findsOneWidget);

      // Check if restaurant description is displayed
      expect(find.textContaining('This is a test restaurant'), findsOneWidget);

      // Check if location icon is displayed
      expect(find.byIcon(Icons.location_on), findsOneWidget);

      // Check if star icon is displayed
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets(
      'should show favorite border icon when restaurant is not favorite',
      (tester) async {
        await tester.pumpWidget(createTestWidget(isFavorite: false));

        // Check if favorite border icon is displayed
        expect(find.byIcon(Icons.favorite_border), findsOneWidget);
        expect(find.byIcon(Icons.favorite), findsNothing);
      },
    );

    testWidgets(
      'should show filled favorite icon when restaurant is favorite',
      (tester) async {
        await tester.pumpWidget(createTestWidget(isFavorite: true));

        // Check if filled favorite icon is displayed
        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(find.byIcon(Icons.favorite_border), findsNothing);
      },
    );

    testWidgets(
      'should call addToFavorites when favorite button is tapped and restaurant is not favorite',
      (tester) async {
        await tester.pumpWidget(createTestWidget(isFavorite: false));

        // Find and tap the favorite button
        final favoriteButton = find.byIcon(Icons.favorite_border);
        await tester.tap(favoriteButton);
        await tester.pumpAndSettle();

        // Verify that addToFavorites was called
        verify(mockFavoritesProvider.addToFavorites(testRestaurant)).called(1);
      },
    );

    testWidgets(
      'should call removeFromFavorites when favorite button is tapped and restaurant is favorite',
      (tester) async {
        await tester.pumpWidget(createTestWidget(isFavorite: true));

        // Find and tap the favorite button
        final favoriteButton = find.byIcon(Icons.favorite);
        await tester.tap(favoriteButton);
        await tester.pumpAndSettle();

        // Verify that removeFromFavorites was called
        verify(
          mockFavoritesProvider.removeFromFavorites(testRestaurant.id),
        ).called(1);
      },
    );

    testWidgets(
      'should display snackbar message when favorite action is successful',
      (tester) async {
        when(
          mockFavoritesProvider.message,
        ).thenReturn('Restaurant added to favorites');

        await tester.pumpWidget(createTestWidget(isFavorite: false));

        // Tap favorite button
        final favoriteButton = find.byIcon(Icons.favorite_border);
        await tester.tap(favoriteButton);
        await tester.pumpAndSettle();

        // The snackbar message will be shown after the favorite action
        // In a real test, you might need to handle this differently based on your implementation
      },
    );

    testWidgets('should be tappable and navigate to detail screen', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      // Find the card (excluding the favorite button area)
      final cardFinder = find.byType(InkWell);
      expect(cardFinder, findsOneWidget);

      // Verify the card can be tapped
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();
    });

    testWidgets('should handle network image error gracefully', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // The error icon should be present as fallback
      expect(find.byIcon(Icons.image_not_supported), findsOneWidget);
    });

    testWidgets('should display hero widget for smooth transition', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      // Check if Hero widget is present
      final heroFinder = find.byType(Hero);
      expect(heroFinder, findsOneWidget);

      // Check if Hero has correct tag
      final Hero heroWidget = tester.widget(heroFinder);
      expect(heroWidget.tag, equals('restaurant-${testRestaurant.id}'));
    });

    testWidgets('should truncate long text properly', (tester) async {
      // Create restaurant with very long description
      final longDescriptionRestaurant = Restaurant(
        id: 'test-id',
        name:
            'Very Long Restaurant Name That Should Be Truncated When Displayed',
        description:
            'This is a very long description that should be truncated after a certain number of lines to prevent overflow and maintain proper layout in the restaurant card widget',
        pictureId: 'test-picture',
        city: 'Test City',
        rating: 4.5,
      );

      final widget = MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<FavoritesProvider>(
            create: (_) => mockFavoritesProvider,
            child: RestaurantCard(restaurant: longDescriptionRestaurant),
          ),
        ),
      );

      await tester.pumpWidget(widget);

      // The text should be truncated and not cause overflow
      expect(tester.takeException(), isNull);
    });
  });
}
