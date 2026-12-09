import 'package:core/core.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:equatable/equatable.dart';

class TVSeriesDetail extends Equatable {
  const TVSeriesDetail({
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
  final List<Genre> genres;
  final List<TVSeason> seasons;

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
