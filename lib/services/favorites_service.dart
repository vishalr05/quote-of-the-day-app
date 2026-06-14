import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quote.dart';

class FavoritesService {
  static const _storageKey = 'favorite_quotes';

  Future<List<Quote>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];

    return raw
        .map((item) => Quote.fromStoredJson(
              jsonDecode(item) as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<bool> isFavorite(Quote quote) async {
    final favorites = await getFavorites();
    return favorites.any((f) => f == quote);
  }

  Future<void> addFavorite(Quote quote) async {
    final favorites = await getFavorites();
    if (favorites.any((f) => f == quote)) return;

    favorites.insert(0, quote);
    await _saveFavorites(favorites);
  }

  Future<void> removeFavorite(Quote quote) async {
    final favorites = await getFavorites();
    favorites.removeWhere((f) => f == quote);
    await _saveFavorites(favorites);
  }

  Future<void> _saveFavorites(List<Quote> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = favorites
        .map((quote) => jsonEncode(quote.toJson()))
        .toList(growable: false);
    await prefs.setStringList(_storageKey, encoded);
  }
}
