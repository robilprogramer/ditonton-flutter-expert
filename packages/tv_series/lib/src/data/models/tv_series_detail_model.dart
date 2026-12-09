import 'package:core/core.dart';
import 'package:tv_series/src/data/models/tv_season_model.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:equatable/equatable.dart';

class TVSeriesDetailModel extends Equatable {
  const TVSeriesDetailModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.firstAirDate,
    required this.lastAirDate,
    required this.voteAverage,
    required this.voteCount,
    required this.numberOfSeasons,
    required this.numberOfEpisodes,
    required this.status,
    required this.type,
    required this.originalLanguage,
    required this.originalName,
    required this.tagline,
    required this.genres,
    required this.seasons,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final String? lastAirDate;
  final double voteAverage;
  final int voteCount;
  final int numberOfSeasons;
  final int numberOfEpisodes;
  final String status;
  final String type;
  final String originalLanguage;
  final String originalName;
  final String tagline;
  final List<GenreModel> genres;
  final List<TVSeasonModel> seasons;

  factory TVSeriesDetailModel.fromJson(Map<String, dynamic> json) {
    final genres = json['genres'] as List<dynamic>? ?? const [];
    final seasons = json['seasons'] as List<dynamic>? ?? const [];

    return TVSeriesDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      lastAirDate: json['last_air_date'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt() ?? 0,
      numberOfEpisodes: (json['number_of_episodes'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      type: json['type'] as String? ?? '',
      originalLanguage: json['original_language'] as String? ?? '',
      originalName: json['original_name'] as String? ?? '',
      tagline: json['tagline'] as String? ?? '',
      genres: genres
          .whereType<Map<String, dynamic>>()
          .map(GenreModel.fromJson)
          .toList(),
      seasons: seasons
          .whereType<Map<String, dynamic>>()
          .map(TVSeasonModel.fromJson)
          .toList(),
    );
  }

  TVSeriesDetail toEntity() {
    return TVSeriesDetail(
      id: id,
      name: name,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      firstAirDate: firstAirDate,
      lastAirDate: lastAirDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      numberOfSeasons: numberOfSeasons,
      numberOfEpisodes: numberOfEpisodes,
      status: status,
      type: type,
      originalLanguage: originalLanguage,
      originalName: originalName,
      tagline: tagline,
      genres: genres.map((genre) => genre.toEntity()).toList(),
      seasons: seasons.map((season) => season.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props {
    return [
      id,
      name,
      overview,
      posterPath,
      backdropPath,
      firstAirDate,
      lastAirDate,
      voteAverage,
      voteCount,
      numberOfSeasons,
      numberOfEpisodes,
      status,
      type,
      originalLanguage,
      originalName,
      tagline,
      genres,
      seasons,
    ];
  }
}
