part of 'tv_series_watchlist_status_bloc.dart';

sealed class TVSeriesWatchlistStatusEvent extends Equatable {
  const TVSeriesWatchlistStatusEvent();
}

final class LoadTVSeriesWatchlistStatus extends TVSeriesWatchlistStatusEvent {
  const LoadTVSeriesWatchlistStatus(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class AddTVSeriesToWatchlist extends TVSeriesWatchlistStatusEvent {
  const AddTVSeriesToWatchlist(this.series);

  final TVSeriesDetail series;

  @override
  List<Object?> get props => [series];
}

final class RemoveTVSeriesFromWatchlist extends TVSeriesWatchlistStatusEvent {
  const RemoveTVSeriesFromWatchlist(this.series);

  final TVSeriesDetail series;

  @override
  List<Object?> get props => [series];
}
