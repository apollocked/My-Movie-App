class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final String releaseDate;
  final double voteAverage;
  final String originalLanguage;
  final bool isShow;
  /// Search results only: this entry is a person, not a title.
  final bool isPerson;
  /// TMDB lists only; not stored with saved titles.
  final List<int> genreIds;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    this.originalLanguage = '',
    this.isShow = false,
    this.isPerson = false,
    this.genreIds = const [],
  });

  String get fullPosterUrl => 'https://image.tmdb.org/t/p/w500$posterPath';
  String get fullBackdropUrl => 'https://image.tmdb.org/t/p/w780$backdropPath';

  String get route => '/${isShow ? 'show' : 'movie'}/$id';

  /// Titles of a TMDB list response. Mixed lists name each entry's type;
  /// single-type lists are told apart by their endpoint.
  static List<Movie> listFromTmdb(Map<String, dynamic> data, String endpoint) {
    final isTvEndpoint =
        endpoint.startsWith('/tv/') || endpoint.startsWith('/discover/tv');
    return [
      for (final json in (data['results'] as List?) ?? const [])
        if (json['media_type'] != 'person')
          Movie(
            id: (json['id'] as num?)?.toInt() ?? 0,
            title: (json['title'] ?? json['name']) as String? ?? '',
            overview: json['overview'] as String? ?? '',
            posterPath: json['poster_path'] as String? ?? '',
            backdropPath: json['backdrop_path'] as String? ?? '',
            releaseDate:
                (json['release_date'] ?? json['first_air_date']) as String? ??
                    '',
            voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
            originalLanguage: json['original_language'] as String? ?? '',
            isShow: json['media_type'] == null
                ? isTvEndpoint
                : json['media_type'] == 'tv',
            genreIds: ((json['genre_ids'] as List?) ?? const []).cast<int>(),
          ),
    ];
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      releaseDate: json['release_date'] ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      originalLanguage: json['original_language'] as String? ?? '',
      isShow: json['isShow'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'original_language': originalLanguage,
      'isShow': isShow,
    };
  }
}
