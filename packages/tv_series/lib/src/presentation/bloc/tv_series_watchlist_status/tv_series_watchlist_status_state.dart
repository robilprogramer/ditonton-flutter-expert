part of 'tv_series_watchlist_status_bloc.dart';

class TVSeriesWatchlistStatusState extends Equatable {
  const TVSeriesWatchlistStatusState({
    this.isAddedToWatchlist = false,
    this.message,
    this.isFailure = false,
  });

  final bool isAddedToWatchlist;

  /// One-off feedback for the last add/remove action, or `null` when there is
  /// nothing new to show.
  final String? message;
  final bool isFailure;

  @override
  List<Object?> get props => [isAddedToWatchlist, message, isFailure];
}
