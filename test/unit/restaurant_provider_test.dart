import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/data/models/restaurant_detail.dart';
import 'package:restaurant_app/data/services/api_service.dart';
import 'package:restaurant_app/providers/restaurant_provider.dart';

// This will generate a mock class for ApiService
@GenerateMocks([ApiService])
import 'restaurant_provider_test.mocks.dart';

void main() {
  group('RestaurantProvider Tests', () {
    late RestaurantProvider restaurantProvider;
    late MockApiService mockApiService;

    setUp(() {
      mockApiService = MockApiService();
      restaurantProvider = RestaurantProvider(apiService: mockApiService);
    });

    group('Initial State', () {
      test('should have initial state as RestaurantInitial', () {
        expect(restaurantProvider.state, isA<RestaurantInitial>());
        expect(restaurantProvider.detailState, isA<RestaurantDetailInitial>());
      });
    });

    group('Fetch Restaurants', () {
      test(
        'should emit RestaurantSuccess when API call is successful',
        () async {
          // Arrange
          final mockRestaurants = [
            Restaurant(
              id: '1',
              name: 'Test Restaurant 1',
              description: 'Test Description 1',
              pictureId: 'test1',
              city: 'Test City 1',
              rating: 4.5,
            ),
            Restaurant(
              id: '2',
              name: 'Test Restaurant 2',
              description: 'Test Description 2',
              pictureId: 'test2',
              city: 'Test City 2',
              rating: 4.0,
            ),
          ];

          when(
            mockApiService.getRestaurants(),
          ).thenAnswer((_) async => mockRestaurants);

          // Act
          await restaurantProvider.fetchRestaurants();

          // Assert
          expect(restaurantProvider.state, isA<RestaurantSuccess>());
          final successState = restaurantProvider.state as RestaurantSuccess;
          expect(successState.restaurants, equals(mockRestaurants));
          expect(successState.restaurants.length, equals(2));

          verify(mockApiService.getRestaurants()).called(1);
        },
      );

      test('should emit RestaurantError when API call fails', () async {
        // Arrange
        const errorMessage = 'Network error occurred';
        when(
          mockApiService.getRestaurants(),
        ).thenThrow(Exception(errorMessage));

        // Act
        await restaurantProvider.fetchRestaurants();

        // Assert
        expect(restaurantProvider.state, isA<RestaurantError>());
        final errorState = restaurantProvider.state as RestaurantError;
        expect(errorState.message, contains(errorMessage));

        verify(mockApiService.getRestaurants()).called(1);
      });

      test('should emit RestaurantLoading before API call', () async {
        // Arrange
        when(mockApiService.getRestaurants()).thenAnswer((_) async => []);

        // Act
        final future = restaurantProvider.fetchRestaurants();

        // Assert loading state immediately after calling fetch
        expect(restaurantProvider.state, isA<RestaurantLoading>());

        await future;
      });
    });

    group('Fetch Restaurant Detail', () {
      test(
        'should emit RestaurantDetailSuccess when API call is successful',
        () async {
          // Arrange
          final mockRestaurantDetail = RestaurantDetail(
            id: '1',
            name: 'Test Restaurant',
            description: 'Test Description',
            pictureId: 'test1',
            city: 'Test City',
            rating: 4.5,
            address: 'Test Address',
            categories: [],
            menus: Menus(foods: [], drinks: []),
            customerReviews: [],
          );

          when(
            mockApiService.getRestaurantDetail('1'),
          ).thenAnswer((_) async => mockRestaurantDetail);

          // Act
          await restaurantProvider.fetchRestaurantDetail('1');

          // Assert
          expect(
            restaurantProvider.detailState,
            isA<RestaurantDetailSuccess>(),
          );
          final successState =
              restaurantProvider.detailState as RestaurantDetailSuccess;
          expect(successState.restaurant, equals(mockRestaurantDetail));

          verify(mockApiService.getRestaurantDetail('1')).called(1);
        },
      );

      test('should emit RestaurantDetailError when API call fails', () async {
        // Arrange
        const errorMessage = 'Restaurant not found';
        when(
          mockApiService.getRestaurantDetail('1'),
        ).thenThrow(Exception(errorMessage));

        // Act
        await restaurantProvider.fetchRestaurantDetail('1');

        // Assert
        expect(restaurantProvider.detailState, isA<RestaurantDetailError>());
        final errorState =
            restaurantProvider.detailState as RestaurantDetailError;
        expect(errorState.message, contains(errorMessage));

        verify(mockApiService.getRestaurantDetail('1')).called(1);
      });
    });

    group('Add Review', () {
      test(
        'should return true and refresh detail when review is added successfully',
        () async {
          // Arrange
          const restaurantId = '1';
          const name = 'Test User';
          const review = 'Great restaurant!';

          when(
            mockApiService.addReview(restaurantId, name, review),
          ).thenAnswer((_) async => true);

          final mockRestaurantDetail = RestaurantDetail(
            id: restaurantId,
            name: 'Test Restaurant',
            description: 'Test Description',
            pictureId: 'test1',
            city: 'Test City',
            rating: 4.5,
            address: 'Test Address',
            categories: [],
            menus: Menus(foods: [], drinks: []),
            customerReviews: [],
          );

          when(
            mockApiService.getRestaurantDetail(restaurantId),
          ).thenAnswer((_) async => mockRestaurantDetail);

          // Act
          final result = await restaurantProvider.addReview(
            restaurantId,
            name,
            review,
          );

          // Assert
          expect(result, isTrue);
          verify(
            mockApiService.addReview(restaurantId, name, review),
          ).called(1);
          verify(mockApiService.getRestaurantDetail(restaurantId)).called(1);
        },
      );

      test('should return false when review addition fails', () async {
        // Arrange
        const restaurantId = '1';
        const name = 'Test User';
        const review = 'Great restaurant!';

        when(
          mockApiService.addReview(restaurantId, name, review),
        ).thenThrow(Exception('Failed to add review'));

        // Act
        final result = await restaurantProvider.addReview(
          restaurantId,
          name,
          review,
        );

        // Assert
        expect(result, isFalse);
        verify(mockApiService.addReview(restaurantId, name, review)).called(1);
      });
    });

    group('Retry Methods', () {
      test('retry should call fetchRestaurants', () async {
        // Arrange
        when(mockApiService.getRestaurants()).thenAnswer((_) async => []);

        // Act
        restaurantProvider.retry();

        // Assert - Give some time for async operation
        await Future.delayed(const Duration(milliseconds: 100));
        verify(mockApiService.getRestaurants()).called(1);
      });

      test(
        'retryDetail should call fetchRestaurantDetail with correct id',
        () async {
          // Arrange
          const restaurantId = '1';
          final mockRestaurantDetail = RestaurantDetail(
            id: restaurantId,
            name: 'Test Restaurant',
            description: 'Test Description',
            pictureId: 'test1',
            city: 'Test City',
            rating: 4.5,
            address: 'Test Address',
            categories: [],
            menus: Menus(foods: [], drinks: []),
            customerReviews: [],
          );

          when(
            mockApiService.getRestaurantDetail(restaurantId),
          ).thenAnswer((_) async => mockRestaurantDetail);

          // Act
          restaurantProvider.retryDetail(restaurantId);

          // Assert - Give some time for async operation
          await Future.delayed(const Duration(milliseconds: 100));
          verify(mockApiService.getRestaurantDetail(restaurantId)).called(1);
        },
      );
    });
  });
}
