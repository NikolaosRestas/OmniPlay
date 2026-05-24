class MediaItem {
  final String title;
  final String imageUrl;
  final List<String> genres;
  final int year;
  final String description;
  final double? rating;
  final int? metacritic;

  const MediaItem({
    required this.title,
    required this.imageUrl,
    required this.genres,
    required this.year,
    this.description = '',
    this.rating ,
    this.metacritic,
  });
}