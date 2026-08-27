class TvShow {
  const TvShow({
    required this.id,
    required this.name,
    required this.summary,
    required this.image,
    required this.genres,
    required this.rating,
    required this.premiered,
  });

  final int id;
  final String name;
  final String summary;
  final String? image;
  final List<String> genres;
  final double? rating;
  final String? premiered;

  factory TvShow.fromSearch(Map<String, dynamic> json) {
    final show = json['show'] as Map<String, dynamic>;
    return TvShow.fromShow(show);
  }

  factory TvShow.fromShow(Map<String, dynamic> show) {
    final image = show['image'] as Map<String, dynamic>?;
    final rating = show['rating'] as Map<String, dynamic>?;
    return TvShow(
      id: show['id'] as int,
      name: show['name'] as String,
      summary: _stripHtml(show['summary'] as String? ?? ''),
      image: image?['medium'] as String?,
      genres: (show['genres'] as List<dynamic>? ?? []).cast<String>(),
      rating: (rating?['average'] as num?)?.toDouble(),
      premiered: show['premiered'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'summary': summary,
        'image': image,
        'genres': genres,
        'rating': rating,
        'premiered': premiered,
      };

  factory TvShow.fromJson(Map<String, dynamic> json) {
    return TvShow(
      id: json['id'] as int,
      name: json['name'] as String,
      summary: json['summary'] as String? ?? '',
      image: json['image'] as String?,
      genres: (json['genres'] as List<dynamic>? ?? []).cast<String>(),
      rating: (json['rating'] as num?)?.toDouble(),
      premiered: json['premiered'] as String?,
    );
  }

  static String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]+>'), '').replaceAll('&nbsp;', ' ').trim();
  }
}
