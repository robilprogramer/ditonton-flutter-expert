import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/usecases/get_tv_season_details.dart';

part 'tv_season_event.dart';
part 'tv_season_state.dart';

/// Lazily loads the episodes of each season when it is expanded on the
/// detail page. Loaded seasons are cached until a different series is opened.
class TVSeasonBloc extends Bloc<TVSeasonEvent, TVSeasonState> {
  TVSeasonBloc(this._getTVSeasonDetails) : super(const TVSeasonState()) {
    on<ResetTVSeasons>((event, emit) => emit(const TVSeasonState()));
    on<FetchTVSeason>((event, emit) async {
      final number = event.seasonNumber;
      if (state.seasons.containsKey(number) || state.isLoading(number)) {
        return;
      }

      emit(
        state.copyWith(
          loadingSeasons: {...state.loadingSeasons, number},
          errors: Map.of(state.errors)..remove(number),
        ),
      );

      final result = await _getTVSeasonDetails.execute(event.seriesId, number);
      final loading = {...state.loadingSeasons}..remove(number);
      emit(
        result.fold(
          (failure) => state.copyWith(
            loadingSeasons: loading,
            errors: {...state.errors, number: failure.message},
          ),
          (season) => state.copyWith(
            loadingSeasons: loading,
            seasons: {...state.seasons, number: season},
          ),
        ),
      );
    });
  }

  final GetTVSeasonDetails _getTVSeasonDetails;
}
