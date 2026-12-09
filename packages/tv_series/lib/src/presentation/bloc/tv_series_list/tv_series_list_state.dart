part of 'tv_series_list_bloc.dart';

sealed class TVSeriesListState extends Equatable {
  const TVSeriesListState();

  @override
  List<Object?> get props => [];
}

final class TVSeriesListInitial extends TVSeriesListState {
  const TVSeriesListInitial();
}

final class TVSeriesListLoading extends TVSeriesListState {
  const TVSeriesListLoading();
}

final class TVSeriesListLoaded extends TVSeriesListState {
  const TVSeriesListLoaded(this.series);

  final List<TVSeries> series;

  @override
  List<Object?> get props => [series];
}

final class TVSeriesListError extends TVSeriesListState {
  const TVSeriesListError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
