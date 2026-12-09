import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_card.dart';

/// Renders a [TVSeriesListState] from [bloc] as a vertical list of cards.
class TVSeriesListStateView extends StatelessWidget {
  const TVSeriesListStateView({
    super.key,
    required this.bloc,
    this.emptyMessage = 'No TV Series found.',
    this.initialMessage = '',
    this.onRetry,
  });

  final StateStreamable<TVSeriesListState> bloc;
  final String emptyMessage;
  final String initialMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StateStreamable<TVSeriesListState>, TVSeriesListState>(
      bloc: bloc,
      builder: (context, state) => switch (state) {
        TVSeriesListInitial() => MessageView(message: initialMessage),
        TVSeriesListLoading() => const LoadingView(),
        TVSeriesListError(:final message) => MessageView(
          message: message,
          onRetry: onRetry,
        ),
        TVSeriesListLoaded(:final series) when series.isEmpty => MessageView(
          message: emptyMessage,
        ),
        TVSeriesListLoaded(:final series) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: series.length,
          itemBuilder: (context, index) => TVSeriesCard(series: series[index]),
        ),
      },
    );
  }
}
