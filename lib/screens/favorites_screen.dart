import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/restaurant.dart';
import '../providers/favorites_provider.dart';
import '../widgets/custom_error_widget.dart'; // Added import
import '../widgets/restaurant_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<FavoritesProvider>(context, listen: false).loadFavorites();
      }
    });
  }

  Widget _buildEmptyFavoritesView(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border,
                size: 64.0,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              'Belum Ada Favorit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              'Tambahkan restoran ke favorit untuk melihatnya di sini',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24.0),
            FilledButton.icon(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                // Consider navigating to the main restaurant list screen if not just popping
              },
              icon: const Icon(Icons.explore),
              label: const Text('Jelajahi Restoran'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesListView(
    List<Restaurant> favorites,
    FavoritesProvider provider,
  ) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () => provider.loadFavorites(),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16.0),
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: theme.colorScheme.primary,
                  size: 20.0,
                ),
                const SizedBox(width: 12.0),
                Text(
                  '${favorites.length} restoran favorit',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                return RestaurantCard(restaurant: favorites[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String message, FavoritesProvider provider) {
    return CustomErrorWidget(
      message: message,
      onRetry: () => provider.loadFavorites(),
    );
  }

  Widget _buildAppBarActions(BuildContext context, FavoritesProvider provider) {
    if (provider.favorites.isEmpty || provider.hasError) {
      return const SizedBox.shrink();
    }

    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'clear_all') {
          _showClearAllDialog(context, provider);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'clear_all',
          child: Row(
            children: [
              Icon(Icons.clear_all, size: 20.0),
              SizedBox(width: 8.0),
              Text('Hapus Semua'),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restoran Favorit'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, provider, child) =>
                _buildAppBarActions(context, provider),
          ),
        ],
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, provider, child) {
          // Scenario 1: Initial loading (no data, no error yet)
          if (provider.isLoading &&
              provider.favorites.isEmpty &&
              !provider.hasError) {
            return const Center(child: CircularProgressIndicator());
          }

          // Scenario 2: Error and no data to display
          if (provider.hasError && provider.favorites.isEmpty) {
            return _buildErrorWidget(provider.message, provider);
          }

          // Scenario 3: Loaded but empty list (or error occurred but clearing it shows empty)
          if (provider.favorites.isEmpty) {
            return _buildEmptyFavoritesView(context);
          }

          // Scenario 4: Successfully loaded data
          return _buildFavoritesListView(provider.favorites, provider);
        },
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, FavoritesProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Semua Favorit?'),
          content: const Text(
            'Semua restoran akan dihapus dari daftar favorit. Tindakan ini tidak dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final messenger = ScaffoldMessenger.of(context);
                // Show a loading indicator or disable button while clearing
                final favoriteIds = provider.favorites
                    .map((r) => r.id)
                    .toList();
                bool allSucceeded = true;
                for (String id in favoriteIds) {
                  final success = await provider.removeFromFavorites(id);
                  if (!success) allSucceeded = false;
                }
                // Use the captured messenger to show a snackbar after async work
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      allSucceeded
                          ? 'Semua favorit telah dihapus.'
                          : 'Sebagian favorit gagal dihapus.',
                    ),
                  ),
                );
              },
              child: const Text('Hapus Semua'),
            ),
          ],
        );
      },
    );
  }
}
