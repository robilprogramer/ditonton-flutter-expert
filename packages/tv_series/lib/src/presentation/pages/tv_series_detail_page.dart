import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/presentation/bloc/tv_season/tv_season_bloc.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_detail/tv_series_detail_bloc.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_watchlist_status/tv_series_watchlist_status_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_card.dart';

class TVSeriesDetailPage extends StatefulWidget {
  const TVSeriesDetailPage({super.key, required this.id});

  final int id;

  @override
  State<TVSeriesDetailPage> createState() => _TVSeriesDetailPageState();
}

class _TVSeriesDetailPageState extends State<TVSeriesDetailPage> {
  @override
  void initState() {
    super.initState();
    _loadDetail();
    context.read<TVSeriesRecommendationsBloc>().add(
      FetchTVSeriesList(id: widget.id),
    );
    context.read<TVSeriesWatchlistStatusBloc>().add(
      LoadTVSeriesWatchlistStatus(widget.id),
    );
    context.read<TVSeasonBloc>().add(const ResetTVSeasons());
  }

  void _loadDetail() {
    context.read<TVSeriesDetailBloc>().add(FetchTVSeriesDetail(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          BlocListener<
            TVSeriesWatchlistStatusBloc,
            TVSeriesWatchlistStatusState
          >(
            listenWhen: (previous, current) => current.message != null,
            listener: _showWatchlistFeedback,
            child: BlocBuilder<TVSeriesDetailBloc, TVSeriesDetailState>(
              builder: (context, state) => switch (state) {
                TVSeriesDetailLoaded(:final series) => _TVSeriesDetailContent(
                  series,
                ),
                TVSeriesDetailError(:final message) => MessageView(
                  message: message,
                  onRetry: _loadDetail,
                ),
                _ => const LoadingView(),
              },
            ),
          ),
    );
  }

  void _showWatchlistFeedback(
    BuildContext context,
    TVSeriesWatchlistStatusState state,
  ) {
    final message = state.message!;
    if (state.isFailure) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _TVSeriesDetailContent extends StatelessWidget {
  const _TVSeriesDetailContent(this.series);

  final TVSeriesDetail series;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 250,
          title: Text(series.name),
          flexibleSpace: FlexibleSpaceBar(
            background: TVSeriesPoster(
              series.posterPath ?? series.backdropPath,
              width: double.infinity,
              height: 300,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(series.name, style: heading5),
                const SizedBox(height: 8),
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: series.voteAverage / 2,
                      itemSize: 20,
                      itemBuilder: (_, _) =>
                          const Icon(Icons.star, color: mikadoYellow),
                    ),
                    const SizedBox(width: 8),
                    Text(series.voteAverage.toStringAsFixed(1)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        series.firstAirDate ?? 'Release date unknown',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final genre in series.genres)
                      Chip(label: Text(genre.name)),
                  ],
                ),
                if (series.tagline.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '"${series.tagline}"',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
                const SizedBox(height: 12),
                _WatchlistButton(series),
                const SizedBox(height: 20),
                Text('Overview', style: heading6),
                const SizedBox(height: 6),
                Text(
                  series.overview.isEmpty
                      ? 'No synopsis available.'
                      : series.overview,
                ),
                const SizedBox(height: 20),
                Text('Seasons & Episodes', style: heading6),
                const SizedBox(height: 8),
                Text(
                  '${series.numberOfSeasons} seasons • '
                  '${series.numberOfEpisodes} episodes',
                ),
                const SizedBox(height: 8),
                if (series.seasons.isEmpty)
                  const Text('Season information is not available.')
                else
                  for (final season in series.seasons)
                    _SeasonExpansionTile(seriesId: series.id, summary: season),
                const SizedBox(height: 20),
                Text('Recommendations', style: heading6),
                const SizedBox(height: 8),
                const _Recommendations(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WatchlistButton extends StatelessWidget {
  const _WatchlistButton(this.series);

  final TVSeriesDetail series;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      TVSeriesWatchlistStatusBloc,
      TVSeriesWatchlistStatusState
    >(
      buildWhen: (previous, current) =>
          previous.isAddedToWatchlist != current.isAddedToWatchlist,
      builder: (context, state) {
        final isAdded = state.isAddedToWatchlist;
        return FilledButton.icon(
          onPressed: () => context.read<TVSeriesWatchlistStatusBloc>().add(
            isAdded
                ? RemoveTVSeriesFromWatchlist(series)
                : AddTVSeriesToWatchlist(series),
          ),
          icon: Icon(
            isAdded ? Icons.bookmark_added : Icons.bookmark_add_outlined,
          ),
          label: Text(isAdded ? 'Remove from Watchlist' : 'Add to Watchlist'),
        );
      },
    );
  }
}

class _Recommendations extends StatelessWidget {
  const _Recommendations();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TVSeriesRecommendationsBloc, TVSeriesListState>(
      builder: (context, state) => switch (state) {
        TVSeriesListInitial() || TVSeriesListLoading() => const LoadingView(),
        TVSeriesListError(:final message) => Text(message),
        TVSeriesListLoaded(:final series) when series.isEmpty => const Text(
          'No recommendations available.',
        ),
        TVSeriesListLoaded(:final series) => SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: series.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => TVSeriesPosterTile(
              series: series[index],
              width: 132,
              replaceRoute: true,
              showRating: false,
            ),
          ),
        ),
      },
    );
  }
}

class _SeasonExpansionTile extends StatelessWidget {
  const _SeasonExpansionTile({required this.seriesId, required this.summary});

  final int seriesId;

  /// Season info from the series detail; episodes are loaded on expansion.
  final TVSeason summary;

  @override
  Widget build(BuildContext context) {
    final number = summary.seasonNumber;
    return BlocBuilder<TVSeasonBloc, TVSeasonState>(
      builder: (context, state) {
        final season = state.seasons[number];
        final error = state.errors[number];
        return ExpansionTile(
          key: PageStorageKey<String>('season-$seriesId-$number'),
          title: Text(summary.name.isEmpty ? 'Season $number' : summary.name),
          subtitle: Text(
            '${season?.episodes.length ?? summary.episodeCount} episodes',
          ),
          onExpansionChanged: (expanded) {
            if (expanded) {
              context.read<TVSeasonBloc>().add(
                FetchTVSeason(seriesId: seriesId, seasonNumber: number),
              );
            }
          },
          children: [
            if (state.isLoading(number))
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else if (error != null)
              Padding(padding: const EdgeInsets.all(16), child: Text(error))
            else if (season == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Expand to load episode information.'),
              )
            else if (season.episodes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No episode details available.'),
              )
            else
              for (final episode in season.episodes) _EpisodeTile(episode),
          ],
        );
      },
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile(this.episode);

  final TVEpisode episode;

  @override
  Widget build(BuildContext context) {
    final airDate = episode.airDate;
    return ListTile(
      leading: CircleAvatar(child: Text('${episode.episodeNumber}')),
      title: Text(episode.name),
      subtitle: Text(
        [
          ?airDate,
          if (episode.overview.isNotEmpty) episode.overview,
        ].join('\n'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: episode.overview.isNotEmpty,
    );
  }
}
