import 'package:flutter/material.dart';
import 'package:omni_play_app/utils/app_colors.dart';
import '../models/media_item.dart';
import '../service/books_for_home_screen_service.dart';
import '../service/games_for_home_screen_service.dart';
import '../service/movies_for_home_screen_service.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_row_for_home_screen.dart';

// ── Home Screen ──────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<MediaItem> movies = [];
  List<MediaItem> games = [];
  List<MediaItem> books = [];

  bool isLoadingMovies = true;
  bool isLoadingGames = true;
  bool isLoadingBooks = true;

  String? movieFilter;
  String? gameFilter;
  String? bookFilter = 'All';

  final List<String> filters = ['Action', 'Thriller', '2024'];
  final List<String> bookFilters = [
    'All',
    'Fiction',
    'Thriller',
    'Biography',
    'Fantasy'
  ];

  final Map<String, String> bookSubjects = {
    'All': 'bestsellers',
    'Fiction': 'fiction',
    'Thriller': 'thriller',
    'Biography': 'biography',
    'Fantasy': 'fantasy',
  };

  @override
  void initState() {
    super.initState();
    loadMovies();
    loadGames();
    loadBooks(subject: bookSubjects[bookFilter!]!);
  }

  Future<void> loadMovies() async {
    try {
      final result = await fetchMovies();
      setState(() {
        movies = result;
        isLoadingMovies = false;
      });
    } catch (e) {
      setState(() => isLoadingMovies = false);
    }
  }

  Future<void> loadGames() async {
    try {
      final result = await fetchGames();
      setState(() {
        games = result;
        isLoadingGames = false;
      });
    } catch (e) {
      setState(() => isLoadingGames = false);
    }
  }

  // ── _loadBooks with fallback for rate limits ────────────────────────────────
  Future<void> loadBooks({String subject = 'bestsellers'}) async {
    setState(() => isLoadingBooks = true);
    try {
      final result = await fetchBooks(subject: subject);
      if (result.isEmpty) {
        // Fallback placeholder so UI doesn't show empty
        setState(() {
          books = [
            MediaItem(
              title: 'No books found',
              imageUrl: 'https://placehold.co/128x192/333/white?text=No+Books',
              genres: [],
              year: 0,
              description: 'Try again later or change the filter.',
            )
          ];
        });
      } else {
        setState(() => books = result);
      }
    } catch (e) {
      debugPrint('loadBooks error: $e');
    } finally {
      setState(() => isLoadingBooks = false);
    }
  }

  List<MediaItem> filterItems(List<MediaItem> items, String? filter) {
    if (filter == null) return items;
    if (filter == '2024') return items.where((i) => i.year == 2024).toList();
    return items.where((i) => i.genres.contains(filter)).toList();
  }

  // ── Filter Row ───────────────────────────────────────────────────────────────
  Widget buildFilterRow(
      String? selectedFilter,
      List<String> filterList,
      Function(String) onTap,
      ) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filterList.map((tag) {
          final active = selectedFilter == tag;
          return GestureDetector(
            onTap: () => onTap(active ? '' : tag),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: active ? AppColors.filterHomeScreenPicked : AppColors.filterHomeScreenUnpicked,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.filterHomeScreenPicked : AppColors.filterHomeScreenUnpicked,
                ),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: active ? AppColors.textStyleHomeScreenActive : AppColors.textStyleHomeScreenNotActive,
                  fontSize: 13,
                  fontWeight: active ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredMovies = filterItems(movies, movieFilter);
    final filteredGames = filterItems(games, gameFilter);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Hero Banner ──────────────────────
              if (movies.isNotEmpty)
                HeroBanner(featured: movies.first),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Browse movies, games, and books",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Movies Section ───────────────────
              buildFilterRow(movieFilter, filters, (tag) {
                setState(() => movieFilter = tag.isEmpty ? null : tag);
              }),
              const SizedBox(height: 8),
              if (isLoadingMovies)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.loadingIndicator),
                  ),
                )
              else
                SectionRow(
                  title: "Trending Movies",
                  icon: Icons.movie,
                  items: filteredMovies,
                ),

              const SizedBox(height: 24),

              // ── Games Section ────────────────────
              buildFilterRow(gameFilter, filters, (tag) {
                setState(() => gameFilter = tag.isEmpty ? null : tag);
              }),
              const SizedBox(height: 8),
              if (isLoadingGames)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.loadingIndicator),
                  ),
                )
              else
                SectionRow(
                  title: "Top PS Games",
                  icon: Icons.videogame_asset,
                  items: filteredGames,
                ),

              const SizedBox(height: 24),

              // ── Books Section ────────────────────
              buildFilterRow(bookFilter, bookFilters, (tag) {
                final newFilter = tag.isEmpty ? 'All' : tag;
                setState(() => bookFilter = newFilter);
                final subject = bookSubjects[newFilter] ?? 'bestsellers';
                loadBooks(subject: subject);
              }),
              const SizedBox(height: 8),
              if (isLoadingBooks)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.loadingIndicator),
                  ),
                )
              else
                SectionRow(
                  title: "Popular Books",
                  icon: Icons.menu_book,
                  items: books,
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}