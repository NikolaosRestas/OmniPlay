import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

// ── Fetch Movies from TMDB ────────────────────────────────────────────────────
const Map<int, String> tmdbGenres = {
  28: 'Action',
  53: 'Thriller',
  878: 'Sci-Fi',
};

Future<List<MediaItem>> fetchMovies() async {
  const apiKey = '01f1649e55bb2a7254bfd4ba78fb8e7b';
  final url = Uri.parse(
      'https://api.themoviedb.org/3/movie/popular?api_key=$apiKey');

  final response = await http.get(url);
  final data = json.decode(response.body);

  return (data['results'] as List).map((movie) {
    final genres = (movie['genre_ids'] as List)
        .map((id) => tmdbGenres[id])
        .whereType<String>()
        .toList();

    return MediaItem(
      title: movie['title'],
      imageUrl: 'https://image.tmdb.org/t/p/w500${movie['poster_path']}',
      genres: genres,
      year: int.tryParse(movie['release_date']?.substring(0, 4) ?? '0') ?? 0,
      description: movie['overview'] ?? '',
    );
  }).toList();
}