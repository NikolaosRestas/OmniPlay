// import 'package:flutter/material.dart';
// import '../models/media_item.dart';
// import '../models/favorites_manager.dart';
// import 'home_screen.dart'; // your fetchBooks() function
//
// class BooksScreen extends StatefulWidget {
//   const BooksScreen({super.key});
//
//   @override
//   State<BooksScreen> createState() => _BooksScreenState();
// }
//
// class _BooksScreenState extends State<BooksScreen> {
//   final List<String> categories = ['Bestsellers', 'Fiction', 'Thriller', 'Biography', 'Fantasy'];
//   final Map<String, List<MediaItem>> booksByCategory = {};
//   final Map<String, bool> isLoadingCategory = {};
//
//   @override
//   void initState() {
//     super.initState();
//     for (final cat in categories) {
//       isLoadingCategory[cat] = true;
//       _loadBooks(cat);
//     }
//   }
//
//   Future<void> _loadBooks(String category) async {
//     try {
//       final result = await fetchBooks(subject: category.toLowerCase());
//       setState(() {
//         booksByCategory[category] = result;
//         isLoadingCategory[category] = false;
//       });
//     } catch (_) {
//       setState(() {
//         booksByCategory[category] = [];
//         isLoadingCategory[category] = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final firstCategoryBooks = booksByCategory[categories.first] ?? [];
//     final featuredBook = firstCategoryBooks.isNotEmpty ? firstCategoryBooks.first : null;
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         title: const Text('Books', style: TextStyle(color: Color(0xFF333333))),
//         iconTheme: const IconThemeData(color: Color(0xFF333333)),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               if (featuredBook != null)
//                 _WallpaperBanner(featured: featuredBook),
//               const SizedBox(height: 16),
//               ...categories.map((cat) {
//                 final books = booksByCategory[cat] ?? [];
//                 final isLoading = isLoadingCategory[cat] ?? true;
//
//                 return Padding(
//                   padding: const EdgeInsets.only(bottom: 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         child: Text(
//                           cat,
//                           style: const TextStyle(
//                             color: Color(0xFF333333),
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       SizedBox(
//                         height: 220,
//                         child: isLoading
//                             ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
//                             : ListView.builder(
//                           scrollDirection: Axis.horizontal,
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           itemCount: books.length,
//                           itemBuilder: (context, index) => _BookCard(item: books[index]),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _WallpaperBanner extends StatelessWidget {
//   final MediaItem featured;
//
//   const _WallpaperBanner({required this.featured, super.key});
//
//   void _showInfoDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) => Dialog(
//         backgroundColor: Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(featured.title,
//                   style: const TextStyle(color: Color(0xFF333333), fontSize: 20, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Text('Year: ${featured.year}', style: const TextStyle(color: Color(0xFF666666), fontSize: 13)),
//                   const SizedBox(width: 8),
//                   ...featured.genres.map((g) => Container(
//                     margin: const EdgeInsets.only(right: 6),
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                     decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(4)),
//                     child: Text(g, style: const TextStyle(color: Color(0xFF333333), fontSize: 11)),
//                   )),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               const Divider(color: Color(0xFFCCCCCC)),
//               const SizedBox(height: 12),
//               Text(featured.description.isNotEmpty ? featured.description : 'No description available.',
//                   style: const TextStyle(color: Color(0xFF666666), fontSize: 14, height: 1.5)),
//               const SizedBox(height: 20),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () => Navigator.pop(context),
//                   style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
//                   child: const Text('Close', style: TextStyle(color: Colors.white)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => _showInfoDialog(context),
//       child: SizedBox(
//         height: 320,
//         width: double.infinity,
//         child: Stack(
//           children: [
//             Positioned.fill(child: Image.network(featured.imageUrl, fit: BoxFit.cover)),
//             Positioned.fill(
//               child: Container(
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Colors.transparent, Color(0xFFF5F5F5)],
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 20,
//               left: 16,
//               right: 16,
//               child: Text(featured.title,
//                   style: const TextStyle(color: Color(0xFF333333), fontSize: 28, fontWeight: FontWeight.bold)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _BookCard extends StatelessWidget {
//   final MediaItem item;
//
//   const _BookCard({required this.item, super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final isFav = favoritesManager.isFavorite(item);
//
//     return GestureDetector(
//       onTap: () {
//         showDialog(
//           context: context,
//           builder: (_) => Dialog(
//             backgroundColor: Colors.white,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(item.title,
//                       style: const TextStyle(color: Color(0xFF333333), fontSize: 20, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 8),
//                   Text('Year: ${item.year}\nGenres: ${item.genres.join(', ')}',
//                       style: const TextStyle(color: Color(0xFF666666))),
//                   const SizedBox(height: 12),
//                   Text(item.description.isNotEmpty ? item.description : 'No description available.',
//                       style: const TextStyle(color: Color(0xFF666666))),
//                   const SizedBox(height: 20),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(context),
//                       style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
//                       child: const Text('Close', style: TextStyle(color: Colors.white)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//       child: Container(
//         width: 140,
//         margin: const EdgeInsets.only(right: 12),
//         decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [
//           BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
//         ]),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: ClipRRect(
//                 borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                 child: Image.network(
//                   item.imageUrl,
//                   fit: BoxFit.cover,
//                   errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]),
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(6.0),
//               child: Text(item.title,
//                   maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF333333), fontSize: 12)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../models/favorites_manager.dart';
import '../service/books_for_home_screen_service.dart';
import 'home_screen.dart'; // For fetchBooks()

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final List<String> categories = [
    'Bestsellers',
    'Fiction',
    'Thriller',
    'Biography',
    'Fantasy',
    'Romance',
    'Mystery',
    'Science',
    'History',
    'Comics',
  ];

  final Map<String, List<MediaItem>> booksByCategory = {};
  final Map<String, bool> isLoadingCategory = {};

  @override
  void initState() {
    super.initState();
    for (final cat in categories) {
      isLoadingCategory[cat] = true;
      _loadBooks(cat);
    }
  }

  Future<void> _loadBooks(String category) async {
    try {
      final result = await fetchBooks(subject: category.toLowerCase());
      setState(() {
        booksByCategory[category] = result;
        isLoadingCategory[category] = false;
      });
    } catch (_) {
      setState(() {
        booksByCategory[category] = [];
        isLoadingCategory[category] = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstCategoryBooks = booksByCategory[categories.first] ?? [];
    final featuredBook = firstCategoryBooks.isNotEmpty ? firstCategoryBooks.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Books', style: TextStyle(color: Color(0xFF333333))),
        iconTheme: const IconThemeData(color: Color(0xFF333333)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (featuredBook != null)
                _WallpaperBanner(featured: featuredBook),
              const SizedBox(height: 16),

              // ── Multiple Book Rows ─────────────────────────────
              ...categories.map((cat) {
                final books = booksByCategory[cat] ?? [];
                final isLoading = isLoadingCategory[cat] ?? true;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          cat,
                          style: const TextStyle(
                            color: Color(0xFF333333),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 220,
                        child: isLoading
                            ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF),
                          ),
                        )
                            : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: books.length,
                          itemBuilder: (context, index) => _BookCard(item: books[index]),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _WallpaperBanner extends StatelessWidget {
  final MediaItem featured;

  const _WallpaperBanner({required this.featured, super.key});

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(featured.title,
                  style: const TextStyle(color: Color(0xFF333333), fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Year: ${featured.year}', style: const TextStyle(color: Color(0xFF666666), fontSize: 13)),
                  const SizedBox(width: 8),
                  ...featured.genres.map((g) => Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFE0E0E0), borderRadius: BorderRadius.circular(4)),
                    child: Text(g, style: const TextStyle(color: Color(0xFF333333), fontSize: 11)),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFCCCCCC)),
              const SizedBox(height: 12),
              Text(featured.description.isNotEmpty ? featured.description : 'No description available.',
                  style: const TextStyle(color: Color(0xFF666666), fontSize: 14, height: 1.5)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                  child: const Text('Close', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showInfoDialog(context),
      child: SizedBox(
        height: 320,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(child: Image.network(featured.imageUrl, fit: BoxFit.cover)),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Color(0xFFF5F5F5)],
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
              child: Text(featured.title,
                  style: const TextStyle(color: Color(0xFF333333), fontSize: 28, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCard extends StatefulWidget {
  final MediaItem item;

  const _BookCard({required this.item, super.key});

  @override
  State<_BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<_BookCard> {
  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.item.title,
                  style: const TextStyle(color: Color(0xFF333333), fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Year: ${widget.item.year}\nGenres: ${widget.item.genres.join(', ')}',
                  style: const TextStyle(color: Color(0xFF666666))),
              const SizedBox(height: 12),
              Text(widget.item.description.isNotEmpty ? widget.item.description : 'No description available.',
                  style: const TextStyle(color: Color(0xFF666666))),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                  child: const Text('Close', style: TextStyle(color: Colors.white)),
                ),
              ),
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
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
            ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.network(
                      widget.item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Text(widget.item.title,
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF333333), fontSize: 12)),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => setState(() => favoritesManager.toggleFavorite(widget.item)),
              child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : Colors.grey[700], size: 28),
            ),
          ),
        ],
      ),
    );
  }
}