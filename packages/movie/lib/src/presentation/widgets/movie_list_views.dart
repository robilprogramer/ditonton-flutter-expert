import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/src/domain/entities/movie.dart';
import 'package:movie/src/presentation/bloc/movie_list/movie_list_bloc.dart';
import 'package:movie/src/presentation/widgets/movie_card.dart';

/// Renders a [MovieListState] coming from bloc [B] as a vertical list.
class MovieListStateView<B extends StateStreamable<MovieListState>>
    extends StatelessWidget {
  const MovieListStateView({
    super.key,
    this.emptyMessage = 'No movies found.',
    this.initialMessage = '',
  });

  final String emptyMessage;
  final String initialMessage;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, MovieListState>(
      builder: (context, state) => switch (state) {
        MovieListInitial() => MessageView(message: initialMessage),
        MovieListLoading() => const LoadingView(),
        MovieListError(:final message) => MessageView(
          key: const Key('error_message'),
          message: message,
        ),
        MovieListLoaded(:final movies) when movies.isEmpty => MessageView(
          message: emptyMessage,
        ),
        MovieListLoaded(:final movies) => ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: movies.length,
          itemBuilder: (context, index) => MovieCard(movies[index]),
        ),
      },
    );
  }
}

/// Horizontal list of posters used on the home and detail pages.
class MoviePosterList extends StatelessWidget {
  const MoviePosterList(
    this.movies, {
    super.key,
    this.height = 200,
    this.replaceRoute = false,
  });

  final List<Movie> movies;
  final double height;

  /// Whether tapping a poster replaces the current route (used for
  /// recommendations on the detail page).
  final bool replaceRoute;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return Padding(
            padding: const EdgeInsets.all(8),
            child: InkWell(
              onTap: () => replaceRoute
                  ? Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.movieDetail,
                      arguments: movie.id,
                    )
                  : Navigator.pushNamed(
                      context,
                      AppRoutes.movieDetail,
                      arguments: movie.id,
                    ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                child: MoviePoster(movie.posterPath),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// [MovieListState] rendered as a horizontal poster list.
class MoviePosterListStateView<B extends StateStreamable<MovieListState>>
    extends StatelessWidget {
  const MoviePosterListStateView({
    super.key,
    this.height = 200,
    this.replaceRoute = false,
  });

  final double height;
  final bool replaceRoute;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, MovieListState>(
      builder: (context, state) => switch (state) {
        MovieListLoading() => const LoadingView(),
        MovieListError(:final message) => Text(message),
        MovieListLoaded(:final movies) when movies.isEmpty => const Text(
          'No movies available.',
        ),
        MovieListLoaded(:final movies) => MoviePosterList(
          movies,
          height: height,
          replaceRoute: replaceRoute,
        ),
        MovieListInitial() => const SizedBox.shrink(),
      },
    );
  }
}
