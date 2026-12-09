import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_list_views.dart';

class TVSeriesWatchlistPage extends StatefulWidget {
  const TVSeriesWatchlistPage({super.key});

  @override
  State<TVSeriesWatchlistPage> createState() => _TVSeriesWatchlistPageState();
}

class _TVSeriesWatchlistPageState extends State<TVSeriesWatchlistPage>
    with RouteAware {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) routeObserver.subscribe(this, route);
  }

  /// Reloads the list when returning from a detail page, where the user may
  /// have changed the watchlist.
  @override
  void didPopNext() => _load();

  void _load() =>
      context.read<WatchlistTVSeriesBloc>().add(const FetchTVSeriesList());

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TV Series Watchlist')),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: TVSeriesListStateView(
          bloc: context.read<WatchlistTVSeriesBloc>(),
          emptyMessage: 'Your TV Series watchlist is empty.',
        ),
      ),
    );
  }
}
