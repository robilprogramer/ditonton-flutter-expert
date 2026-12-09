import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:equatable/equatable.dart';

class TVEpisodeModel extends Equatable {
  const TVEpisodeModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.airDate,
    required this.stillPath,
    required this.voteAverage,
  });

  final int id;
  final String name;
  final String overview;
  final int episodeNumber;
  final int seasonNumber;
  final String? airDate;
  final String? stillPath;
  final double voteAverage;

  factory TVEpisodeModel.fromJson(Map<String, dynamic> json) {
    return TVEpisodeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      episodeNumber: (json['episode_number'] as num?)?.toInt() ?? 0,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      airDate: json['air_date'] as String?,
      stillPath: json['still_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
    );
  }

  TVEpisode toEntity() {
    return TVEpisode(
      id: id,
      name: name,
      overview: overview,
      episodeNumber: episodeNumber,
      seasonNumber: seasonNumber,
      airDate: airDate,
      stillPath: stillPath,
      voteAverage: voteAverage,
    );
  }

  @override
  List<Object?> get props {
    return [
      id,
      name,
      overview,
      episodeNumber,
      seasonNumber,
      airDate,
      stillPath,
      voteAverage,
    ];
  }
}

class TVSeasonModel extends Equatable {
  const TVSeasonModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.seasonNumber,
    required this.airDate,
    required this.episodeCount,
    this.episodes = const [],
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final int seasonNumber;
  final String? airDate;
  final int episodeCount;
  final List<TVEpisodeModel> episodes;

  factory TVSeasonModel.fromJson(Map<String, dynamic> json) {
    final episodes = json['episodes'] as List<dynamic>? ?? const [];
    return TVSeasonModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      airDate: json['air_date'] as String?,
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? episodes.length,
      episodes: episodes
          .whereType<Map<String, dynamic>>()
          .map(TVEpisodeModel.fromJson)
          .toList(),
    );
  }

  TVSeason toEntity() {
    return TVSeason(
      id: id,
      name: name,
      overview: overview,
      posterPath: posterPath,
      seasonNumber: seasonNumber,
      airDate: airDate,
      episodeCount: episodeCount,
      episodes: episodes.map((episode) => episode.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props {
    return [
      id,
      name,
      overview,
      posterPath,
      seasonNumber,
      airDate,
      episodeCount,
      episodes,
    ];
  }
}
