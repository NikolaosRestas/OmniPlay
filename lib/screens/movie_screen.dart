import 'package:flutter/material.dart';
import 'package:omni_play_app/utils/app_colors.dart';
import '../models/media_item.dart';
import '../service/movies_for_movie_screen_service.dart';
import '../widgets/hero_banner.dart';
import '../widgets/media_card_for_movie_screen.dart';

// ── MoviesScreen ───────────────────────────────────────────────
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => MoviesScreenState();
}

class MoviesScreenState extends State<MoviesScreen> {
  // Rows
  List<MediaItem> popular = [];
  List<MediaItem> topRated = [];
  List<MediaItem> upcoming = [];
  List<MediaItem> nowPlaying = [];
  List<MediaItem> popularAction = [];
  List<MediaItem> popularThriller = [];

  // Loading flags
  bool loadingPopular = true;
  bool loadingTop = true;
  bool loadingUpcoming = true;
  bool loadingNowPlaying = true;
  bool loadingPopularAction = true;
  bool loadingPopularThriller = true;

  // Filters
  String? filter;
  final filters = ['Action', 'Drama', 'Thriller', '2024'];

  // Track duplicates only for main rows
  final usedMovies = <String>{};

  @override
  void initState() {
    super.initState();
    loadAllRows();
  }

  Future<void> loadAllRows() async {
    await loadPopular();
    await loadTopRated();
    await loadUpcoming();
    await loadNowPlaying();
    await loadPopularAction();
    await loadPopularThriller();
  }

  // ── Loaders ───────────────────────────────────────────────
  Future<void> loadPopular() async {
    final result = await fetchMovies("popular");
    setState(() {
      popular = removeDuplicateMovies(result, usedMovies);
      loadingPopular = false;
    });
  }

  Future<void> loadTopRated() async {
    final result = await fetchMovies("top_rated");
    setState(() {
      topRated = removeDuplicateMovies(result, usedMovies);
      loadingTop = false;
    });
  }

  Future<void> loadUpcoming() async {
    final result = await fetchMovies("upcoming");
    setState(() {
      upcoming = removeDuplicateMovies(result, usedMovies);
      loadingUpcoming = false;
    });
  }

  Future<void> loadNowPlaying() async {
    final result = await fetchMovies("now_playing");
    setState(() {
      nowPlaying = removeDuplicateMovies(result, usedMovies);
      loadingNowPlaying = false;
    });
  }

  Future<void> loadPopularAction() async {
    final result = await fetchMovies("popular");
    setState(() {
      popularAction =
          result.where((m) => m.genres.contains("Action")).toList();
      loadingPopularAction = false;
    });
  }

  Future<void> loadPopularThriller() async {
    final result = await fetchMovies("popular");
    setState(() {
      popularThriller =
          result.where((m) => m.genres.contains("Thriller")).toList();
      loadingPopularThriller = false;
    });
  }

  // ── Filter logic ──────────────────────────────────────────
  List<MediaItem> filterItems(List<MediaItem> items) {
    if (filter == null) return items;
    if (filter == '2024') return items.where((m) => m.year == 2024).toList();
    return items.where((m) => m.genres.contains(filter)).toList();
  }

  Widget buildFilterRow() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.map((tag) {
          final active = filter == tag;
          return GestureDetector(
            onTap: () => setState(() => filter = active ? null : tag),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: active ? AppColors.loadingIndicator : AppColors.filteredRowMovieScreenNotActive,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: active ? AppColors.loadingIndicator : AppColors.filteredRowMovieScreenNotActive),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: active ? AppColors.textStyleMovieScreenActive : AppColors.textStyleMovieScreenActive,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildRow(String title, List<MediaItem> items) {
    final filtered = filterItems(items);
    if (filtered.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
                color: AppColors.textStyleMovieScreenActive, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filtered.length,
            itemBuilder: (context, index) =>
                MediaCard(item: filtered[index]), // <-- Heart & Popup
          ),
        ),
      ],
    );
  }

  // ── Build UI ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.movieScreenBackground,
      appBar: AppBar(
        backgroundColor: AppColors.movieScreenBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.movieScreenArrowBackColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Movies",
          style: TextStyle(
              color: AppColors.textStyleMovieScreenActive, fontWeight: FontWeight.bold, fontSize: 22),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (popular.isNotEmpty) HeroBanner(featured: popular.first),
            const SizedBox(height: 10),
            buildFilterRow(),
            const SizedBox(height: 20),
            if (loadingPopular)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Popular Movies", popular),
            const SizedBox(height: 30),
            if (loadingTop)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Top Rated", topRated),
            const SizedBox(height: 30),
            if (loadingUpcoming)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Upcoming", upcoming),
            const SizedBox(height: 30),
            if (loadingNowPlaying)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Now Playing", nowPlaying),
            const SizedBox(height: 30),
            if (loadingPopularAction)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Popular Action", popularAction),
            const SizedBox(height: 30),
            if (loadingPopularThriller)
              const CircularProgressIndicator(color: AppColors.loadingIndicator)
            else
              buildRow("Popular Thriller", popularThriller),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}