import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

// ── Fetch Books from Google Books API ────────────────────────────────────────
Future<List<MediaItem>> fetchBooks({
  String subject = 'bestsellers',
}) async {
  try {
    const apiKey = 'AIzaSyAxXqxWgJKCGbvXVDTRZX4ijgOMC8u1Sx8';
    final url = Uri.parse(
        'https://www.googleapis.com/books/v1/volumes?q=$subject&orderBy=relevance&maxResults=20&key=$apiKey');

    final response = await http.get(url);

    debugPrint('Books status: ${response.statusCode}');

    // Handle rate limiting or other errors
    if (response.statusCode == 429) {
      debugPrint('Rate limit exceeded, try again later.');
      return [];
    } else if (response.statusCode != 200) {
      debugPrint('Books API error: ${response.statusCode}');
      return [];
    }

    final data = json.decode(response.body);
    final items = data['items'] as List? ?? [];

    final List<MediaItem> results = [];

    for (final book in items) {
      try {
        final info = book['volumeInfo'];
        if (info == null) continue;

        final imageLinks = info['imageLinks'];
        String imageUrl =
            'https://placehold.co/128x192/333/white?text=No+Image';
        if (imageLinks != null) {
          imageUrl = (imageLinks['extraLarge'] ??
              imageLinks['large'] ??
              imageLinks['medium'] ??
              imageLinks['thumbnail'] ??
              imageUrl)
              .toString()
              .replaceAll('http://', 'https://');
        }

        final rawCategories = info['categories'];
        final genres = (rawCategories is List)
            ? rawCategories.map((c) => c.toString()).toList()
            : <String>[];

        final rawDate = info['publishedDate'];
        final year = rawDate is String
            ? int.tryParse(rawDate.substring(
            0, rawDate.length >= 4 ? 4 : rawDate.length)) ??
            0
            : 0;

        results.add(MediaItem(
          title: info['title']?.toString() ?? 'Unknown',
          imageUrl: imageUrl,
          genres: genres,
          year: year,
          description: info['description']?.toString() ?? '',
        ));
      } catch (_) {
        continue;
      }
    }

    debugPrint('Books loaded: ${results.length}');
    return results;
  } catch (e) {
    debugPrint('fetchBooks error: $e');
    return [];
  }
}