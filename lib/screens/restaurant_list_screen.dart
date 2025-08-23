import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
        context.read<RestaurantProvider>().fetchRestaurants();
      }
    });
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
            RestaurantLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            RestaurantSuccess(restaurants: final restaurants) =>
              RefreshIndicator(
                onRefresh: () => provider.fetchRestaurants(),
                child: ListView.builder(
                  itemCount: restaurants.length,
                  itemBuilder: (context, index) {
                    return RestaurantCard(restaurant: restaurants[index]);
                  },
                ),
              ),
            RestaurantError(message: final message) => CustomErrorWidget(
              message: message,
              onRetry: () => provider.retry(),
            ),
            _ => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
