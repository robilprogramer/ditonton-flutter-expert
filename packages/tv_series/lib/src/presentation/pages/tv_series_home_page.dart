import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_card.dart';

class TVSeriesHomePage extends StatefulWidget {
  const TVSeriesHomePage({super.key});

  @override
  State<TVSeriesHomePage> createState() => _TVSeriesHomePageState();
}

class _TVSeriesHomePageState extends State<TVSeriesHomePage> {
  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    context.read<AiringTodayTVSeriesBloc>().add(const FetchTVSeriesList());
    context.read<PopularTVSeriesBloc>().add(const FetchTVSeriesList());
    context.read<TopRatedTVSeriesBloc>().add(const FetchTVSeriesList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TV Series'),
        actions: [
          IconButton(
            tooltip: 'Search TV Series',
            icon: const Icon(Icons.search),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.searchTVSeries),
          ),
          IconButton(
            tooltip: 'TV Series Watchlist',
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.watchlistTVSeries),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadAll(),
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            _Section(
              title: 'Airing Today',
              bloc: context.read<AiringTodayTVSeriesBloc>(),
              route: AppRoutes.airingTodayTVSeries,
            ),
            _Section(
              title: 'Popular',
              bloc: context.read<PopularTVSeriesBloc>(),
              route: AppRoutes.popularTVSeries,
            ),
            _Section(
              title: 'Top Rated',
              bloc: context.read<TopRatedTVSeriesBloc>(),
              route: AppRoutes.topRatedTVSeries,
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.bloc,
    required this.route,
  });

  final String title;
  final TVSeriesListBloc bloc;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: Text(title, style: heading6)),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, route),
                  child: const Text('See all'),
                ),
              ],
            ),
          ),
          BlocBuilder<TVSeriesListBloc, TVSeriesListState>(
            bloc: bloc,
            builder: (context, state) => switch (state) {
              TVSeriesListInitial() || TVSeriesListLoading() => const SizedBox(
                height: 150,
                child: LoadingView(),
              ),
              TVSeriesListError(:final message) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text(message),
              ),
              TVSeriesListLoaded(:final series) when series.isEmpty => SizedBox(
                height: 90,
                child: Center(
                  child: Text(
                    'No $title TV Series available.',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
              TVSeriesListLoaded(:final series) => SizedBox(
                height: 250,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: series.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) =>
                      TVSeriesPosterTile(series: series[index]),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
