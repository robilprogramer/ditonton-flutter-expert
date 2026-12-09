part of 'tv_season_bloc.dart';

sealed class TVSeasonEvent extends Equatable {
  const TVSeasonEvent();
}

/// Clears cached seasons, e.g. when another series is opened.
final class ResetTVSeasons extends TVSeasonEvent {
  const ResetTVSeasons();

  @override
  List<Object?> get props => [];
}

final class FetchTVSeason extends TVSeasonEvent {
  const FetchTVSeason({required this.seriesId, required this.seasonNumber});

  final int seriesId;
  final int seasonNumber;

  @override
  List<Object?> get props => [seriesId, seasonNumber];
}
