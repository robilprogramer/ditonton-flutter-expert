import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/src/domain/entities/movie_detail.dart';
import 'package:movie/src/domain/usecases/get_watchlist_status.dart';
import 'package:movie/src/domain/usecases/remove_watchlist.dart';
import 'package:movie/src/domain/usecases/save_watchlist.dart';

part 'movie_watchlist_status_event.dart';
part 'movie_watchlist_status_state.dart';

/// Tracks whether the movie on the detail page is in the watchlist and
/// handles adding/removing it.
class MovieWatchlistStatusBloc
    extends Bloc<MovieWatchlistStatusEvent, MovieWatchlistStatusState> {
  MovieWatchlistStatusBloc({
    required GetWatchListStatus getWatchListStatus,
    required SaveWatchlist saveWatchlist,
    required RemoveWatchlist removeWatchlist,
    AnalyticsService analytics = const NoopAnalyticsService(),
  }) : _getWatchListStatus = getWatchListStatus,
       _saveWatchlist = saveWatchlist,
       _removeWatchlist = removeWatchlist,
       _analytics = analytics,
       super(const MovieWatchlistStatusState()) {
    on<LoadMovieWatchlistStatus>((event, emit) async {
      final isAdded = await _getWatchListStatus.execute(event.id);
      emit(MovieWatchlistStatusState(isAddedToWatchlist: isAdded));
    });
    on<AddMovieToWatchlist>(
      (event, emit) => _update(
        emit,
        movie: event.movie,
        action: _saveWatchlist.execute,
        analyticsEvent: 'add_to_watchlist',
      ),
    );
    on<RemoveMovieFromWatchlist>(
      (event, emit) => _update(
        emit,
        movie: event.movie,
        action: _removeWatchlist.execute,
        analyticsEvent: 'remove_from_watchlist',
      ),
    );
  }

  final GetWatchListStatus _getWatchListStatus;
  final SaveWatchlist _saveWatchlist;
  final RemoveWatchlist _removeWatchlist;
  final AnalyticsService _analytics;

  Future<void> _update(
    Emitter<MovieWatchlistStatusState> emit, {
    required MovieDetail movie,
    required Future<Either<Failure, String>> Function(MovieDetail) action,
    required String analyticsEvent,
  }) async {
    // Clear the previous feedback so that the same message can be shown again.
    if (state.message != null) {
      emit(
        MovieWatchlistStatusState(isAddedToWatchlist: state.isAddedToWatchlist),
      );
    }
    final result = await action(movie);
    final isAdded = await _getWatchListStatus.execute(movie.id);
    emit(
      result.fold(
        (failure) => MovieWatchlistStatusState(
          isAddedToWatchlist: isAdded,
          message: failure.message,
          isFailure: true,
        ),
        (message) => MovieWatchlistStatusState(
          isAddedToWatchlist: isAdded,
          message: message,
        ),
      ),
    );
    if (result.isRight()) {
      await _analytics.logEvent(
        analyticsEvent,
        parameters: {'content_type': 'movie', 'item_id': movie.id},
      );
    }
  }
}
