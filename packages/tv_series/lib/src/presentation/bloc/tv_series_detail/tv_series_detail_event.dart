part of 'tv_series_detail_bloc.dart';

sealed class TVSeriesDetailEvent extends Equatable {
  const TVSeriesDetailEvent();
}

final class FetchTVSeriesDetail extends TVSeriesDetailEvent {
  const FetchTVSeriesDetail(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
