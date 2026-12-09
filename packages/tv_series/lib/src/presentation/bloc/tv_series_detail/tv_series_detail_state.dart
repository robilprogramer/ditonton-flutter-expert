part of 'tv_series_detail_bloc.dart';

sealed class TVSeriesDetailState extends Equatable {
  const TVSeriesDetailState();

  @override
  List<Object?> get props => [];
}

final class TVSeriesDetailInitial extends TVSeriesDetailState {
  const TVSeriesDetailInitial();
}

final class TVSeriesDetailLoading extends TVSeriesDetailState {
  const TVSeriesDetailLoading();
}

final class TVSeriesDetailLoaded extends TVSeriesDetailState {
  const TVSeriesDetailLoaded(this.series);

  final TVSeriesDetail series;

  @override
  List<Object?> get props => [series];
}

final class TVSeriesDetailError extends TVSeriesDetailState {
  const TVSeriesDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
