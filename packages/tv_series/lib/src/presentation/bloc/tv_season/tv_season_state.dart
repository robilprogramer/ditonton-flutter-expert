part of 'tv_season_bloc.dart';

class TVSeasonState extends Equatable {
  const TVSeasonState({
    this.seasons = const {},
    this.loadingSeasons = const {},
    this.errors = const {},
  });

  /// Loaded seasons keyed by season number.
  final Map<int, TVSeason> seasons;
  final Set<int> loadingSeasons;

  /// Error messages keyed by season number.
  final Map<int, String> errors;

  bool isLoading(int seasonNumber) => loadingSeasons.contains(seasonNumber);

  TVSeasonState copyWith({
    Map<int, TVSeason>? seasons,
    Set<int>? loadingSeasons,
    Map<int, String>? errors,
  }) {
    return TVSeasonState(
      seasons: seasons ?? this.seasons,
      loadingSeasons: loadingSeasons ?? this.loadingSeasons,
      errors: errors ?? this.errors,
    );
  }

  @override
  List<Object?> get props => [seasons, loadingSeasons, errors];
}
