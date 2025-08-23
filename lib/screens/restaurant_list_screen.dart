import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/restaurant.dart';
import '../providers/restaurant_provider.dart';
import '../widgets/custom_error_widget.dart';
import '../widgets/restaurant_card.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<RestaurantProvider>(
          context,
          listen: false,
        ).fetchRestaurants();
      }
    });
  }

  Widget _buildLoadingIndicator() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu_outlined,
              size: 80.0,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16.0),
            Text(
              'No Restaurants Found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8.0),
            Text(
              'There are currently no restaurants to display. Try pulling down to refresh.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantList(
    List<Restaurant> restaurants,
    RestaurantProvider provider,
  ) {
    if (restaurants.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.fetchRestaurants(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: _buildEmptyState(),
              ),
            );
          },
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => provider.fetchRestaurants(),
      child: ListView.builder(
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          return RestaurantCard(restaurant: restaurants[index]);
        },
      ),
    );
  }

  Widget _buildErrorWidget(String message, RestaurantProvider provider) {
    return CustomErrorWidget(message: message, onRetry: () => provider.retry());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurants'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<RestaurantProvider>(
        builder: (context, provider, child) {
          final state = provider.state;

          return switch (state) {
            RestaurantLoading() => _buildLoadingIndicator(),
            RestaurantSuccess(restaurants: final restaurants) =>
              _buildRestaurantList(restaurants, provider),
            RestaurantError(message: final message) => _buildErrorWidget(
              message,
              provider,
            ),
            RestaurantInitial() => _buildLoadingIndicator(),
            // removed unreachable default case
          };
        },
      ),
    );
  }
}
