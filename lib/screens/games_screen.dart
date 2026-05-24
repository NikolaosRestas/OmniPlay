import 'package:flutter/material.dart';
import '../models/favorites_manager.dart';
import '../models/media_item.dart';
import '../service/games_for_home_screen_service.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  List<MediaItem> games = [];
  bool isLoading = true;
  String? selectedFilter;
  final List<String> filters = ['Action', 'Adventure', 'RPG', '2024'];

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    try {
      final result = await fetchGames();
      setState(() {
        games = result;
        isLoading = false;
      });
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  List<MediaItem> filterItems([String? filter]) {
    if (filter == null) return games;
    if (filter == '2024') return games.where((g) => g.year == 2024).toList();
    return games.where((g) => g.genres.contains(filter)).toList();
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.map((tag) {
          final active = selectedFilter == tag;
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = active ? null : tag),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? Colors.blueAccent : Colors.white12,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white70,
                  fontWeight: active ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCarousel(String title, List<MediaItem> items) {
    if (items.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _GameCard(item: items[index]);
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredGames = filterItems(selectedFilter);

    // Keep track of games already shown to avoid duplicates
    final shownGames = <MediaItem>{};

    List<MediaItem> takeUnique(List<MediaItem> list, int count) {
      final result = <MediaItem>[];
      for (var game in list) {
        if (!shownGames.contains(game)) {
          result.add(game);
          shownGames.add(game);
          if (result.length >= count) break;
        }
      }
      return result;
    }

    final topGames = takeUnique(filteredGames, 5);
    final newReleases = takeUnique(
        filteredGames.where((g) => g.year == 2024).toList(), 5);
    final actionGames = takeUnique(filterItems('Action'), 5);
    final adventureGames = takeUnique(filterItems('Adventure'), 5);
    final rpgGames = takeUnique(filterItems('RPG'), 5);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'PlayStation Games',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent))
            : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (filteredGames.isNotEmpty)
                HeroBanner(featured: filteredGames.first),
              const SizedBox(height: 16),
              _buildFilterRow(),
              const SizedBox(height: 16),
              if (topGames.isNotEmpty)
                _buildCarousel('Top PS Games', topGames),
              if (newReleases.isNotEmpty)
                _buildCarousel('New Releases', newReleases),
              if (actionGames.isNotEmpty)
                _buildCarousel('Action', actionGames),
              if (adventureGames.isNotEmpty)
                _buildCarousel('Adventure', adventureGames),
              if (rpgGames.isNotEmpty)
                _buildCarousel('RPG', rpgGames),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatefulWidget {
  final MediaItem item;
  const _GameCard({required this.item, super.key});

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Game title
              Text(
                widget.item.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Year + genres row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'Year: ${widget.item.year}',
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    ...widget.item.genres.map((g) => Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE50914),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        g,
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    )),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              const Divider(color: Colors.white12),
              const SizedBox(height: 12),

              // Info section (fallback for description)
              Text(
                'Info:\n'
                    '• Year: ${widget.item.year}\n'
                    '• Genres: ${widget.item.genres.join(', ')}\n'
                    '• Rating: ${widget.item.rating?.toStringAsFixed(1) ?? 'N/A'}\n'
                    '• Metacritic: ${widget.item.metacritic ?? 'N/A'}',
                style: const TextStyle(color: Colors.white70, height: 1.5),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE50914),
                  ),
                  child: const Text("Close", style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFav = favoritesManager.isFavorite(widget.item);

    return GestureDetector(
      onTap: () => _showInfoDialog(context),
      child: Stack(
        children: [
          Container(
            width: 140,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.network(
                      widget.item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: Colors.grey[850]),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Text(
                    widget.item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  favoritesManager.toggleFavorite(widget.item);
                });
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black54,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeroBanner extends StatelessWidget {
  final MediaItem featured;
  const HeroBanner({required this.featured, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
              child: Image.network(featured.imageUrl, fit: BoxFit.cover)),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xFF0B0D1E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Text(
              featured.title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}