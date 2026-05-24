// ── Fetch Games from RAWG API ─────────────────────────────────────────────────
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

Future<List<MediaItem>> fetchGames() async {
  const apiKey = '16f465a1ae4144ba9fe6d39c063e5e8d';
  final url = Uri.parse(
      'https://api.rawg.io/api/games?key=$apiKey&platforms=187,18&page_size=10');

  final response = await http.get(url);
  final data = json.decode(response.body);

  return (data['results'] as List).map((game) {
    return MediaItem(
      title: game['name'],
      imageUrl: game['background_image'] ?? '',
      genres: (game['genres'] as List)
          .map((g) => g['name'] as String)
          .toList(),
      year: int.tryParse(game['released']?.substring(0, 4) ?? '0') ?? 0,
      rating: (game['rating'] as num?)?.toDouble(),
      metacritic: game['metacritic'] as int?,
    );
  }).toList();
}