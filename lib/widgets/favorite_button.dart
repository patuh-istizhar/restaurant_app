import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/restaurant.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  final Restaurant restaurant;
  final double size;

  const FavoriteButton({super.key, required this.restaurant, this.size = 24.0});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, child) {
        final isFavorite = favProvider.isFavoriteSync(restaurant.id);
        final messenger = ScaffoldMessenger.of(context);

        return GestureDetector(
          onTap: () async {
            final currentlyFavorite = favProvider.isFavoriteSync(restaurant.id);
            if (currentlyFavorite) {
              await favProvider.removeFromFavorites(restaurant.id);
            } else {
              await favProvider.addToFavorites(restaurant);
            }

            final message = favProvider.message;
            if (message.isNotEmpty) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: currentlyFavorite
                      ? colorScheme.error
                      : colorScheme.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              favProvider.clearMessage();
            }
          },
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            size: size,
          ),
        );
      },
    );
  }
}
