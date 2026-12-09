import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tv_series/src/domain/entities/tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_airing_today_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_popular_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_top_rated_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_recommendations.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_watchlist.dart';
import 'package:tv_series/src/domain/usecases/search_tv_series.dart';

part 'tv_series_list_event.dart';
part 'tv_series_list_state.dart';

/// Base bloc for every screen section that shows a list of TV Series.
///
/// Subclasses only decide where the list comes from by implementing [load].
abstract class TVSeriesListBloc
    extends Bloc<TVSeriesListEvent, TVSeriesListState> {
  TVSeriesListBloc() : super(const TVSeriesListInitial()) {
    on<FetchTVSeriesList>((event, emit) async {
      emit(const TVSeriesListLoading());
      final result = await load(event);
      emit(
        result.fold(
          (failure) => TVSeriesListError(failure.message),
          TVSeriesListLoaded.new,
        ),
      );
    });
  }

  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event);
}

class AiringTodayTVSeriesBloc extends TVSeriesListBloc {
  AiringTodayTVSeriesBloc(this._getAiringTodayTVSeries);

  final GetAiringTodayTVSeries _getAiringTodayTVSeries;

  @override
  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event) {
    return _getAiringTodayTVSeries.execute();
  }
}

class PopularTVSeriesBloc extends TVSeriesListBloc {
  PopularTVSeriesBloc(this._getPopularTVSeries);

  final GetPopularTVSeries _getPopularTVSeries;

  @override
  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event) {
    return _getPopularTVSeries.execute();
  }
}

class TopRatedTVSeriesBloc extends TVSeriesListBloc {
  TopRatedTVSeriesBloc(this._getTopRatedTVSeries);

  final GetTopRatedTVSeries _getTopRatedTVSeries;

  @override
  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event) {
    return _getTopRatedTVSeries.execute();
  }
}

class WatchlistTVSeriesBloc extends TVSeriesListBloc {
  WatchlistTVSeriesBloc(this._getTVSeriesWatchlist);

  final GetTVSeriesWatchlist _getTVSeriesWatchlist;

  @override
  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event) {
    return _getTVSeriesWatchlist.execute();
  }
}

/// Loads the recommendations of the TV Series identified by
/// [FetchTVSeriesList.id].
class TVSeriesRecommendationsBloc extends TVSeriesListBloc {
  TVSeriesRecommendationsBloc(this._getTVSeriesRecommendations);

  final GetTVSeriesRecommendations _getTVSeriesRecommendations;

  @override
  Future<Either<Failure, List<TVSeries>>> load(FetchTVSeriesList event) {
    return _getTVSeriesRecommendations.execute(event.id!);
  }
}

/// Searches TV Series while the user types, debouncing the input and
/// dropping stale requests.
class SearchTVSeriesBloc extends Bloc<SearchTVSeriesEvent, TVSeriesListState> {
  SearchTVSeriesBloc(this._searchTVSeries)
    : super(const TVSeriesListInitial()) {
    on<SearchTVSeriesQueryChanged>(_onQueryChanged, transformer: _debounce());
  }

  static const debounceDuration = Duration(milliseconds: 500);

  final SearchTVSeries _searchTVSeries;

  Future<void> _onQueryChanged(
    SearchTVSeriesQueryChanged event,
    Emitter<TVSeriesListState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const TVSeriesListInitial());
      return;
    }

    emit(const TVSeriesListLoading());
    final result = await _searchTVSeries.execute(query);
    emit(
      result.fold(
        (failure) => TVSeriesListError(failure.message),
        TVSeriesListLoaded.new,
      ),
    );
  }

  EventTransformer<T> _debounce<T>() {
    return (events, mapper) =>
        events.debounceTime(debounceDuration).switchMap(mapper);
  }
}
