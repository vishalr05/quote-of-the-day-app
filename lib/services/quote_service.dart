import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote.dart';

class QuoteService {
  QuoteService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Official [api.quotable.io](https://api.quotable.io/random) currently has an
  /// expired SSL certificate. This mirror serves the same Quotable API response.
  static const _randomQuoteUrl = 'https://quotable.vercel.app/random';

  Future<Quote> fetchRandomQuote() async {
    final response = await _client
        .get(Uri.parse(_randomQuoteUrl))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw QuoteException(
        'Failed to load quote (status ${response.statusCode})',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return Quote.fromJson(json);
  }
}

class QuoteException implements Exception {
  QuoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
