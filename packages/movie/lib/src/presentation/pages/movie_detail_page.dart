import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:movie/src/domain/entities/movie_detail.dart';
import 'package:movie/src/presentation/bloc/movie_detail/movie_detail_bloc.dart';
import 'package:movie/src/presentation/bloc/movie_list/movie_list_bloc.dart';
import 'package:movie/src/presentation/bloc/movie_watchlist_status/movie_watchlist_status_bloc.dart';
import 'package:movie/src/presentation/widgets/movie_card.dart';
import 'package:movie/src/presentation/widgets/movie_list_views.dart';

class MovieDetailPage extends StatefulWidget {
  const MovieDetailPage({super.key, required this.id});

  final int id;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<MovieDetailBloc>().add(FetchMovieDetail(widget.id));
    context.read<MovieRecommendationsBloc>().add(FetchMovieList(id: widget.id));
    context.read<MovieWatchlistStatusBloc>().add(
      LoadMovieWatchlistStatus(widget.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
        listenWhen: (previous, current) => current.message != null,
        listener: _showWatchlistFeedback,
        child: BlocBuilder<MovieDetailBloc, MovieDetailState>(
          builder: (context, state) => switch (state) {
            MovieDetailLoaded(:final movie) => SafeArea(
              child: DetailContent(movie),
            ),
            MovieDetailError(:final message) => MessageView(
              message: message,
              onRetry: () => context.read<MovieDetailBloc>().add(
                FetchMovieDetail(widget.id),
              ),
            ),
            _ => const LoadingView(),
          },
        ),
      ),
    );
  }

  void _showWatchlistFeedback(
    BuildContext context,
    MovieWatchlistStatusState state,
  ) {
    final message = state.message!;
    if (state.isFailure) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(content: Text(message)),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class DetailContent extends StatelessWidget {
  const DetailContent(this.movie, {super.key});

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Stack(
      children: [
        MoviePoster(movie.posterPath, width: screenWidth),
        Container(
          margin: const EdgeInsets.only(top: 48 + 8),
          child: DraggableScrollableSheet(
            minChildSize: 0.25,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: richBlack,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.only(left: 16, top: 16, right: 16),
                child: Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(movie.title, style: heading5),
                            _WatchlistButton(movie),
                            Text(showGenres(movie.genres)),
                            Text(showDuration(movie.runtime)),
                            Row(
                              children: [
                                RatingBarIndicator(
                                  rating: movie.voteAverage / 2,
                                  itemCount: 5,
                                  itemBuilder: (context, index) => const Icon(
                                    Icons.star,
                                    color: mikadoYellow,
                                  ),
                                  itemSize: 24,
                                ),
                                Text('${movie.voteAverage}'),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text('Overview', style: heading6),
                            Text(movie.overview),
                            const SizedBox(height: 16),
                            Text('Recommendations', style: heading6),
                            const MoviePosterListStateView<
                              MovieRecommendationsBloc
                            >(height: 150, replaceRoute: true),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        color: Colors.white,
                        height: 4,
                        width: 48,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: richBlack,
            foregroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ],
    );
  }

  static String showGenres(List<Genre> genres) {
    return genres.map((genre) => genre.name).join(', ');
  }

  static String showDuration(int runtime) {
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }
}

class _WatchlistButton extends StatelessWidget {
  const _WatchlistButton(this.movie);

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
      buildWhen: (previous, current) =>
          previous.isAddedToWatchlist != current.isAddedToWatchlist,
      builder: (context, state) {
        final isAdded = state.isAddedToWatchlist;
        return FilledButton(
          onPressed: () => context.read<MovieWatchlistStatusBloc>().add(
            isAdded
                ? RemoveMovieFromWatchlist(movie)
                : AddMovieToWatchlist(movie),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isAdded ? Icons.check : Icons.add),
              const Text('Watchlist'),
            ],
          ),
        );
      },
    );
  }
}
