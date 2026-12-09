import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_watchlist_status.dart';
import 'package:tv_series/src/domain/usecases/remove_tv_series_watchlist.dart';
import 'package:tv_series/src/domain/usecases/save_tv_series_watchlist.dart';

part 'tv_series_watchlist_status_event.dart';
part 'tv_series_watchlist_status_state.dart';

/// Tracks whether the TV Series on the detail page is in the watchlist and
/// handles adding/removing it.
class TVSeriesWatchlistStatusBloc
    extends Bloc<TVSeriesWatchlistStatusEvent, TVSeriesWatchlistStatusState> {
  TVSeriesWatchlistStatusBloc({
    required GetTVSeriesWatchlistStatus getWatchlistStatus,
    required SaveTVSeriesWatchlist saveWatchlist,
    required RemoveTVSeriesWatchlist removeWatchlist,
    AnalyticsService analytics = const NoopAnalyticsService(),
  }) : _getWatchlistStatus = getWatchlistStatus,
       _saveWatchlist = saveWatchlist,
       _removeWatchlist = removeWatchlist,
       _analytics = analytics,
       super(const TVSeriesWatchlistStatusState()) {
    on<LoadTVSeriesWatchlistStatus>((event, emit) async {
      final isAdded = await _getWatchlistStatus.execute(event.id);
      emit(TVSeriesWatchlistStatusState(isAddedToWatchlist: isAdded));
    });
    on<AddTVSeriesToWatchlist>(
      (event, emit) => _update(
        emit,
        series: event.series,
        action: _saveWatchlist.execute,
        analyticsEvent: 'add_to_watchlist',
      ),
    );
    on<RemoveTVSeriesFromWatchlist>(
      (event, emit) => _update(
        emit,
        series: event.series,
        action: _removeWatchlist.execute,
        analyticsEvent: 'remove_from_watchlist',
      ),
    );
  }

  final GetTVSeriesWatchlistStatus _getWatchlistStatus;
  final SaveTVSeriesWatchlist _saveWatchlist;
  final RemoveTVSeriesWatchlist _removeWatchlist;
  final AnalyticsService _analytics;

  Future<void> _update(
    Emitter<TVSeriesWatchlistStatusState> emit, {
    required TVSeriesDetail series,
    required Future<Either<Failure, String>> Function(TVSeriesDetail) action,
    required String analyticsEvent,
  }) async {
    // Clear the previous feedback so that the same message can be shown again.
    if (state.message != null) {
      emit(
        TVSeriesWatchlistStatusState(
          isAddedToWatchlist: state.isAddedToWatchlist,
        ),
      );
    }
    final result = await action(series);
    final isAdded = await _getWatchlistStatus.execute(series.id);
    emit(
      result.fold(
        (failure) => TVSeriesWatchlistStatusState(
          isAddedToWatchlist: isAdded,
          message: failure.message,
          isFailure: true,
        ),
        (message) => TVSeriesWatchlistStatusState(
          isAddedToWatchlist: isAdded,
          message: message,
        ),
      ),
    );
    if (result.isRight()) {
      await _analytics.logEvent(
        analyticsEvent,
        parameters: {'content_type': 'tv_series', 'item_id': series.id},
      );
    }
  }
}
