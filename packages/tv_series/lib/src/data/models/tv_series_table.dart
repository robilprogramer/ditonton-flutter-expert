import 'package:tv_series/src/domain/entities/tv_series.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:equatable/equatable.dart';

class TVSeriesTable extends Equatable {
  const TVSeriesTable({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.firstAirDate,
    required this.voteAverage,
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final double voteAverage;

  factory TVSeriesTable.fromEntity(TVSeriesDetail series) {
    return TVSeriesTable(
      id: series.id,
      name: series.name,
      overview: series.overview,
      posterPath: series.posterPath,
      backdropPath: series.backdropPath,
      firstAirDate: series.firstAirDate,
      voteAverage: series.voteAverage,
    );
  }

  factory TVSeriesTable.fromMap(Map<String, dynamic> map) {
    return TVSeriesTable(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String? ?? '',
      overview: map['overview'] as String? ?? '',
      posterPath: map['posterPath'] as String?,
      backdropPath: map['backdropPath'] as String?,
      firstAirDate: map['firstAirDate'] as String?,
      voteAverage: (map['voteAverage'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'overview': overview,
      'posterPath': posterPath,
      'backdropPath': backdropPath,
      'firstAirDate': firstAirDate,
      'voteAverage': voteAverage,
    };
  }

  TVSeries toEntity() {
    return TVSeries(
      id: id,
      name: name,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      firstAirDate: firstAirDate,
      voteAverage: voteAverage,
      voteCount: 0,
      popularity: 0,
      genreIds: const [],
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
      voteAverage,
    ];
  }
}
