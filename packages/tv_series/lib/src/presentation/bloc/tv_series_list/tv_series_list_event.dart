part of 'tv_series_list_bloc.dart';

sealed class TVSeriesListEvent extends Equatable {
  const TVSeriesListEvent();
}

/// Requests a (re)load of a TV Series list. [id] is only used by lists that
/// belong to a single series, such as recommendations.
final class FetchTVSeriesList extends TVSeriesListEvent {
  const FetchTVSeriesList({this.id});

  final int? id;

  @override
  List<Object?> get props => [id];
}

sealed class SearchTVSeriesEvent extends Equatable {
  const SearchTVSeriesEvent();
}

final class SearchTVSeriesQueryChanged extends SearchTVSeriesEvent {
  const SearchTVSeriesQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
