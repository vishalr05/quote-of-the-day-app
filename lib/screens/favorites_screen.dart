import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/quote.dart';
import '../services/favorites_service.dart';
import '../widgets/gradient_background.dart';
import '../widgets/quote_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    this.favoritesService,
  });

  final FavoritesService? favoritesService;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final FavoritesService _favoritesService;
  List<Quote> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _favoritesService = widget.favoritesService ?? FavoritesService();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    final favorites = await _favoritesService.getFavorites();

    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  Future<void> _deleteFavorite(Quote quote) async {
    await _favoritesService.removeFavorite(quote);
    await _loadFavorites();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Removed from favorites'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDelete(Quote quote) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove favorite?'),
        content: const Text(
          'This quote will be removed from your favorites list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _deleteFavorite(quote);
    }
  }

  Future<void> _shareQuote(Quote quote) async {
    await SharePlus.instance.share(
      ShareParams(text: quote.shareText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Favorites'),
      ),
      body: GradientBackground(
        colors: [
          theme.colorScheme.tertiaryContainer,
          theme.colorScheme.secondaryContainer,
          theme.colorScheme.primaryContainer,
        ],
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _favorites.isEmpty
                  ? _buildEmptyState(theme)
                  : _buildFavoritesList(isWide),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                size: 72,
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 16),
              Text(
                'No favorites yet',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the heart on any quote to save it here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesList(bool isWide) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 20,
        vertical: 16,
      ),
      itemCount: _favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final quote = _favorites[index];

        return Dismissible(
          key: ValueKey('${quote.content}-${quote.author}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.delete_rounded,
              color: Colors.white,
            ),
          ),
          confirmDismiss: (_) async {
            await _confirmDelete(quote);
            return false;
          },
          child: Stack(
            children: [
              QuoteCard(
                quote: quote,
                isFavorite: true,
                onShare: () => _shareQuote(quote),
                compact: true,
              ),
              Positioned(
                top: 8,
                right: isWide ? 8 : 0,
                child: IconButton.filledTonal(
                  onPressed: () => _confirmDelete(quote),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  tooltip: 'Delete favorite',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
