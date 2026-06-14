import 'package:flutter/material.dart';

import '../models/quote.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({
    super.key,
    required this.quote,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onShare,
    this.compact = false,
  });

  final Quote quote;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onShare;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxWidth = compact ? 600.0 : 720.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Card(
          elevation: 8,
          shadowColor: theme.colorScheme.primary.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: EdgeInsets.all(compact ? 20 : 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.format_quote_rounded,
                      size: compact ? 32 : 40,
                      color: theme.colorScheme.primary,
                    ),
                    const Spacer(),
                    if (onFavoriteToggle != null)
                      IconButton.filledTonal(
                        onPressed: onFavoriteToggle,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSecondaryContainer,
                        ),
                        tooltip: isFavorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                      ),
                  ],
                ),
                SizedBox(height: compact ? 12 : 20),
                Text(
                  quote.content,
                  style: (compact
                          ? theme.textTheme.titleMedium
                          : theme.textTheme.headlineSmall)
                      ?.copyWith(
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: compact ? 16 : 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '— ${quote.author}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    if (onShare != null)
                      IconButton.filledTonal(
                        onPressed: onShare,
                        icon: const Icon(Icons.share_rounded),
                        tooltip: 'Share quote',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
