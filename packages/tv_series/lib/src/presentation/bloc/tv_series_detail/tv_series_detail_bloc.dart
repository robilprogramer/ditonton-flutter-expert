import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_detail.dart';

part 'tv_series_detail_event.dart';
part 'tv_series_detail_state.dart';

class TVSeriesDetailBloc
    extends Bloc<TVSeriesDetailEvent, TVSeriesDetailState> {
  TVSeriesDetailBloc(this._getTVSeriesDetail)
    : super(const TVSeriesDetailInitial()) {
    on<FetchTVSeriesDetail>((event, emit) async {
      emit(const TVSeriesDetailLoading());
      final result = await _getTVSeriesDetail.execute(event.id);
      emit(
        result.fold(
          (failure) => TVSeriesDetailError(failure.message),
          TVSeriesDetailLoaded.new,
        ),
      );
    });
  }

  final GetTVSeriesDetail _getTVSeriesDetail;
}
