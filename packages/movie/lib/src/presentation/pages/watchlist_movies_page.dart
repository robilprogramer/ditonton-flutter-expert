import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/src/presentation/bloc/movie_list/movie_list_bloc.dart';
import 'package:movie/src/presentation/widgets/movie_list_views.dart';

class WatchlistMoviesPage extends StatefulWidget {
  const WatchlistMoviesPage({super.key});

  @override
  State<WatchlistMoviesPage> createState() => _WatchlistMoviesPageState();
}

class _WatchlistMoviesPageState extends State<WatchlistMoviesPage>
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
      context.read<WatchlistMoviesBloc>().add(const FetchMovieList());

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: const MovieListStateView<WatchlistMoviesBloc>(
        emptyMessage: 'Your movie watchlist is empty.',
      ),
    );
  }
}
