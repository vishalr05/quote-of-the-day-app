import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/quote.dart';
import '../services/favorites_service.dart';
import '../services/quote_service.dart';
import '../widgets/error_view.dart';
import '../widgets/gradient_background.dart';
import '../widgets/loading_view.dart';
import '../widgets/quote_card.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.quoteService,
    this.favoritesService,
  });

  final QuoteService? quoteService;
  final FavoritesService? favoritesService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final QuoteService _quoteService;
  late final FavoritesService _favoritesService;

  Quote? _quote;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isFavorite = false;
  bool _isTogglingFavorite = false;

  @override
  void initState() {
    super.initState();
    _quoteService = widget.quoteService ?? QuoteService();
    _favoritesService = widget.favoritesService ?? FavoritesService();
    _loadQuote();
  }

  Future<void> _loadQuote() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final quote = await _quoteService.fetchRandomQuote();
      final isFavorite = await _favoritesService.isFavorite(quote);

      if (!mounted) return;
      setState(() {
        _quote = quote;
        _isFavorite = isFavorite;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final quote = _quote;
    if (quote == null || _isTogglingFavorite) return;

    setState(() => _isTogglingFavorite = true);

    try {
      if (_isFavorite) {
        await _favoritesService.removeFavorite(quote);
      } else {
        await _favoritesService.addFavorite(quote);
      }

      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite ? 'Added to favorites' : 'Removed from favorites',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) setState(() => _isTogglingFavorite = false);
    }
  }

  Future<void> _shareQuote() async {
    final quote = _quote;
    if (quote == null) return;

    await SharePlus.instance.share(
      ShareParams(text: quote.shareText),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FavoritesScreen(
          favoritesService: _favoritesService,
        ),
      ),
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
        title: const Text('Quote of the Day'),
        actions: [
          IconButton(
            onPressed: _openFavorites,
            icon: const Icon(Icons.bookmark_rounded),
            tooltip: 'Favorites',
          ),
        ],
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 20,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Daily Inspiration',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover wisdom from great minds',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer
                        .withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 32),
                Expanded(child: _buildBody(isWide)),
                const SizedBox(height: 24),
                _buildActions(isWide),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isWide) {
    if (_isLoading) {
      return const LoadingView();
    }

    if (_errorMessage != null) {
      return ErrorView(
        message: _errorMessage!,
        onRetry: _loadQuote,
      );
    }

    final quote = _quote;
    if (quote == null) {
      return const LoadingView(message: 'Preparing your quote...');
    }

    return SingleChildScrollView(
      child: QuoteCard(
        quote: quote,
        isFavorite: _isFavorite,
        onFavoriteToggle: _toggleFavorite,
        onShare: _shareQuote,
        compact: !isWide,
      ),
    );
  }

  Widget _buildActions(bool isWide) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWide ? 480 : double.infinity),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _loadQuote,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('New Quote'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _quote == null || _isLoading ? null : _shareQuote,
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                      Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
