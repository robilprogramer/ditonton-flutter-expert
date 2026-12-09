import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie/src/domain/entities/movie.dart';

/// Vertical list item showing a movie poster, title and overview.
class MovieCard extends StatelessWidget {
  const MovieCard(this.movie, {super.key});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.movieDetail,
          arguments: movie.id,
        ),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Card(
              child: Container(
                margin: const EdgeInsets.only(
                  left: 16 + 80 + 16,
                  bottom: 8,
                  right: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading6,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      movie.overview ?? '-',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 16, bottom: 16),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                child: MoviePoster(movie.posterPath, width: 80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Network poster with loading and error placeholders.
class MoviePoster extends StatelessWidget {
  const MoviePoster(this.posterPath, {super.key, this.width});

  final String? posterPath;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: '$baseImageUrl$posterPath',
      width: width,
      placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
      errorWidget: (_, _, _) => const Icon(Icons.error),
    );
  }
}
