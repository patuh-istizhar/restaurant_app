import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/restaurant.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  final Restaurant restaurant;
  final double size;

  const FavoriteButton({super.key, required this.restaurant, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, child) {
        final isFavorite = favProvider.isFavoriteSync(restaurant.id);
        final messenger = ScaffoldMessenger.of(context);

        return IconButton(
          onPressed: () async {
            if (isFavorite) {
              await favProvider.removeFromFavorites(restaurant.id);
            } else {
              await favProvider.addToFavorites(restaurant);
            }

            final message = favProvider.message;
            if (message.isNotEmpty) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: isFavorite ? Colors.orange : Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              favProvider.clearMessage();
            }
          },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : Colors.grey,
            size: size,
          ),
          tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
        );
      },
    );
  }
}
