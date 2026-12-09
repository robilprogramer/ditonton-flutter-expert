import 'package:equatable/equatable.dart';

class TVSeason extends Equatable {
  const TVSeason({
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
  final List<TVEpisode> episodes;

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

class TVEpisode extends Equatable {
  const TVEpisode({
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
