import 'package:equatable/equatable.dart';

class TVSeries extends Equatable {
  const TVSeries({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.firstAirDate,
    required this.voteAverage,
    required this.voteCount,
    required this.popularity,
    required this.genreIds,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final List<int> genreIds;

  @override
  List<Object?> get props {
    return [
      id,
      name,
      overview,
      posterPath,
      backdropPath,
      firstAirDate,
      voteAverage,
      voteCount,
      popularity,
      genreIds,
    ];
  }
}
