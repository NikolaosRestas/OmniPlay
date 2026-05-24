
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

// ── TMDB API Setup ──────────────────────────────────────────────
// FETCH DATA FOR MOVIES SCREEN -----------------------------------
const apiKey = '01f1649e55bb2a7254bfd4ba78fb8e7b';

const Map<int, String> tmdbGenres = {
  28: 'Action',
  12: 'Adventure',
  16: 'Animation',
  35: 'Comedy',
  80: 'Crime',
  18: 'Drama',
  27: 'Horror',
  878: 'Sci-Fi',
  53: 'Thriller',
};

// Fetch movies from TMDB
Future<List<MediaItem>> fetchMovies([String endpoint = 'popular']) async {
  final url =
  Uri.parse('https://api.themoviedb.org/3/movie/$endpoint?api_key=$apiKey');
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

// Remove duplicates for main rows
List<MediaItem> removeDuplicateMovies(
    List<MediaItem> movies, Set<String> usedMovies) {
  return movies.where((movie) {
    if (usedMovies.contains(movie.title)) return false;
    usedMovies.add(movie.title);
    return true;
  }).toList();
}