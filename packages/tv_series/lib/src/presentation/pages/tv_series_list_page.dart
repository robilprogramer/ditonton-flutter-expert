import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_list_views.dart';

enum TVSeriesListCategory {
  airingToday('Airing Today TV Series'),
  popular('Popular TV Series'),
  topRated('Top Rated TV Series');

  const TVSeriesListCategory(this.title);

  final String title;
}

/// Full list of one TV Series category.
class TVSeriesListPage extends StatefulWidget {
  const TVSeriesListPage({super.key, required this.category});

  final TVSeriesListCategory category;

  @override
  State<TVSeriesListPage> createState() => _TVSeriesListPageState();
}

class _TVSeriesListPageState extends State<TVSeriesListPage> {
  late final TVSeriesListBloc _bloc = switch (widget.category) {
    TVSeriesListCategory.airingToday => context.read<AiringTodayTVSeriesBloc>(),
    TVSeriesListCategory.popular => context.read<PopularTVSeriesBloc>(),
    TVSeriesListCategory.topRated => context.read<TopRatedTVSeriesBloc>(),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _bloc.add(const FetchTVSeriesList());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: TVSeriesListStateView(bloc: _bloc, onRetry: _load),
      ),
    );
  }
}
